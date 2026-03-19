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
    this.customerId,
    this.employeeId,
    this.createdAt,
    this.senderId,
    this.isRead,
  });

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    title = json['title']?.toString();
    type = json['type']?.toString(); // ✅ SAFE
    driverId = json['driverId']?.toString();
    description = json['description']?.toString();
    bookingId = json['bookingId']?.toString();
    customerId = json['customerId']?.toString();
    employeeId = json['employeeId']?.toString();
    createdAt = json['createdAt'] is Timestamp ? json['createdAt'] : null;
    senderId = json['senderId']?.toString();
    isRead = json['isRead'] is bool ? json['isRead'] : false;
  }


  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['type'] = type;
    data['driverId'] = driverId;
    data['description'] = description;
    data['customerId'] = customerId;
    data['bookingId'] = bookingId;
    data['employeeId'] = employeeId;
    data['createdAt'] = createdAt;
    data['senderId'] = senderId;
    data['isRead'] = isRead;
    return data;
  }

  Map<String, dynamic> toNotificationJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['type'] = type;
    data['driverId'] = driverId;
    data['description'] = description;
    data['customerId'] = customerId;
    data['employeeId'] = employeeId;
    data['bookingId'] = bookingId;
    data['isRead'] = isRead;
    data['senderId'] = senderId;
    return data;
  }
}
