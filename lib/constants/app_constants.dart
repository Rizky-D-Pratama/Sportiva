/// Global constants for Sportiva app
class AppConstants {
  /// Maximum duration in hours allowed for a single court booking
  static const int maxBookingDurationHours = 5;

  /// Minimum lead time in minutes required before court booking start time
  static const int minBookingLeadTimeMinutes = 30;

  /// Operational start hour (08.00 WIB)
  static const int operationalStartHour = 8;

  /// Operational end hour (24.00 WIB)
  static const int operationalEndHour = 24;

  /// Maximum advance booking days allowed (14 days from today)
  static const int maxAdvanceBookingDays = 14;

  /// Maximum advance venue/court closure days allowed (90 days from today)
  static const int maxVenueClosureAdvanceDays = 90;

  /// Maximum character length allowed for closure reason
  static const int maxClosureReasonLength = 40;

  /// Rasio (lebar : tinggi) bingkai dan crop foto lapangan
  static const double courtPhotoAspectRatio = 2.0;

  /// Sisi terpanjang foto asli yang disimpan (px)
  static const double courtPhotoMaxSourceSize = 2048;

  /// Lebar maksimal hasil crop foto lapangan (px)
  static const int courtPhotoOutputWidth = 1280;

  /// Ukuran file foto maksimal (5 MB)
  static const int courtPhotoMaxBytes = 5 * 1024 * 1024;

  /// App version
  static const String appVersion = '1.0.0';

  /// Formatted app name and version string
  static const String appTitleWithVersion = 'Sportiva • Versi $appVersion';
}
