import 'dart:io';
import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/network/base_api_service.dart';
import 'package:http/http.dart' as  http;
class  NetworkServicesApi implements BaseApiService{
  @override
  Future<dynamic> get(String url)async {
    try {
      
    }on SocketException{
      throw NoInternetException("");
    } catch (e) {
      
    }
  }

  @override
  Future<dynamic> post(String url, data) async{
   
  }
}