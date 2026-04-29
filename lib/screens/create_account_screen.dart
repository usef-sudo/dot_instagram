import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dot_instagram/screens/login_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  XFile? pickedImage;
  String imageLink = "";

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (_) => SizedBox(
        height: 140,
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("camera").tr(),
              onTap: () async {
                Navigator.pop(context);
                pickedImage = await picker.pickImage(
                  source: ImageSource.camera,
                );
                setState(() {});
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text("gallery").tr(),
              onTap: () async {
                Navigator.pop(context);
                pickedImage = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final userData = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      final user = userData.user;

      if (user == null) {
        _showSnackKey("something_went_wrong");
        return;
      }

      if (pickedImage != null) {
        try {
          imageLink = await _uploadToCloudinary(pickedImage);
        } catch (e) {
          _showSnackRaw(e.toString());
        }
      }

      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        "fullName": _nameController.text.trim(),
        "userImage": imageLink,
        "email": _emailController.text.trim(),
        "createdAt": Timestamp.now(),
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      _showSnackRaw(e.toString());
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        _showSnackKey("password_too_weak");
        break;
      case 'email-already-in-use':
        _showSnackKey("email_already_exists");
        break;
      default:
        final msg = e.message;
        if (msg == null || msg.trim().isEmpty) {
          _showSnackKey("registration_failed");
        } else {
          _showSnackRaw(msg);
        }
    }
  }

  void _showSnackKey(String key) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(key.tr())),
    );
  }

  void _showSnackRaw(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  InputDecoration _inputStyle(String labelKey) {
    return InputDecoration(
      labelText: labelKey.tr(),
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white.withOpacity(0.12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<String> _uploadToCloudinary(XFile? pickedImage) async {
    final file = File(pickedImage!.path);

    String cloudName = "";
    String preset = "";

    final request = http.MultipartRequest(
      "POST",
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload'),
    );

    request.fields["upload_preset"] = preset;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final response = await request.send();
    final resBody = await response.stream.bytesToString();
    final decoded = json.decode(resBody);

    if (response.statusCode == 200) {
      return decoded['secure_url'];
    } else {
      throw Exception(decoded['error']['message']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFEDA75),
                  Color(0xFFFA7E1E),
                  Color(0xFFD62976),
                  Color(0xFF962FBF),
                  Color(0xFF4F5BD5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          /// Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 30),

                    /// Avatar
                    GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white24,
                        backgroundImage: pickedImage != null
                            ? FileImage(File(pickedImage!.path))
                            : null,
                        child: pickedImage == null
                            ? const Icon(Icons.add_a_photo, size: 40)
                            : null,
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// Fields
                    TextFormField(
                      controller: _emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputStyle("email"),
                      validator: (val) =>
                          val!.isEmpty ? "enter_email".tr() : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputStyle("full_name"),
                      validator: (val) =>
                          val!.contains(" ") ? null : "enter_full_name".tr(),
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputStyle("password"),
                      validator: (val) =>
                          val!.length < 6 ? "min_6_characters".tr() : null,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputStyle("confirm_password"),
                      validator: (val) => val != _passwordController.text
                          ? "passwords_dont_match".tr()
                          : null,
                    ),

                    const SizedBox(height: 25),

                    /// Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator()
                            : const Text("create_account").tr(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
