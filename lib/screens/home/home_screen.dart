import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {


  String?token;

  getToken()async{
    SharedPreferences sharedPreferences= await SharedPreferences.getInstance();

    var tokenData =sharedPreferences.getString("accessToken");

    token=tokenData;
   setState(() {

   });
  }

  @override
  void initState() {
    super.initState();
    getToken();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text("$token"),
      ),
    );
  }
}
