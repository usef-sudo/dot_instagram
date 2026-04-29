import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AddPostScreen extends StatefulWidget {
  final String userId;
  final String? postId;
  final QueryDocumentSnapshot<Object?>? post;

  const AddPostScreen({
    super.key,
    required this.userId,
    required this.postId,
    required this.post,
  });

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final picker = ImagePicker();
  final _captionController = TextEditingController();

  XFile? pickedImage;
  bool _isLoading = false;

  @override
  void dispose() {
    _captionController.dispose();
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
              title: const Text("Camera"),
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
              title: const Text("Gallery"),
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

  Future<void> _addPost() async {
    if (pickedImage == null) {
      _showSnack("Please select an image");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final imageUrl = await _uploadToCloudinary(pickedImage);

      await FirebaseFirestore.instance.collection("posts").add({
        "userId": widget.userId,
        "image": imageUrl,
        "caption": _captionController.text.trim(),
        "createdAt": Timestamp.now(),
      });

      _showSnack("Post added");

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _showSnack(e.toString());
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _editPost() async {
    if (pickedImage == null) {
      _showSnack("Please select an image");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final imageUrl = await _uploadToCloudinary(pickedImage);

      await FirebaseFirestore.instance
          .collection("posts")
          .doc(widget.postId)
          .set({
            "userId": widget.userId,
            "image": imageUrl,
            "caption": _captionController.text.trim(),
            "createdAt": Timestamp.now(),
          });

      _showSnack("Post added");

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _showSnack(e.toString());
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<String> _uploadToCloudinary(XFile? pickedImage) async {
    final file = File(pickedImage!.path);

    String cloudName = "23456";
    String preset = "234567";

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

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    if (widget.post != null) {
      _captionController.text = widget.post!["caption"];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// 🌈 Gradient Background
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
            child: Column(
              children: [
                /// AppBar
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Text(
                      "New Post",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                /// Image Picker
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: (widget.post != null && pickedImage == null)
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.network(
                              widget.post!["image"],

                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          )
                        : pickedImage == null
                        ? const Center(
                            child: Icon(
                              Icons.add_a_photo,
                              size: 50,
                              color: Colors.white,
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.file(
                              File(pickedImage!.path),
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                /// Caption
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _captionController,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Write a caption...",
                      hintStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                /// Button
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : widget.post == null
                          ? _addPost
                          : _editPost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : Text(widget.post == null ? "Share" : "Edit"),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
