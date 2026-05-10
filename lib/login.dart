import 'package:flutter/material.dart';
import 'package:admin/auth/auth_services.dart';
import 'mainScreen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _formKey = GlobalKey<FormState>();
final supabase = Supabase.instance.client;

//import 'mainScreen.dart';

class login extends StatefulWidget {
  const login({super.key});
  @override
  State<login> createState() => _login();
}

class _login extends State<login> {
  final Auth_services = auth_services();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? adminError;
  void login() async {
    if (!_formKey.currentState!.validate()) {
      return; // stop if fields are empty
    }
    //print("Login button pressed!");
    final email = _emailController.text;
    final password = _passwordController.text;
    setState(() {
      adminError = null;
    });
    try {
      //await Auth_services.signInWithEmailPassword(email, password);
      //  Sign in
      final response = await Auth_services.signInWithEmailPassword(
        email,
        password,
      );
      final user = response.user;

      if (user != null) {
        //  user exists in admin table?
        final adminCheck = await supabase
            .from('admin')
            .select()
            .eq('admin_id', user.id)
            .maybeSingle();
        if (adminCheck != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const mainScreen()),
          );
        } else {
          setState(() {
            adminError = "Admin account does not exist";
          });
        }
      }
    } catch (e) {
      setState(() {
        adminError = "Email or password is incorrect";
      });
    }
  }

  //interface---------------------------------------------------------------
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFA9CDE3),
      body: SafeArea(
        child: Center(
          child: Container(
            // margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              // color: Color(0xFFA9CDE3), // blue background
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),

                  // Login Title
                  Center(
                    child: Text(
                      "Admin\n Login",
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    ),
                  ),
                  SizedBox(height: 90),
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start, // align label to left
                    children: [
                      Text(
                        'Email',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 0, 0, 0),
                        ),
                      ),
                      SizedBox(height: 8), // space between label and TextField
                      // Username/email feild
                      TextFormField(
                        controller: _emailController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Email is required";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: "email",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide(
                              color: Color(0xFFF9CF45),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Color(0xFFD9E4F5),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide(
                              color: Colors.black,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 40),
                      Text(
                        'Password',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 0, 0, 0),
                        ),
                      ),
                      // password feild
                      TextFormField(
                        controller: _passwordController,
                        // obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Password is required";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: "password",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide(
                              color: Color(0xFFF9CF45),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Color(0xFFD9E4F5),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide(
                              color: Colors.black,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                      if (adminError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            adminError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                          ),
                        ),
                    ],
                  ),

                  Spacer(),

                  // Login Button
                  Center(
                    child: SizedBox(
                      width: 300,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: login,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFF9CF45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(25),
                          ),
                        ),

                        child: const Text(
                          "Login",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
