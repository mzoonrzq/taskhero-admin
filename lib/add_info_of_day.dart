import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'manage_info_of_day.dart';

class AddInfo extends StatefulWidget {
  const AddInfo({Key? key}) : super(key: key);

  @override
  State<AddInfo> createState() =>
      _AddInfoState();
}

class _AddInfoState
    extends State<AddInfo> {

  final supabase =
      Supabase.instance.client;

  final TextEditingController
      _controller =
          TextEditingController();

  final ImagePicker _picker =
      ImagePicker();

  Uint8List? _selectedImage;

  bool _isLoading = false;

  /// PICK IMAGE
  Future<void> pickImage() async {

    final XFile? image =
        await _picker.pickImage(
      source:
          ImageSource.gallery,
    );

    if (image != null) {

      final bytes =
          await image.readAsBytes();

      setState(() {

        _selectedImage = bytes;
      });
    }
  }

  /// ADD INFORMATION
  Future<void>
      addInformation() async {

    if (_controller.text
        .trim()
        .isEmpty) {

      ScaffoldMessenger.of(
              context)
          .showSnackBar(

        const SnackBar(

          content: Text(
            "Please write information first",
          ),
        ),
      );

      return;
    }

    setState(() {

      _isLoading = true;
    });

    try {

      String? imageUrl;

      /// CURRENT ADMIN
      final user =
          supabase
              .auth
              .currentUser;

      if (user == null) {

        throw Exception(
          "No logged in admin",
        );
      }

      /// UPLOAD IMAGE
      if (_selectedImage !=
          null) {

        final fileName =
            "${DateTime.now().millisecondsSinceEpoch}.jpg";

        await supabase
            .storage
            .from(
              'information-images',
            )
            .uploadBinary(

              fileName,

              _selectedImage!,

              fileOptions:
                  const FileOptions(
                upsert: true,
              ),
            );

        imageUrl = supabase
            .storage
            .from(
              'information-images',
            )
            .getPublicUrl(
              fileName,
            );
      }

      /// INSERT INTO DATABASE
      final insertResponse =
          await supabase
              .from(
                'information',
              )
              .insert({

                'information_text':
                    _controller
                        .text
                        .trim(),

                'information_image':
                    imageUrl,

                /// ADMIN ID
                'admin_id':
                    user.id,
              })
              .select();

      if (insertResponse
          .isNotEmpty) {

        Navigator.pop(
          context,
          true,
        );

      } else {

        throw Exception(
          "Insert failed",
        );
      }

    } catch (e) {

      print(
        "FULL ERROR: $e",
      );

      ScaffoldMessenger.of(
              context)
          .showSnackBar(

        SnackBar(

          content: Text(
            "Error: $e",
          ),
        ),
      );
    }

    setState(() {

      _isLoading = false;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      backgroundColor:
          const Color(
            0xFF9EC3DA,
          ),

      body: SafeArea(

        child: Padding(

          padding:
              const EdgeInsets.all(
            20,
          ),

          child: Column(
            children: [

              /// BACK BUTTON
              Row(
                children: [

                  IconButton(

                    icon: const Icon(
                      Icons.arrow_back,
                    ),

                    onPressed: () {

                      Navigator.pushReplacement(

                        context,

                        MaterialPageRoute(

                          builder:
                              (context) =>
                                  const ManageInfo(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(
                height: 5,
              ),

              /// TITLE
              const Text(

                "Add information of the\nday",

                textAlign:
                    TextAlign.center,

                style: TextStyle(

                  fontSize: 20,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              /// TEXT FIELD
              Container(

                padding:
                    const EdgeInsets.all(
                  10,
                ),

                decoration:
                    BoxDecoration(

                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),

                child: TextField(

                  controller:
                      _controller,

                  maxLines: 4,

                  decoration:
                      const InputDecoration(

                    hintText:
                        "type info.......",

                    border:
                        InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(
                height: 25,
              ),

              /// IMAGE PICKER
              GestureDetector(

                onTap: pickImage,

                child: Container(

                  height: 90,
                  width: 200,

                  decoration:
                      BoxDecoration(

                    color:
                        const Color(
                      0xFFF6C445,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      15,
                    ),
                  ),

                  child:
                      _selectedImage ==
                              null

                          ? const Icon(
                              Icons.image,
                              size: 35,
                            )

                          : ClipRRect(

                              borderRadius:
                                  BorderRadius.circular(
                                15,
                              ),

                              child:
                                  Image.memory(

                                _selectedImage!,

                                fit: BoxFit.cover,
                              ),
                            ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              /// ADD BUTTON
              GestureDetector(

                onTap:
                    _isLoading
                        ? null
                        : addInformation,

                child: Container(

                  height: 55,
                  width: 120,

                  decoration:
                      BoxDecoration(

                    color:
                        const Color(
                      0xFFF6C445,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      15,
                    ),
                  ),

                  child:
                      _isLoading

                          ? const Center(

                              child:
                                  CircularProgressIndicator(
                                color:
                                    Colors.black,
                              ),
                            )

                          : const Icon(

                              Icons
                                  .add_circle_outline,

                              size: 30,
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