import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("posts")
          .orderBy("createdAt", descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final posts = snapshot.data!.docs;

        if (posts.isEmpty) {
          return const Center(child: Text("No posts yet"));
        }

        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            final userId = post['userId'];
            final image = post['image'];
            final caption = post['caption'];
            final tag = post['tag'];

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection("users")
                  .doc(userId)
                  .get(),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData) {
                  return const SizedBox(
                    height: 300,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final user = userSnapshot.data!;
                final name = user['fullName'] ?? "";
                final userImage = user['userImage'] ?? "";

                return _PostItem(
                  name: name,
                  userImage: userImage,
                  postImage: image,
                  caption: caption,
                  tag: tag,
                );
              },
            );
          },
        );
      },
    );
  }
}

/// 🔥 POST ITEM WIDGET (clean separation)
class _PostItem extends StatelessWidget {
  final String name;
  final String userImage;
  final String postImage;
  final String caption;
  final String tag;

  const _PostItem({
    required this.name,
    required this.userImage,
    required this.postImage,
    required this.caption,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 👤 USER INFO
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: userImage.isNotEmpty
                        ? NetworkImage(userImage)
                        : null,
                    child: userImage.isEmpty ? const Icon(Icons.person) : null,
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              Chip(label: Text(tag)),
            ],
          ),

          /// 🖼 IMAGE
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              postImage,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
            ),
          ),

          /// 📝 CAPTION
          if (caption.isNotEmpty)
            Padding(padding: const EdgeInsets.all(10), child: Text(caption)),
        ],
      ),
    );
  }
}
