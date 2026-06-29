import 'package:http/http.dart' as http;
import 'dart:convert';
class AuthProvider {

Future<http.Response> signUP(String userName, String email, String password)async{

  String apiUrl='https://fakestoreapi.com/users';
  Map body={
    'username':userName,
    'email':email,
    'password':password,
  };

  http.Response response= await http.post(Uri.parse(apiUrl), body: jsonEncode(body));
  return response;
}

}