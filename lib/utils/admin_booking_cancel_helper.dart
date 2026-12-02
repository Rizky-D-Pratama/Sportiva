import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../constants/app_icons.dart';
import '../data/booking_repository.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../widgets/app_modal.dart';
import 'booking_error_handler.dart';

/// Helper for admin booking cancellation dialog and outcome logic
class AdminBookingCancelHelper {
  /// Returns standard success snackbar message for an AdminCancelOutcome
  static String getOutcomeSnackbarMessage(AdminCancelOutcome outcome) {
    return switch (outcome) {
      AdminCancelOutcome.dibatalkan => 'Pemesanan dibatalkan.',
      AdminCancelOutcome.dibatalkanPerluRefund =>
        'Pemesanan dibatalkan. Proses refund manual.',
      AdminCancelOutcome.sudahTidakAktif => 'Pemesanan sudah tidak aktif.',
    };
  }

  /// Displays cancellation modal, invokes adminCancelBooking if confirmed,
  /// handles errors via BookingErrorHandler, and returns outcome or null.
  static Future<AdminCancelOutcome?> confirmAndCancel(
    BuildContext context,
    Booking booking,
  ) async {
    String message =
        'Pemesanan pelanggan akan dibatalkan. Anda tidak dapat mengembalikannya.';
    if (booking.status == BookingStatus.sudahBayar) {
      message += ' Pelanggan sudah membayar. Refund perlu Anda proses manual.';
    }

    final colors = context.appColors;
    final confirmed = await AppModal.show<bool>(
      context: context,
      iconPath: AppIcons.circleAlert,
      iconColor: colors.dangerForeground,
      title: 'Batalkan Pemesanan?',
      message: message,
      primaryButtonLabel: 'Ya, Batalkan',
      onPrimaryPressed: () => Navigator.pop(context, true),
      secondaryButtonLabel: 'Kembali',
      onSecondaryPressed: () => Navigator.pop(context, false),
    );

    if (confirmed != true) return null;

    if (!context.mounted) return null;

    try {
      final outcome =
          await AppConfig.bookingRepository.adminCancelBooking(booking.id);
      return outcome;
    } catch (e) {
      if (context.mounted) {
        await BookingErrorHandler.showErrorDialog(context, e, isAdmin: true);
      }
      if (e is BookingNotCancellableException ||
          e is BookingNotFoundException) {
        return AdminCancelOutcome.sudahTidakAktif;
      }
      return null;
    }
  }
}
