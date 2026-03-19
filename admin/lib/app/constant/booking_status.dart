import 'dart:ui';

import 'package:admin/app/utils/app_colors.dart';
import 'package:get/get.dart';

class BookingStatus {
  static const String bookingPlaced = "booking_placed";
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
      bookingStatus = 'OnHold';
    }
    return bookingStatus;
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
        return AppThemData.blue500;
      case ticketComplete:
        return AppThemData.success500;
      default:
        return AppThemData.greyShade500;
    }
  }

  static Color getStatusContainerColor(String? status, bool isDark) {
    switch (status) {
      case ticketPending:
        return isDark ? AppThemData.warning950 : AppThemData.warning50;
      case ticketActive:
        return isDark ? AppThemData.blue950 : AppThemData.blue50;
      case ticketComplete:
        return isDark ? AppThemData.success950 : AppThemData.success50;
      default:
        return isDark ? AppThemData.greyShade800 : AppThemData.greyShade200;
    }
  }
}
