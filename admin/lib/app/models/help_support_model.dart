// ignore_for_file: depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart';

class HelpSupportModel {
  String? id;
  String? bookingId;
  String? issue;
  String? status;
  String? employeeId;
  String? userId;
  String? rideType;
  Timestamp? openAt;
  Timestamp? closeAt;
  List<String>? photo;
  String? type;

  HelpSupportModel({
    this.id,
    this.bookingId,
    this.issue,
    this.status,
    this.rideType,
    this.openAt,
    this.closeAt,
    this.type,
    this.photo,
    this.employeeId,
    this.userId,
  });

  HelpSupportModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    bookingId = json['bookingId'];
    issue = json['issue'];
    status = json['status'];
    employeeId = json['employeeId'];
    rideType = json['rideType'];
    userId = json['userId'];
    openAt = json['openAt'];
    closeAt = json['closeAt'];
    photo = (json['photo'] as List?)?.map((e) => e.toString()).toList() ?? [];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['bookingId'] = bookingId;
    data['issue'] = issue;
    data['status'] = status;
    data['employeeId'] = employeeId;
    data['userId'] = userId;
    data['rideType'] = rideType;
    data['openAt'] = openAt;
    data['closeAt'] = closeAt;
    data['photo'] = photo;
    data['type'] = type;
    return data;
  }
}

class HelpReasonModel {
  String? id;
  String? reason;
  String? description;
  bool? allowImageUpload;
  String? type;

  HelpReasonModel({
    this.reason,
    this.id,
    this.description,
    this.allowImageUpload,
    this.type,
  });

  HelpReasonModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    reason = json['reason'];
    description = json['description'];
    allowImageUpload = json['allowImageUpload'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['reason'] = reason;
    data['description'] = description;
    data['allowImageUpload'] = allowImageUpload;
    data['type'] = type;
    return data;
  }
}
