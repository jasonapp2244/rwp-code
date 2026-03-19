// ignore_for_file: depend_on_referenced_packages

import 'package:driver/app/models/chat_model/chat_model.dart';
import 'package:driver/constant/booking_status.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant_widgets/app_bar_with_border.dart';
import 'package:driver/theme/app_them_data.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutterflow_paginate_firestore/paginate_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controllers/help_chat_screen_controller.dart';

class HelpChatScreenView extends GetView<HelpChatScreenController> {
  const HelpChatScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX(
      init: HelpChatScreenController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme() ? AppThemData.black : AppThemData.white,
          appBar: AppBarWithBorder(
            title: "Chat with Us".tr,
            bgColor: themeChange.isDarkTheme() ? AppThemData.black : AppThemData.white,
          ),
          body: controller.isLoading.value
              ? Constant.loader()
              : Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    children: [
                      Expanded(
                        child: PaginateFirestore(
                          scrollDirection: Axis.vertical,
                          query: FireStoreUtils.fireStore
                              .collection(CollectionName.helpSupportTicket)
                              .doc(controller.helpSupportChatModel.value.id)
                              .collection("chats")
                              .orderBy("timestamp", descending: true),
                          itemBuilderType: PaginateBuilderType.listView,
                          isLive: true,
                          reverse: true,
                          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                          onEmpty: Constant.showEmptyView(message: "No conversation found".tr),
                          itemBuilder: (context, documentSnapshots, index) {
                            final hasStaticMessage = controller.helpSupportChatModel.value.issue?.isNotEmpty ?? false;
                            ChatModel chatModel;
                            if (hasStaticMessage && index == documentSnapshots.length) {
                              chatModel = ChatModel(
                                message: controller.helpSupportChatModel.value.issue!,
                                timestamp: Timestamp.now(),
                                senderId: Constant.userModel!.id.toString(),
                              );
                            } else {
                              chatModel = ChatModel.fromJson(documentSnapshots[index].data() as Map<String, dynamic>);
                            }
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                              child: chatBubbles(
                                chatModel.senderId == Constant.userModel!.id.toString() ? true : false,
                                chatModel,
                                themeChange,
                              ),
                            );
                          },
                        ),
                      ),
                      if (controller.helpSupportChatModel.value.employeeId != null &&
                          controller.helpSupportChatModel.value.employeeId!.isNotEmpty &&
                          controller.helpSupportChatModel.value.status != SupportTicketStatus.ticketComplete &&
                          controller.helpSupportChatModel.value.status != SupportTicketStatus.ticketPending)
                        TextFormField(
                          keyboardType: TextInputType.text,
                          textCapitalization: TextCapitalization.sentences,
                          controller: controller.messageController.value,
                          textAlign: TextAlign.start,
                          maxLines: null,
                          minLines: 1,
                          textInputAction: TextInputAction.done,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: themeChange.isDarkTheme() ? AppThemData.grey400 : AppThemData.grey500,
                            fontWeight: FontWeight.w400,
                          ),
                          decoration: InputDecoration(
                              errorStyle: const TextStyle(color: Colors.red),
                              isDense: true,
                              fillColor: themeChange.isDarkTheme() ? AppThemData.grey900 : AppThemData.grey50,
                              filled: true,
                              enabled: true,
                              suffixIcon: InkWell(
                                onTap: () {
                                  if (controller.messageController.value.text.trim().isNotEmpty) {
                                    controller.sendMessage();
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(2, 2, 16, 2),
                                  child: SvgPicture.asset(
                                    "assets/icon/ic_send.svg",
                                    height: 15,
                                    width: 15,
                                  ),
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                              disabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(100)), borderSide: BorderSide(color: Colors.transparent)),
                              focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(100)), borderSide: BorderSide(color: Colors.transparent)),
                              enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(100)), borderSide: BorderSide(color: Colors.transparent)),
                              errorBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(100)), borderSide: BorderSide(color: Colors.transparent)),
                              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(100)), borderSide: BorderSide(color: Colors.transparent)),
                              hintText: "Type your message here...".tr,
                              hintStyle: GoogleFonts.inter(
                                fontSize: 16,
                                color: themeChange.isDarkTheme() ? AppThemData.grey400 : AppThemData.grey500,
                              )),
                        ).paddingOnly(top: 8),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Row chatBubbles(bool isMe, ChatModel chatModel, themeChange) {
    return Row(
      mainAxisAlignment: isMe == false ? MainAxisAlignment.start : MainAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
                color: isMe
                    ? themeChange.isDarkTheme()
                        ? AppThemData.primary900
                        : AppThemData.primary100
                    : themeChange.isDarkTheme()
                        ? AppThemData.grey800
                        : AppThemData.grey100,
                borderRadius: isMe
                    ? const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                        bottomLeft: Radius.circular(8),
                      )
                    : const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      )),
            child: Column(
              crossAxisAlignment: isMe == false ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chatModel.message ?? "",
                      maxLines: 4,
                      style: GoogleFonts.inter(fontSize: 14, color: themeChange.isDarkTheme() ? AppThemData.white : AppThemData.black),
                    )
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Text("${Constant.timestampToDate(chatModel.timestamp!)} at ${Constant.timestampToTime12Hour(chatModel.timestamp!)}",
                    style: GoogleFonts.inter(fontSize: 12, color: themeChange.isDarkTheme() ? AppThemData.white : AppThemData.black)),
              ],
            ),
          ).paddingOnly(left: isMe == false ? 0 : 70, right: isMe == false ? 70 : 0),
        ),
      ],
    );
  }
}
