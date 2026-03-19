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
  String? senderId;
  bool? isRead;
  Timestamp? createdAt;

  NotificationModel({
    this.id,
    this.type,
    this.title,
    this.description,
    this.bookingId,
    this.driverId,
    this.employeeId,
    this.customerId,
    this.senderId,
    this.isRead,
    this.createdAt,
  });

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    type = json['type'];
    description = json['description'];
    driverId = json['driverId'];
    bookingId = json['bookingId'];
    customerId = json['customerId'];
    employeeId = json['employeeId'];
    senderId = json['senderId'];
    isRead = json['isRead'] ?? false;
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['type'] = type;
    data['driverId'] = driverId ?? "";
    data['description'] = description;
    data['customerId'] = customerId ?? "";
    data['employeeId'] = employeeId ?? "";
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
    data['isRead'] = isRead;
    return data;
  }
}
