import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'change_password.dart';

class AdminManageAccount extends StatefulWidget {

  const AdminManageAccount({
    super.key,
  });

  @override
  State<AdminManageAccount> createState() =>
      _AdminManageAccountState();
}

class _AdminManageAccountState
    extends State<AdminManageAccount> {

  final supabase = Supabase.instance.client;

  final TextEditingController
      nameController =
          TextEditingController();

  final TextEditingController
      emailController =
          TextEditingController();

  final TextEditingController
      otpController =
          TextEditingController();

  String originalEmail = "";

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAdminData();
  }

  /// LOAD ADMIN DATA
  Future<void> loadAdminData() async {

    try {

      final user =
          supabase.auth.currentUser;

      if (user == null) {
        return;
      }

      final res = await supabase
          .from('admin')
          .select()
          .eq(
            'admin_id',
            user.id,
          )
          .maybeSingle();

      if (res == null) {
        return;
      }

      if (!mounted) return;

      setState(() {

        nameController.text =
            res['admin_name'] ?? '';

        emailController.text =
            res['admin_email'] ?? '';

        originalEmail =
            res['admin_email'] ?? '';

        isLoading = false;
      });

    } catch (e) {

      debugPrint(
        "ERROR: $e",
      );
    }
  }

  /// SAVE CHANGES
  Future<void> saveChanges() async {

    try {

      final user =
          supabase.auth.currentUser;

      if (user == null) return;

      final newEmail =
          emailController.text.trim();

      /// EMAIL CHANGED
      if (newEmail != originalEmail) {

        /// SEND OTP
        await supabase.auth.signInWithOtp(
          email: originalEmail,
        );

        showDialog(

          context: context,

          barrierDismissible: false,

          builder: (context) {

            return AlertDialog(

              backgroundColor:
                  const Color(
                0xFFA9CDE3,
              ),

              title: const Text(
                "Verify Email",
              ),

              content: Column(

                mainAxisSize:
                    MainAxisSize.min,

                children: [

                  Text(
                    "Enter the OTP sent to\n$originalEmail",
                    textAlign:
                        TextAlign.center,
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  TextField(

                    controller:
                        otpController,

                    keyboardType:
                        TextInputType.number,

                    decoration:
                        InputDecoration(

                      labelText: "OTP",

                      filled: true,

                      fillColor:
                          const Color(
                        0xFFD9E4F5,
                      ),

                      border:
                          OutlineInputBorder(

                        borderRadius:
                            BorderRadius.circular(
                          30,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              actions: [

                /// CANCEL
                TextButton(

                  onPressed: () {

                    Navigator.pop(
                      context,
                    );
                  },

                  child: const Text(
                    "Cancel",
                  ),
                ),

                /// VERIFY
                TextButton(

                  onPressed:
                      () async {

                    final code =
                        otpController
                            .text
                            .trim();

                    try {

                      final response =
                          await supabase
                              .auth
                              .verifyOTP(

                        email:
                            originalEmail,

                        token:
                            code,

                        type:
                            OtpType.email,
                      );

                      if (response
                              .session ==
                          null) {

                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(

                          const SnackBar(
                            content: Text(
                              "Wrong OTP code",
                            ),
                          ),
                        );

                        return;
                      }

                      /// UPDATE AUTH EMAIL
                      await supabase
                          .auth
                          .updateUser(

                        UserAttributes(
                          email:
                              newEmail,
                        ),
                      );

                      /// UPDATE DATABASE
                      await supabase
                          .from('admin')
                          .update({

                            'admin_name':
                                nameController
                                    .text,

                            'admin_email':
                                newEmail,
                          })
                          .eq(
                            'admin_id',
                            user.id,
                          );

                      setState(() {

                        originalEmail =
                            newEmail;
                      });

                      if (!mounted) {
                        return;
                      }

                      Navigator.pop(
                        context,
                      );

                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(

                        const SnackBar(
                          content: Text(
                            "Email updated successfully",
                          ),
                        ),
                      );

                    } catch (e) {

                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(

                        const SnackBar(
                          content: Text(
                            "Wrong OTP code",
                          ),
                        ),
                      );
                    }
                  },

                  child: const Text(
                    "Verify",
                  ),
                ),
              ],
            );
          },
        );

        return;
      }

      /// ONLY NAME UPDATED
      await supabase
          .from('admin')
          .update({

            'admin_name':
                nameController.text,
          })
          .eq(
            'admin_id',
            user.id,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        const SnackBar(
          content: Text(
            "Profile updated",
          ),
        ),
      );

    } catch (e) {

      debugPrint(
        "ERROR: $e",
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    if (isLoading) {

      return const Scaffold(

        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(

      backgroundColor:
          const Color(
        0xFFA9CDE3,
      ),

      appBar: AppBar(

        backgroundColor:
            const Color(
          0xFFA9CDE3,
        ),

        elevation: 0,
      ),

      body: SafeArea(

        child:
            SingleChildScrollView(

          padding:
              const EdgeInsets.all(
            24,
          ),

          child: Column(

            children: [

              const Text(

                "Edit Profile",

                style: TextStyle(

                  fontSize: 42,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              /// CURRENT EMAIL
              Text(
                originalEmail,
              ),

              const SizedBox(
                height: 30,
              ),

              /// NAME
              TextField(

                controller:
                    nameController,

                decoration:
                    InputDecoration(

                  labelText:
                      "Full Name",

                  filled: true,

                  fillColor:
                      const Color(
                    0xFFD9E4F5,
                  ),
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              /// EMAIL
              TextField(

                controller:
                    emailController,

                decoration:
                    InputDecoration(

                  labelText:
                      "New Email",

                  filled: true,

                  fillColor:
                      const Color(
                    0xFFD9E4F5,
                  ),
                ),
              ),

              const SizedBox(
                height: 40,
              ),

              /// SAVE BUTTON
              SizedBox(

                width: 300,
                height: 55,

                child:
                    ElevatedButton(

                  onPressed:
                      saveChanges,

                  style:
                      ElevatedButton.styleFrom(

                    backgroundColor:
                        const Color(
                      0xFFF9CF45,
                    ),
                  ),

                  child:
                      const Text(

                    "Save Changes",

                    style: TextStyle(
                      color:
                          Colors.black,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 25,
              ),

              /// CHANGE PASSWORD
              GestureDetector(

                onTap: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder:
                          (context) =>
                              const AdminChangePasswordPage(),
                    ),
                  );
                },

                child: const Text(

                  "Change Password?",

                  style: TextStyle(
                    decoration:
                        TextDecoration
                            .underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}