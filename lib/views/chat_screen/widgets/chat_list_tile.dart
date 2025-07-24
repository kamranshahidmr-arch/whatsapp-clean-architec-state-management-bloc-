import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ChatListTile extends StatelessWidget {
  final String? imageUrl;
  final String? userName;

  const ChatListTile({super.key, this.imageUrl, this.userName});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        height: 70,
        width: 70,
        decoration: BoxDecoration(shape: BoxShape.circle),
        child: CachedNetworkImage(imageUrl: imageUrl ?? "", fit: BoxFit.cover),
      ),
      title: Text(userName ?? "Unknown"),
      subtitle: Text("Last message here..."),
      trailing: Text("12:00 PM"),
    );
  }
}
