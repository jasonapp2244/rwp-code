// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  String? id;
  String? type;
  String? title;
  String? description;
  String? bookingId;
  String? driverId;
  String? employeeId;
  String? customerId;
  Timestamp? createdAt;
  String? senderId;
  bool? isRead;

  NotificationModel({
    this.id,
    this.title,
    this.description,
    this.bookingId,
    this.driverId,
    this.employeeId,
    this.customerId,
    this.createdAt,
    this.senderId,
    this.isRead,
  });

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    type = json['type'];
    driverId = json['driverId'];
    employeeId = json['employeeId'];
    description = json['description'];
    bookingId = json['bookingId'];
    customerId = json['customerId'];
    createdAt = json['createdAt'];
    senderId = json['senderId'];
    isRead = json['isRead'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['type'] = type;
    data['driverId'] = driverId ?? "";
    data['employeeId'] = employeeId ?? "";
    data['description'] = description;
    data['customerId'] = customerId ?? "";
    data['bookingId'] = bookingId;
    data['createdAt'] = createdAt;
    data['senderId'] = senderId;
    data['isRead'] = isRead ?? false;
    return data;
  }

  Map<String, dynamic> toNotificationJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['type'] = type;
    data['driverId'] = driverId ?? "";
    data['description'] = description;
    data['customerId'] = customerId ?? "";
    data['bookingId'] = bookingId;
    data['senderId'] = senderId;
    data['isRead'] = isRead ?? false;
    return data;
  }
}
