import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class Service {
  Future<int> submitSubscription({
    required XFile file,
    required String filename,
  }) async {
    ///MultiPart request
    Uint8List bytes = await file.readAsBytes();
    int sizeInBytes = bytes.length;
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("http://127.0.0.1:8000/loadFile/?client_id=1"),
    );

    request.files.add(
      http.MultipartFile(
        'file',
        file.readAsBytes().asStream(),
        sizeInBytes,
        filename: filename,
        contentType: MediaType('image', 'jpeg'),
      ),
    );
    // request.headers.addAll(headers);
    // request.fields.addAll({
    //   "name":"test",
    //   "email":"test@gmail.com",
    //   "id":"12345"
    // });
    print("request: " + request.toString());
    var res = await request.send();
    print("This is response:" + res.toString());
    print(res);
    return res.statusCode;
  }
}
