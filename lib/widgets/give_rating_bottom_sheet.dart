
import 'package:flutter/material.dart';
import '../data/booking_repository.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import 'app_bottom_sheet.dart';
import 'app_button.dart';
import 'app_info_notice.dart';
import 'app_star_rating.dart';

/// Opens the rating bottom sheet for a finished booking.
Future<bool?> showGiveRatingBottomSheet({
  required BuildContext context,
  required Booking booking,
  required Future<void> Function(int) onRatingSubmitted,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (context) => GiveRatingBottomSheet(
      booking: booking,
      onRatingSubmitted: onRatingSubmitted,
    ),
  );
}

/// Content for the rating bottom sheet.
class GiveRatingBottomSheet extends StatefulWidget {
  final Booking booking;
  final Future<void> Function(int) onRatingSubmitted;

  const GiveRatingBottomSheet({
    super.key,
    required this.booking,
    required this.onRatingSubmitted,
  });

  @override
  State<GiveRatingBottomSheet> createState() =>
      _GiveRatingBottomSheetState();
}

class _GiveRatingBottomSheetState extends State<GiveRatingBottomSheet> {
  late int _selectedRating;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.booking.rating ?? 0;
  }

  Future<void> _submitRating() async {
    if (_selectedRating <= 0 || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.onRatingSubmitted(_selectedRating);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
        if (e is BookingNetworkException) {
          _errorMessage =
          'Koneksi terputus. Periksa jaringan internet Anda.';
        } else if (e is BookingException &&
            e.message != null &&
            e.message!.isNotEmpty) {
          _errorMessage = e.message;
        } else {
          _errorMessage =
          'Gagal menyimpan penilaian. Silakan coba lagi.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isEditing = widget.booking.rating != null;

    return AppBottomSheet(
      title: isEditing ? 'Edit penilaian' : 'Beri penilaian',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.booking.courtName,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                '${widget.booking.date} • ${widget.booking.timeRange}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24.0),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bagaimana pengalaman bermainmu?',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8.0),
              Center(
                child: AppStarRating(
                  rating: _selectedRating,
                  onChanged: _isSubmitting
                      ? null
                      : (val) {
                    setState(() {
                      _selectedRating = val;
                      _errorMessage = null;
                    });
                  },
                  iconSize: 32.0,
                ),
              ),
              const SizedBox(height: 8.0),
              Center(
                child: Text(
                  'Pilih 1–5 bintang',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 16.0),
            AppInfoNotice(
              message: _errorMessage!,
              variant: AppInfoNoticeVariant.danger,
            ),
          ],

          const SizedBox(height: 24.0),

          AppButton(
            label: _isSubmitting
                ? 'Menyimpan...'
                : isEditing
                ? 'Simpan perubahan'
                : 'Kirim penilaian',
            onPressed: _selectedRating > 0 && !_isSubmitting
                ? _submitRating
                : null,
          ),
        ],
      ),
    );
  }
}
