import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:whatsapp_bloc/utils/Utils/utils.dart';
import 'package:whatsapp_bloc/utils/enums/enums.dart';

import '../../../generated/assets.dart';

class ChatListTile extends StatelessWidget {
  final String? imageUrl;
  final String? userName;
  final String? time;
  final bool isUserImage;
  final bool isUnSeen;
  final VoidCallback? onTap;
  final ListTileType listTileType;
  final int unSeenCount;

  const ChatListTile({
    super.key,
    this.imageUrl,
    this.userName,
    this.time,
    this.isUserImage = false,
    this.onTap,
    this.listTileType = ListTileType.onUserTile,
    this.unSeenCount = 0,
    this.isUnSeen = false,
  });

  @override
  Widget build(BuildContext context) {
    return listTileType == ListTileType.onLoadingTile
        ? ListTile(
            leading: CircleAvatar(radius: 24, backgroundColor: Colors.white),
            title: Container(
              height: 12,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 8),
            ),
            subtitle: Container(height: 12, color: Colors.white, width: 150),
          )
        : listTileType == ListTileType.onUserTile
        ? Slidable(
            useTextDirection: true,
            endActionPane: ActionPane(
              motion: DrawerMotion(),
              extentRatio: 0.4,
              openThreshold: 0.4,
              children: [
                SlidableAction(
                  onPressed: (context) {},
                  backgroundColor: Colors.blue.withValues(alpha: 0.6),
                  foregroundColor: Colors.white,
                  icon: Icons.archive,
                  label: 'Archive',
                ),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 90.0),
                  child: Divider(),
                ),
                ListTile(
                  onTap: onTap,
                  leading: isUserImage
                      ? SizedBox(
                          height: 55,
                          width: 55,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: CachedNetworkImage(
                              placeholder: (context, url) =>
                                  Utils.shimmerEffect(
                                    Container(
                                      height: 55,
                                      width: 55,
                                      color: Colors.grey[300],
                                    ),
                                  ),
                              imageUrl: imageUrl ?? "",
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      : Container(
                          height: 80,
                          width: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: Image.asset(
                                Assets.imagesDownload,
                                fit: BoxFit.fill,
                              ).image,
                            ),
                          ),
                        ),
                  title: Text(userName ?? "Unknown"),
                  subtitle: Text("Last message here..."),
                  trailing: isUnSeen
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(time ?? "Time"),
                            Text(unSeenCount.toString()),
                          ],
                        )
                      : Text(time ?? ""),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 90.0),
                  child: Divider(),
                ),
              ],
            ),
          )
        : SizedBox.shrink();
  }
}
