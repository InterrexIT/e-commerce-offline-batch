import 'package:http/http.dart' as http;

class ProductProvider{
  
  Future<http.Response> getAllProducts()async{
    String apiUrl='https://fakestoreapi.com/products';
   http.Response response= await http.get(Uri.parse(apiUrl));
   return response;
  }

}