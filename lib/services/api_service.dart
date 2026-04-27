import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import 'dart:io';
import 'token_service.dart';
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {

  
  static Future<Map<String, dynamic>> post(
    String endpoint, Map<String, dynamic> body) async {

  final url = Uri.parse("${AppConstants.baseUrl}$endpoint");

  final response = await http
      .post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      )
      .timeout(Duration(seconds: 15)); // ✅ prevents freeze

  
  try {
    return jsonDecode(response.body);
  } catch (e) {
    return {
      "success": false,
      "message": "Wrong API URL",
      "raw": response.body
    };
  }
}
//   

static Future<Map<String, dynamic>> get(String endpoint) async {
  final url = Uri.parse("${AppConstants.baseUrl}$endpoint");

  try {
    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${await TokenService.getToken()}",
      },
    ).timeout(Duration(seconds: 15));

    print("========== GET API DEBUG ==========");
    print("URL: $url");
    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.body.isEmpty) {
      return {
        "success": false,
        "message": "Empty response",
        "statusCode": response.statusCode
      };
    }

    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic>) {
      decoded["statusCode"] = response.statusCode;
      return decoded;
    }

    return {
      "success": false,
      "message": "Invalid format",
      "statusCode": response.statusCode,
      "raw": response.body
    };
  } catch (e) {
    return {
      "success": false,
      "message": "GET API Failed",
      "error": e.toString()
    };
  }
}

static Future<Map<String, dynamic>> postMultipart(
  String endpoint,
  Map<String, String> fields,
  Map<String, File?> files,
) async {

  final url = Uri.parse("${AppConstants.baseUrl}$endpoint");

  var request = http.MultipartRequest("POST", url);

  // final token = await TokenService.getToken();
  final token = await TokenService.getToken();
  print("token value form the survey data :${token}");
  request.headers["Authorization"] =
      "Bearer ${await TokenService.getToken()}";

  print("========== API DEBUG ==========");
  print("URL: $url");
  print("HEADERS: ${request.headers}");

  request.fields.addAll(fields);

  fields.forEach((k, v) {
    print("FIELD => $k : $v");
  });

  // for (var entry in files.entries) {
  //   if (entry.value != null) {
  //     print("FILE => ${entry.key} : ${entry.value!.path}");

  //     request.files.add(
  //       await http.MultipartFile.fromPath(
  //         entry.key,
  //         entry.value!.path,
  //       ),
  //     );
  //   }
  // }

  for (var entry in files.entries) {
  if (entry.value != null) {
    final file = entry.value!;
    final fileName = file.path.split('/').last;

    final mime = lookupMimeType(file.path)?.split('/');

    print("FILE => ${entry.key} : ${file.path}");

    request.files.add(
      await http.MultipartFile.fromPath(
        entry.key,               // MUST be field_id
        file.path,
        filename: fileName,      //  IMPORTANT
        contentType: mime != null
            ? MediaType(mime[0], mime[1])
            : MediaType('application', 'octet-stream'),
      ),
    );
  }
}

  final response = await request.send();

  final statusCode = response.statusCode;
  final resBody = await response.stream.bytesToString();

  print("STATUS CODE: $statusCode");
  print("RAW RESPONSE: $resBody");

  // 🔥 SAFETY: handle empty response
  if (resBody.isEmpty) {
    return {
      "success": false,
      "message": "Empty response from server",
      "statusCode": statusCode
    };
  }

  dynamic decoded;

  try {
    decoded = jsonDecode(resBody);
  } catch (e) {
    return {
      "success": false,
      "message": "Invalid JSON response",
      "raw": resBody,
      "statusCode": statusCode
    };
  }

  // 🔥 attach status code for UI debugging
  if (decoded is Map<String, dynamic>) {
    decoded["statusCode"] = statusCode;
    return decoded;
  }

  return {
    "success": false,
    "message": "Unexpected response format",
    "statusCode": statusCode,
    "raw": resBody
  };
}
}