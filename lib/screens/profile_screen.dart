import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dot_instagram/screens/splash_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'add_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            /// 👤 USER INFO
            FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection("users")
                  .doc(userId)
                  .get(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  );
                }

                final data = snapshot.data!;
                final name = data['fullName'] ?? "";
                final image = data['userImage'] ?? "";

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 45,
                            backgroundImage: image.isNotEmpty
                                ? NetworkImage(image)
                                : null,
                            child: image.isEmpty
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          const SizedBox(width: 15),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      IconButton(
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          final SharedPreferences prefs =
                              await SharedPreferences.getInstance();

                          prefs.remove("userID");

                          // Navigator.pushReplacement(
                          //   context,
                          //   MaterialPageRoute(
                          //     builder: (context) => SplashScreen(),
                          //   ),
                          // );
                        },
                        icon: Icon(Icons.logout, color: Colors.red),
                      ),
                    ],
                  ),
                );
              },
            ),

            const Divider(),

            /// 🧱 POSTS GRID
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("posts")
                   .where("userId", isEqualTo: userId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: Text("You don't have any posts yet"),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No posts yet",
                        style: TextStyle(fontSize: 16),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(5),
                    itemCount: docs.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 5,
                          mainAxisSpacing: 5,
                        ),
                    itemBuilder: (context, index) {
                      final post = docs[index];
                      final image = post['image'];

                      return GestureDetector(
                        onLongPress: () {
                          _showPostOptions(context, post.id, post);
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(image, fit: BoxFit.cover),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),

        /// ➕ ADD POST
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return AddPostScreen(
                    userId: userId,
                    postId: null,
                    post: null,
                  );
                },
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  /// 🔥 Bottom Sheet (Edit / Delete)
  void _showPostOptions(
    BuildContext context,
    String postId,
    QueryDocumentSnapshot<Object?> post,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("Edit"),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return AddPostScreen(
                        userId: userId,
                        postId: postId,
                        post: post,
                      );
                    },
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Delete"),
              onTap: () async {
                Navigator.pop(context);

                await FirebaseFirestore.instance
                    .collection("posts")
                    .doc(postId)
                    .delete();

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("Post deleted")));
              },
            ),
          ],
        ),
      ),
    );
  }
}
