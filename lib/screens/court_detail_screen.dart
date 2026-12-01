import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../config/app_config.dart';
import '../constants/app_constants.dart';
import '../constants/app_icons.dart';
import '../data/booking_repository.dart';
import '../data/repositories/supabase_auth_repository.dart';
import '../models/court.dart';
import '../models/unavailable_time_slot.dart';
import '../theme/app_theme.dart';
import '../widgets/app_calendar.dart';
import '../widgets/app_image.dart';
import '../widgets/app_info_notice.dart';
import 'booking_summary_screen.dart';
import '../widgets/time_select_bottom_sheet.dart';
import '../widgets/venue_contact_row.dart';
import '../widgets/app_button.dart';
import '../widgets/app_field.dart';
import '../widgets/app_badge.dart';
import '../widgets/app_sticky_bottom_bar.dart';

/// Screen displaying detailed information for a selected Court
class CourtDetailScreen extends StatefulWidget {
  final Court court;
  final DateTime? initialDate;
  final int? initialStartHour;

  const CourtDetailScreen({
    super.key,
    required this.court,
    this.initialDate,
    this.initialStartHour,
  });

  @override
  State<CourtDetailScreen> createState() => _CourtDetailScreenState();
}

class _CourtDetailScreenState extends State<CourtDetailScreen> {
  late DateTime _selectedDate;
  int? _selectedStartHour; // e.g. 18 for 18.00
  int? _selectedDurationHours; // e.g. 2 for 2 hours

  List<UnavailableTimeSlot> _unavailableSlots = [];
  bool _isLoadingSchedule = false;
  String? _scheduleErrorMessage;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (widget.initialDate != null) {
      _selectedDate = DateTime(
        widget.initialDate!.year,
        widget.initialDate!.month,
        widget.initialDate!.day,
      );
    } else {
      _selectedDate = today;
    }
    _selectedStartHour = widget.initialStartHour;
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoadingSchedule = true;
      _scheduleErrorMessage = null;
    });
    try {
      final slots = await AppConfig.bookingRepository.getVenueAvailability(
        venueId: widget.court.venue.id,
        date: _selectedDate,
        courtId: widget.court.id,
      );
      if (!mounted) return;
      setState(() {
        _unavailableSlots = slots;
        _isLoadingSchedule = false;
      });
    } catch (e) {
      if (!mounted) return;
      final isNet = isNetworkError(e) || e is BookingNetworkException;
      setState(() {
        _isLoadingSchedule = false;
        _scheduleErrorMessage = isNet
            ? 'Gagal memuat jadwal. Periksa jaringan internet Anda.'
            : 'Terjadi kesalahan pada server. Silakan coba beberapa saat lagi.';
      });
    }
  }

  bool _isHourUnavailable(int hour) {
    final nowWib = DateTime.now().toUtc().add(const Duration(hours: 7));
    final todayWib = DateTime(nowWib.year, nowWib.month, nowWib.day);
    final isToday = _selectedDate.year == todayWib.year &&
        _selectedDate.month == todayWib.month &&
        _selectedDate.day == todayWib.day;

    if (isToday) {
      final slotStart = DateTime.utc(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        hour,
      );
      if (slotStart.difference(nowWib).inMinutes < AppConstants.minBookingLeadTimeMinutes) {
        return true;
      }
    }

    for (final slot in _unavailableSlots) {
      if (hour >= slot.startHour && hour < slot.endHour) {
        return true;
      }
    }

    return false;
  }

  bool _hasAvailableStartHours() {
    for (int h = AppConstants.operationalStartHour;
        h < AppConstants.operationalEndHour;
        h++) {
      if (!_isHourUnavailable(h)) {
        return true;
      }
    }
    return false;
  }

  int _calculateMaxAvailableDuration(int startHour) {
    int maxHours = 0;
    for (int h = startHour; h < AppConstants.operationalEndHour; h++) {
      if (_isHourUnavailable(h) && h != startHour) {
        break;
      }
      maxHours++;
      if (maxHours >= AppConstants.maxBookingDurationHours) {
        break;
      }
    }
    return maxHours;
  }

  void _openTimeSelectBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return TimeSelectBottomSheet(
          selectedDate: _selectedDate,
          unavailableSlots: _unavailableSlots,
          onTimeSelected: (hour) {
            setState(() {
              _selectedStartHour = hour;
              _selectedDurationHours = null; // Reset duration when start hour changes
            });
          },
        );
      },
    );
  }

  String _formatMonthAbbrev(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final baseBg = theme.scaffoldBackgroundColor;
    final cardBg = colors.surfaceCard;
    final textPrimary =
        colors.textPrimary;
    final textSecondary =
        colors.textSecondary;
    final borderColor =
        colors.borderDefault;
    final successFg =
        colors.successForeground;

    final hasAvailableHours = _hasAvailableStartHours();
    final maxDuration = _selectedStartHour != null
        ? _calculateMaxAvailableDuration(_selectedStartHour!)
        : 0;

    final isBookingValid = _selectedStartHour != null &&
        _selectedDurationHours != null &&
        _selectedDurationHours! > 0;

    final endHour = isBookingValid
        ? _selectedStartHour! + _selectedDurationHours!
        : null;

    final totalPrice = isBookingValid
        ? widget.court.pricePerHour * _selectedDurationHours!
        : 0;

    final formattedDateText =
        '${_selectedDate.day} ${_formatMonthAbbrev(_selectedDate.month)}';

    final bookingSummaryText = isBookingValid
        ? '$formattedDateText • ${_selectedStartHour! < 10 ? '0$_selectedStartHour.00' : '$_selectedStartHour.00'} – ${endHour! < 10 ? '0$endHour.00' : '$endHour.00'} • $_selectedDurationHours jam'
        : 'Pilih tanggal, jam mulai & durasi';

    return Scaffold(
      backgroundColor: baseBg,
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.paddingXLarge,
                  vertical: AppTheme.paddingLarge,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. App Header (Back Arrow & Title)
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(100.0),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: SvgPicture.asset(
                              AppIcons.arrowLeft,
                              width: AppTheme.iconSizeMedium,
                              height: AppTheme.iconSizeMedium,
                              colorFilter: ColorFilter.mode(
                                textPrimary,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          'Detail Lapangan',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),

                    // 2. Court Photography
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppTheme.borderRadiusMedium),
                      child: AspectRatio(
                        aspectRatio: AppConstants.courtPhotoAspectRatio,
                        child: AppImage(
                          imagePath: widget.court.imageUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // 3. Court Information Header
                    Text(
                      widget.court.name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: textPrimary,
                        fontSize: 23.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6.0),

                    // Venue & Rating
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppIcons.building,
                          width: AppTheme.iconSizeSmall + 2.0,
                          height: AppTheme.iconSizeSmall + 2.0,
                          colorFilter: ColorFilter.mode(
                            textSecondary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Expanded(
                          child: Text(
                            '${widget.court.venue.name} • ★ ${widget.court.rating.toString().replaceAll('.', ',')} (${widget.court.reviewCount} ulasan)',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6.0),

                    // Location
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppIcons.mapPin,
                          width: AppTheme.iconSizeSmall + 2.0,
                          height: AppTheme.iconSizeSmall + 2.0,
                          colorFilter: ColorFilter.mode(
                            textSecondary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        Expanded(
                          child: Text(
                            widget.court.venue.location,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (widget.court.venue.contactNumber != null &&
                        widget.court.venue.contactNumber!.isNotEmpty) ...[
                      const SizedBox(height: 6.0),
                      VenueContactRow(
                        phoneNumber: widget.court.venue.contactNumber!,
                      ),
                    ],
                    const SizedBox(height: 10.0),

                    // Facility Badges
                    Wrap(
                      spacing: AppTheme.paddingSmall,
                      runSpacing: AppTheme.paddingSmall,
                      children: [
                        for (final facility in widget.court.facilities)
                          AppBadge(label: facility, variant: AppBadgeVariant.success),
                      ],
                    ),
                    const SizedBox(height: 12.0),

                    // Description
                    Text(
                      widget.court.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12.0),

                    // Price
                    Text(
                      widget.court.formattedPrice,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: successFg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // 4. Section: Date & Time Picker Header
                    Text(
                      'Pilih tanggal & waktu',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12.0),

                    // 5. Date Picker Calendar
                    AppCalendar(
                      selectedDate: _selectedDate,
                      onDateSelected: (date) {
                        setState(() {
                          _selectedDate = date;
                          _selectedStartHour = null; // Reset time selection on date change
                          _selectedDurationHours = null;
                        });
                        _loadSchedule();
                      },
                    ),
                    const SizedBox(height: 16.0),

                    // 6. Operational Hours Text
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jam operasional',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          '08.00 – 24.00 WIB',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),

                    // 7. Time Information Card ("Waktu tidak tersedia" / Loading / Error)
                    if (_isLoadingSchedule)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_scheduleErrorMessage != null)
                      AppInfoNotice(
                        message: _scheduleErrorMessage!,
                        variant: AppInfoNoticeVariant.danger,
                      )
                    else if (_unavailableSlots.isNotEmpty)
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius:
                              BorderRadius.circular(AppTheme.borderRadiusLarge),
                          border: Border.all(color: borderColor, width: 1.0),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(32, 40, 32, 0.03),
                              blurRadius: 16.0,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(AppTheme.paddingLarge),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Waktu tidak tersedia',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12.0),
                            Column(
                              children: _unavailableSlots.map((slot) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: _buildUnavailableSlotRow(
                                    slot: slot,
                                    theme: theme,
                                    colors: colors,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16.0),

                    // 8. Time Input Row (Jam mulai & Durasi)
                    Row(
                      children: [
                        // Jam Mulai Input Field
                        Expanded(
                          child: AppField(
                            label: 'Jam mulai',
                            trailingIconPath: AppIcons.clock,
                            enabled: !_isLoadingSchedule && _scheduleErrorMessage == null && hasAvailableHours,
                            onTap: _openTimeSelectBottomSheet,
                            child: Text(
                              !hasAvailableHours
                                  ? 'Tidak ada jam tersedia'
                                  : _selectedStartHour != null
                                  ? '${_selectedStartHour!.toString().padLeft(2, '0')}.00'
                                  : 'Pilih jam',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: !hasAvailableHours
                                    ? colors.dangerForeground
                                    : _selectedStartHour != null
                                    ? colors.textPrimary
                                    : colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12.0),

                        // Durasi Input Field (Dropdown)
                        Expanded(
                          child: PopupMenuButton<int>(
                            tooltip: '',
                            position: PopupMenuPosition.under,
                            enabled: !_isLoadingSchedule && _scheduleErrorMessage == null && _selectedStartHour != null && maxDuration > 0,
                            onSelected: (d) => setState(() => _selectedDurationHours = d),
                            itemBuilder: (context) => [
                              for (int d = 1; d <= maxDuration; d++)
                                PopupMenuItem<int>(value: d, child: Text('$d jam')),
                            ],
                            child: AppField(
                              label: 'Durasi',
                              trailingIconPath: AppIcons.chevronDown,
                              enabled: !_isLoadingSchedule && _scheduleErrorMessage == null && _selectedStartHour != null && maxDuration > 0,
                              child: Text(
                                _selectedDurationHours != null
                                    ? '$_selectedDurationHours jam'
                                    : 'Pilih durasi',
                                style: TextStyle(
                                  color: _selectedDurationHours != null
                                      ? colors.textPrimary
                                      : colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Actions Bar
            AppStickyBottomBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bookingSummaryText,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              isBookingValid
                                  ? 'Rp${_formatNumber(totalPrice)}'
                                  : 'Rp0',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  AppButton(
                    label: 'Booking Sekarang',
                    onPressed: (isBookingValid && !_isLoadingSchedule && _scheduleErrorMessage == null)
                        ? () async {
                            final result = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookingSummaryScreen(
                                  court: widget.court,
                                  selectedDate: _selectedDate,
                                  startHour: _selectedStartHour!,
                                  durationHours: _selectedDurationHours!,
                                ),
                              ),
                            );

                            if (result == true) {
                              if (!mounted) return;
                              setState(() {
                                _selectedStartHour = null;
                                _selectedDurationHours = null;
                              });
                              _loadSchedule();
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnavailableSlotRow({
    required UnavailableTimeSlot slot,
    required ThemeData theme,
    required AppCustomColors colors,
  }) {
    Color statusBg;
    Color statusFg;

    switch (slot.statusType) {
      case SlotStatusType.booked:
        statusBg = colors.dangerBackground;
        statusFg = colors.dangerForeground;
        break;
      case SlotStatusType.onHold:
        statusBg = colors.warningBackground;
        statusFg = colors.warningForeground;
        break;
      case SlotStatusType.closed:
        statusBg = colors.neutralBackground;
        statusFg = colors.neutralForeground;
        break;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: colors.borderDefault, width: 1.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                slot.timeRangeText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 5.0,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(100.0),
                ),
                child: Text(
                  slot.statusLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusFg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4.0),
          Text(
            slot.note,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}