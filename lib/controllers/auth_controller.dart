import 'package:e_commerce/providers/auth_provider.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class AuthController extends GetxController{
AuthProvider authProvider = AuthProvider();
bool isLoading=false;

void signUp(String userName, String email, String password)async{
  try{
 isLoading=true;
 update();
http.Response response=await authProvider.signUP(userName, email, password);
if(response.statusCode==201){
  print(response.body);
   isLoading=false;
 update();
}
  }catch(e){
    print(e);
  }
}

}
