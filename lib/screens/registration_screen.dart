import 'dart:convert';
import 'dart:io';

import 'package:authentication_batch_twelve/screens/home/home_screen.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailEditingController = TextEditingController();
  final TextEditingController numberController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  File? imageFile;

  bool isLoading = false;

  Future selectImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        imageFile = File(image.path);
      });
    }
  }

  Future registrationApiCall() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    setState(() {
      isLoading = true;
    });
    var request = await http.MultipartRequest(
      'POST',
      Uri.parse("https://api.unionoverseas.com/api/auth/register"),
    );

    request.fields.addAll({
      "name": "$nameController",
      "email": "$emailEditingController",
      "number": "$numberController",
      "confirmPassword": "$confirmPasswordController",
      "password": "$passwordController",
      "type": "User",
    });

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath("imageUrl", imageFile!.path),
      );
    }

    try {
      http.StreamedResponse response = await request.send();

      String responseBody = await response.stream.bytesToString();

      Map<String, dynamic> responseMap = json.decode(responseBody);

      if (response.statusCode == 200) {
        setState(() {
          isLoading = false;
        });

        Fluttertoast.showToast(
          msg: "${responseMap["message"]}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.CENTER,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );

        sharedPreferences.setString('accessToken', "${responseMap["token"]}");
        
        Navigator.push(context, MaterialPageRoute(builder:(_)=>HomeScreen()));
      }
    } catch (e) {
      print(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: Text(
          "Registration Screen",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              children: [
                Center(
                  child: GestureDetector(
                    onTap: selectImage,
                    child: CircleAvatar(
                      radius: 68,
                      backgroundColor: Colors.grey[100],
                      backgroundImage: imageFile != null
                          ? FileImage(imageFile!)
                          : null,
                      child: imageFile == null
                          ? Icon(Icons.image, size: 68)
                          : Container(),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    hintText: "Enter Your Name",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),

                TextField(
                  controller: emailEditingController,
                  decoration: InputDecoration(
                    hintText: "Enter Your Gmail",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),
                TextField(
                  controller: numberController,
                  decoration: InputDecoration(
                    hintText: "Enter Your Number",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),

                TextField(
                  controller: passwordController,
                  decoration: InputDecoration(
                    hintText: "Enter Your Password",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),

                TextField(
                  controller: confirmPasswordController,
                  decoration: InputDecoration(
                    hintText: "Enter Your Confirm Password",
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 20),
                isLoading
                    ? Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: () {
                          registrationApiCall();
                        },
                        child: Text(
                          "Click",
                          style: TextStyle(color: Colors.pink),
                        ),
                      ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
