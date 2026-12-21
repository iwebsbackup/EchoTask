<?php
header('Content-Type: application/json');
const API_KEY = 'AIzaSyBYX7GXC6ndIljTnkz5BB7bfGA5TvYnxEg';
const BASE_URL = 'https://gmtfindia.com/EchoTask/Storage/Audios/';
$dir = __DIR__ . '/Storage/Audios/';

function fail($code, $msg) {
    http_response_code($code);
    exit(json_encode(['error' => $msg]));
}
if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail(405, 'POST only');

// Verify Firebase login token with Google.
$ch = curl_init('https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=' . API_KEY);
curl_setopt_array($ch, [
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_TIMEOUT => 15,
    CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
    CURLOPT_POSTFIELDS => json_encode(['idToken' => $_POST['token'] ?? '']),
]);
$user = json_decode(curl_exec($ch), true)['users'][0] ?? null;
if (!$user || !preg_match('/@proximatix\.com$/', $user['email'] ?? '')) fail(401, 'Unauthorized');
$uid = preg_replace('/[^A-Za-z0-9]/', '', $user['localId']);

// Cleanup: only own upload, only within 5 minutes.
if (isset($_POST['delete'])) {
    $path = $dir . basename($_POST['delete']);
    if (strpos(basename($path), "_{$uid}_") !== false && is_file($path) && time() - filemtime($path) < 300) unlink($path);
    exit(json_encode(['ok' => true]));
}

$taskId = $_POST['taskId'] ?? '';
$f = $_FILES['audio'] ?? null;
if (!preg_match('/^TSK-\d+$/', $taskId)) fail(400, 'Bad taskId');
if (!$f || $f['error'] !== UPLOAD_ERR_OK) fail(400, 'Upload error ' . ($f['error'] ?? 'no file'));
if ($f['size'] > 10 * 1024 * 1024) fail(413, 'File too large');
if (file_get_contents($f['tmp_name'], false, null, 4, 4) !== 'ftyp') fail(415, 'Not m4a');

$name = $taskId . "_{$uid}_" . bin2hex(random_bytes(16)) . '.m4a';
if (!is_dir($dir) && !mkdir($dir, 0755, true)) fail(500, 'Cannot create folder');
if (!move_uploaded_file($f['tmp_name'], $dir . $name)) fail(500, 'Save failed');
echo json_encode(['url' => BASE_URL . $name, 'name' => $name]);
