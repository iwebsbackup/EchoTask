import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class Upload {
  const Upload(this.url, this.name);
  final String url;
  final String name;
}

class UploadService {
  UploadService._();
  static final _endpoint = Uri.parse(
    'https://gmtfindia.com/EchoTask/upload.php',
  );

  static Future<String> _token() async =>
      (await FirebaseAuth.instance.currentUser!.getIdToken())!;

  static Future<Upload> audio(String taskId, String filePath) async {
    final req = http.MultipartRequest('POST', _endpoint)
      ..fields['token'] = await _token()
      ..fields['taskId'] = taskId
      ..files.add(await http.MultipartFile.fromPath('audio', filePath));
    final res = await http.Response.fromStream(
      await req.send().timeout(const Duration(seconds: 60)),
    );
    if (res.statusCode != 200) {
      throw Exception('Upload failed (${res.statusCode}): ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Upload(data['url'] as String, data['name'] as String);
  }

  static Future<void> delete(String name) async {
    await http.post(_endpoint, body: {'token': await _token(), 'delete': name});
  }
}
