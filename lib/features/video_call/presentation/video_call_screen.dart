import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

class VideoCallScreen extends StatelessWidget {
  final String userId;
  final String callId;

  const VideoCallScreen(
      {super.key, required this.userId, required this.callId});

  @override
  Widget build(BuildContext context) {
    const int appID = 865542495;
    const String appSign =
        '44edd3e500164509bc5dc79949cc849dfb23e1dbead65edb9a23ffd23455cea6';

    return SafeArea(
      child: ZegoUIKitPrebuiltCall(
          appID: appID,
          appSign: appSign,
          userID: userId,
          userName: 'User_$userId',
          callID: callId,
          config: ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()),
    );
  }
}
