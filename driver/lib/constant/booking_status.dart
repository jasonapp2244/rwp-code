import 'dart:ui';

import 'package:driver/theme/app_them_data.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class BookingStatus {
  static const String bookingPlaced = "booking_placed";
  static const String driverAssigned = "driver_assigned";
  static const String bookingAccepted = "booking_accepted";
  static const String bookingOngoing = "booking_ongoing";
  static const String bookingCancelled = "booking_cancelled";
  static const String bookingCompleted = "booking_completed";
  static const String bookingRejected = "booking_rejected";
  static const String bookingOnHold = "booking_onHold";

  static String getBookingStatusTitle(String status) {
    String bookingStatus = '';
    if (status == bookingPlaced) {
      bookingStatus = 'Placed';
    } else if (status == bookingAccepted) {
      bookingStatus = 'Accepted';
    } else if (status == bookingOngoing) {
      bookingStatus = 'Ongoing';
    } else if (status == bookingCancelled) {
      bookingStatus = 'Cancelled';
    } else if (status == bookingCompleted) {
      bookingStatus = 'Completed';
    } else if (status == bookingRejected) {
      bookingStatus = 'Rejected';
    } else if (status == bookingOnHold) {
      bookingStatus = 'On Hold';
    }
    return bookingStatus;
  }

  static Color getBookingStatusTitleColor(String status) {
    Color color = const Color(0xff9d9d9d);
    if (status == bookingPlaced) {
      color = const Color(0xff9d9d9d);
    } else if (status == bookingAccepted) {
      color = const Color(0xff1EADFF);
    } else if (status == bookingOngoing) {
      color = const Color(0xffD19D00);
    } else if (status == bookingCancelled) {
      color = const Color(0xffFE7235);
    } else if (status == bookingCompleted) {
      color = const Color(0xff27C041);
    } else if (status == bookingRejected) {
      color = const Color(0xffFE7235);
    } else if (status == bookingOnHold) {
      color = Color(0xffFFC107);
    }
    return color;
  }
}

class SupportTicketStatus {
  static const String ticketPending = "pending";
  static const String ticketActive = "active";
  static const String ticketComplete = "complete";

  static String getStatusText(String? status) {
    switch (status) {
      case ticketPending:
        return "Pending".tr;
      case ticketActive:
        return "Active".tr;
      case ticketComplete:
        return "Completed".tr;
      default:
        return "Unknown";
    }
  }

  static Color getStatusColor(String? status) {
    switch (status) {
      case ticketPending:
        return AppThemData.warning500;
      case ticketActive:
        return AppThemData.info500;
      case ticketComplete:
        return AppThemData.success500;
      default:
        return AppThemData.grey500;
    }
  }

  static Color getStatusContainerColor(String? status, bool isDark) {
    switch (status) {
      case ticketPending:
        return isDark ? AppThemData.warning950 : AppThemData.warning50;
      case ticketActive:
        return isDark ? AppThemData.info950 : AppThemData.info50;
      case ticketComplete:
        return isDark ? AppThemData.success950 : AppThemData.success50;
      default:
        return isDark ? AppThemData.grey800 : AppThemData.grey200;
    }
  }
}
