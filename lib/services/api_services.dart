import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {

  static const String baseUrl = "http://3.139.109.86:8000";

  static Future<File?> convertAudio(File file) async {

    final uri = Uri.parse("$baseUrl/convert");
    final request = http.MultipartRequest("POST", uri);

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
      ),
    );

    final response = await request.send();

    if (response.statusCode == 200) {
      final bytes = await response.stream.toBytes();

      final outputFile = File("${file.parent.path}/converted.mid");
      await outputFile.writeAsBytes(bytes);

      return outputFile;
    }

    return null;
  }
}