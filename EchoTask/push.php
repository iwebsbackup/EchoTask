<?php
// Sends FCM push for a task event. Called by the app after it writes the
// in-app notification. Caller is verified with Firebase login token, and
// recipients are derived from TaskEvents on the server (client cannot choose).
header('Content-Type: application/json');

const API_KEY    = 'AIzaSyBYX7GXC6ndIljTnkz5BB7bfGA5TvYnxEg';
const PROJECT_ID = 'voicetaskmanager-5d42c';
const DB_URL     = 'https://voicetaskmanager-5d42c-default-rtdb.asia-southeast1.firebasedatabase.app';
// Key public_html ke bahar hai: web se kabhi access nahi ho sakta.
const SA_FILE    = '/var/www/2ce8c9cf-b099-4134-a14b-0f403da054b1/service-account.json';
// Token cache: same folder agar writable, nahi to system temp.
define('TOKEN_FILE', (is_writable(dirname(SA_FILE)) ? dirname(SA_FILE) : sys_get_temp_dir()) . '/echotask-token-cache.json');

function fail($code, $msg) {
    http_response_code($code);
    exit(json_encode(['error' => $msg]));
}

function call($method, $url, $headers = [], $body = null) {
    $ch = curl_init($url);
    curl_setopt_array($ch, [
        CURLOPT_CUSTOMREQUEST  => $method,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT        => 15,
        CURLOPT_HTTPHEADER     => $headers,
    ]);
    if ($body !== null) curl_setopt($ch, CURLOPT_POSTFIELDS, $body);
    $res = curl_exec($ch);
    $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    return [$code, $res === false ? '' : $res];
}

function b64url($s) { return rtrim(strtr(base64_encode($s), '+/', '-_'), '='); }

// Google OAuth token from service account (cached ~1h).
function accessToken() {
    if (is_file(TOKEN_FILE)) {
        $c = json_decode(file_get_contents(TOKEN_FILE), true);
        if ($c && $c['exp'] > time() + 60) return $c['token'];
    }
    if (!is_file(SA_FILE)) fail(500, 'service-account.json missing');
    $sa = json_decode(file_get_contents(SA_FILE), true);
    $now = time();
    $in = b64url(json_encode(['alg' => 'RS256', 'typ' => 'JWT'])) . '.' . b64url(json_encode([
        'iss'   => $sa['client_email'],
        'scope' => 'https://www.googleapis.com/auth/firebase.messaging '
                 . 'https://www.googleapis.com/auth/firebase.database '
                 . 'https://www.googleapis.com/auth/userinfo.email',
        'aud'   => $sa['token_uri'],
        'iat'   => $now,
        'exp'   => $now + 3600,
    ]));
    if (!openssl_sign($in, $sig, $sa['private_key'], OPENSSL_ALGO_SHA256)) fail(500, 'Sign failed');
    [$code, $res] = call('POST', $sa['token_uri'],
        ['Content-Type: application/x-www-form-urlencoded'],
        http_build_query([
            'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
            'assertion'  => $in . '.' . b64url($sig),
        ]));
    $t = json_decode($res, true);
    if ($code !== 200 || empty($t['access_token'])) fail(500, 'OAuth failed');
    file_put_contents(TOKEN_FILE, json_encode(['token' => $t['access_token'], 'exp' => $now + (int)$t['expires_in']]), LOCK_EX);
    return $t['access_token'];
}

function dbGet($path, $at) {
    [$c, $r] = call('GET', DB_URL . '/' . $path . '.json', ['Authorization: Bearer ' . $at]);
    return $c === 200 ? json_decode($r, true) : null;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail(405, 'POST only');

// 1) Who is calling?
[$c, $r] = call('POST', 'https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=' . API_KEY,
    ['Content-Type: application/json'],
    json_encode(['idToken' => $_POST['token'] ?? '']));
$user = json_decode($r, true)['users'][0] ?? null;
if (!$user || !preg_match('/@proximatix\.com$/', $user['email'] ?? '')) fail(401, 'Unauthorized');
$me = $user['localId'];

// 2) Validate input.
$taskId = $_POST['taskId'] ?? '';
if (!preg_match('/^TSK-\d+$/', $taskId)) fail(400, 'Bad taskId');
$type = ($_POST['type'] ?? '') === 'assigned' ? 'assigned' : 'update';
$msg  = trim(mb_substr(strip_tags($_POST['message'] ?? ''), 0, 200));
if ($msg === '') fail(400, 'Empty message');

$at = accessToken();

// 3) Recipients = everyone in the task chain except caller. Caller must be in chain.
$events = dbGet('TaskEvents/' . $taskId, $at) ?? [];
$chain = [];
foreach ($events as $e) {
    foreach (['fromEmployeeId', 'toEmployeeId'] as $k) {
        if (!empty($e[$k])) $chain[$e[$k]] = true;
    }
}
if (!isset($chain[$me])) fail(403, 'Not part of this task');
unset($chain[$me]);
$assignee = dbGet('Tasks/' . $taskId . '/currentAssigneeId', $at);

// 4) Send.
$sent = 0;
foreach (array_keys($chain) as $uid) {
    $tokens = array_keys(dbGet('FcmTokens/' . rawurlencode($uid), $at) ?? []);
    $title = ($type === 'assigned' && $assignee === $uid) ? 'New task assigned' : 'Task update';
    foreach ($tokens as $tok) {
        [$code, $res] = call('POST',
            'https://fcm.googleapis.com/v1/projects/' . PROJECT_ID . '/messages:send',
            ['Authorization: Bearer ' . $at, 'Content-Type: application/json'],
            json_encode(['message' => [
                'token'        => $tok,
                'notification' => ['title' => $title, 'body' => $taskId . ': ' . $msg],
                'data'         => ['taskId' => $taskId, 'type' => $type],
                'android'      => ['priority' => 'HIGH', 'notification' => ['channel_id' => 'task_updates']],
            ]]));
        if ($code === 200) { $sent++; continue; }
        // Dead token (app uninstalled / reinstalled): remove it.
        if ($code === 404 || strpos($res, 'UNREGISTERED') !== false) {
            call('DELETE', DB_URL . '/FcmTokens/' . rawurlencode($uid) . '/' . rawurlencode($tok) . '.json',
                ['Authorization: Bearer ' . $at]);
        }
    }
}
echo json_encode(['ok' => true, 'sent' => $sent]);