import 'dart:typed_data';
import '../config/app_config.dart';
import '../constants/app_constants.dart';
import '../models/booking.dart';
import '../models/court.dart';
import '../models/photo_crop.dart';
import '../models/unavailable_time_slot.dart';
import '../models/venue_closure.dart';
import 'mock_data.dart';

/// Result returned from adding a venue/court closure
class ClosureSaveResult {
  final bool saved;
  final int conflictCount;
  final String? closureId;

  const ClosureSaveResult({
    required this.saved,
    required this.conflictCount,
    this.closureId,
  });
}

/// Exception thrown when network connection fails during Court operations
class CourtNetworkException implements Exception {
  const CourtNetworkException();
}

/// Exception thrown when server error occurs during Court operations
class CourtServerException implements Exception {
  final String? details;
  const CourtServerException([this.details]);
}

/// Exception thrown when a court with the same name already exists in the venue
class CourtDuplicateNameException implements Exception {
  const CourtDuplicateNameException();
}

/// Exception thrown when closure overlaps with another closure in the same scope (BK012)
class ClosureOverlapException implements Exception {
  const ClosureOverlapException();
}

/// Exception thrown when user is not admin of the venue/court (BK010)
class ClosureNotAdminException implements Exception {
  const ClosureNotAdminException();
}

/// Abstract repository contract for Court (Lapangan) & Schedule Closure data operations
abstract class CourtRepository {
  Future<List<Court>> getAllCourts();
  Future<List<Court>> getPopularCourts();
  Future<List<Court>> getCourtsByCategory(String category);
  Future<List<Court>> searchCourts(String query);
  Future<List<Court>> getAdminCourts();
  Future<String> addCourt(Court court);


  /// Mengunggah hasil crop (dan foto asli bila baru), lalu mencatatnya
  /// pada lapangan. Salah satu dari [newOriginalBytes] atau
  /// [existingOriginalPath] harus terisi.
  Future<void> saveCourtPhoto({
    required String courtId,
    required Uint8List croppedBytes,
    required PhotoCrop crop,
    Uint8List? newOriginalBytes,
    String? newOriginalExtension,
    String? existingOriginalPath,
  });

  /// Mengunduh foto asli untuk disesuaikan ulang.
  Future<Uint8List> downloadCourtPhoto(String path);
  Future<void> updateCourt(Court court);
  Future<void> deleteCourt(String courtId);
  Future<String> getUserName();
  Future<String> getGreeting();

  // Venue & Court Closures Management
  Future<List<VenueClosure>> getVenueClosures({
    required String venueId,
    required DateTime date,
  });

  Future<List<UnavailableTimeSlot>> getMergedUnavailableSlots({
    required String courtId,
    required DateTime date,
  });

  Future<ClosureSaveResult> addVenueClosure(
    VenueClosure closure, {
    bool confirmed = false,
  });

  Future<void> deleteVenueClosure(String closureId);

  Future<bool> isFullDayVenueClosed({
    required String venueId,
    required DateTime date,
  });

  Future<bool> isFullDayCourtClosed({
    required String courtId,
    required DateTime date,
  });
}

/// Helper to compare dates ignoring time component
bool _isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Fake implementation of CourtRepository using MockData
class FakeCourtRepository implements CourtRepository {
  /// In-memory storage of admin venue courts
  static final List<Court> _adminCourts = List.from(MockData.allCourts);

  Court? _findCourtByIdOrName(String courtId) {
    for (final c in _adminCourts) {
      if (c.id == courtId) return c;
    }
    final target = courtId.toLowerCase().trim();
    for (final c in _adminCourts) {
      if (c.name.toLowerCase() == target) return c;
    }
    return null;
  }

  /// In-memory storage of venue and court closures
  static final List<VenueClosure> _venueClosures = _initMockClosures();

  static List<VenueClosure> _initMockClosures() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dayAfterTomorrow = today.add(const Duration(days: 2));

    return [
      // 1. Penutupan satu lapangan hari ini (Arena Futsal A, 13.00 - 14.00, Perawatan)
      VenueClosure(
        id: 'closure_today_futsal',
        venueId: MockData.sportivaCenter.id,
        courtId: 'court_1',
        date: today,
        startHour: 13,
        endHour: 14,
        reason: 'Perawatan',
      ),
      // 2. Penutupan satu lapangan besok (Arena Futsal A, 13.00 - 14.00, Perawatan)
      VenueClosure(
        id: 'closure_tomorrow_futsal',
        venueId: MockData.sportivaCenter.id,
        courtId: 'court_1',
        date: tomorrow,
        startHour: 13,
        endHour: 14,
        reason: 'Perawatan',
      ),
      // 3. Penutupan venue seharian lusa (Seluruh Sportiva Center, 08.00 - 24.00, Acara internal)
      VenueClosure(
        id: 'closure_lusa_venue',
        venueId: MockData.sportivaCenter.id,
        courtId: null,
        date: dayAfterTomorrow,
        startHour: AppConstants.operationalStartHour,
        endHour: AppConstants.operationalEndHour,
        reason: 'Acara internal',
      ),
    ];
  }

  @override
  Future<List<Court>> getAllCourts() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return _adminCourts.where((c) => c.isActive).toList();
  }

  @override
  Future<List<Court>> getPopularCourts() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return _adminCourts.where((c) => c.isActive).toList();
  }

  @override
  Future<List<Court>> getCourtsByCategory(String category) async {
    await Future.delayed(const Duration(milliseconds: 50));
    return _adminCourts
        .where((c) => c.isActive && c.category.toLowerCase() == category.toLowerCase())
        .toList();
  }
  @override
  Future<void> saveCourtPhoto({
    required String courtId,
    required Uint8List croppedBytes,
    required PhotoCrop crop,
    Uint8List? newOriginalBytes,
    String? newOriginalExtension,
    String? existingOriginalPath,
  }) async {
    throw const CourtServerException(
      'Upload foto tidak tersedia pada FakeCourtRepository',
    );
  }

  @override
  Future<Uint8List> downloadCourtPhoto(String path) async {
    throw const CourtServerException(
      'Unduh foto tidak tersedia pada FakeCourtRepository',
    );
  }

  @override
  Future<List<Court>> searchCourts(String query) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final activeCourts = _adminCourts.where((c) => c.isActive).toList();
    if (query.isEmpty) return activeCourts;
    return activeCourts.where((c) {
      final q = query.toLowerCase();
      return c.name.toLowerCase().contains(q) ||
          c.venue.name.toLowerCase().contains(q) ||
          c.venue.location.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Future<List<Court>> getAdminCourts() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return List.from(_adminCourts);
  }

  @override
  Future<String> addCourt(Court court) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _adminCourts.add(court);
    return court.id;
  }


  @override
  Future<void> updateCourt(Court court) async {
    await Future.delayed(const Duration(milliseconds: 50));
    // TODO: Di server ini disimpan di database dan foto di storage.
    final index = _adminCourts.indexWhere((c) => c.id == court.id);
    if (index != -1) {
      _adminCourts[index] = court;
    }
  }

  @override
  Future<void> deleteCourt(String courtId) async {
    await Future.delayed(const Duration(milliseconds: 50));
    // TODO: Di server hapus = soft delete dan booking tetap valid.
    _adminCourts.removeWhere((c) => c.id == courtId);
  }

  @override
  Future<String> getUserName() async {
    final active = AppConfig.authRepository.currentUser;
    return active?.name ?? 'Pengguna';
  }

  @override
  Future<String> getGreeting() async {
    return MockData.welcomeGreeting;
  }

  // --- VENUE & COURT CLOSURES IMPLEMENTATION ---

  @override
  Future<List<VenueClosure>> getVenueClosures({
    required String venueId,
    required DateTime date,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    // TODO: Di server ini mengambil data dari tabel venue_closures dengan filter venue_id, date, dan court_id IS NULL.
    return _venueClosures
        .where((vc) =>
            vc.venueId == venueId &&
            vc.isWholeVenue &&
            _isSameDate(vc.date, date))
        .toList();
  }

  @override
  Future<List<UnavailableTimeSlot>> getMergedUnavailableSlots({
    required String courtId,
    required DateTime date,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    // TODO: Di server ini fungsi/RPC database yang menggabungkan:
    // (1) active bookings dari tabel bookings,
    // (2) penutupan lapangan dari court_closures,
    // (3) penutupan venue dari venue_closures.
    // Layar pengguna (Detail Lapangan, Jadwal Lapangan) akan disambungkan ke fungsi ini di sesi terpisah.

    final Court? targetCourt = _findCourtByIdOrName(courtId);
    if (targetCourt == null) {
      return [];
    }

    final List<UnavailableTimeSlot> slots = [];

    // 1. Booking dari MockData.mockAdminBookings
    final activeBookings = MockData.mockAdminBookings.where((b) {
      if (b.status == BookingStatus.dibatalkan) return false;
      if (b.courtName.toLowerCase() != targetCourt.name.toLowerCase()) return false;
      return _isSameDate(b.playDateTime, date);
    });

    for (final booking in activeBookings) {
      final startH = booking.playDateTime.hour;
      final endH = startH + booking.durationHours;

      if (booking.status == BookingStatus.sudahBayar ||
          booking.status == BookingStatus.selesai) {
        slots.add(UnavailableTimeSlot(
          startHour: startH,
          endHour: endH,
          statusLabel: 'Dipesan',
          note: 'Booking sudah dibayar',
          statusType: SlotStatusType.booked,
          sourceMark: SlotSourceMark.court,
        ));
      } else if (booking.status == BookingStatus.belumBayar) {
        slots.add(UnavailableTimeSlot(
          startHour: startH,
          endHour: endH,
          statusLabel: 'Ditahan sementara',
          note: 'Menunggu pembayaran',
          statusType: SlotStatusType.onHold,
          sourceMark: SlotSourceMark.court,
        ));
      }
    }

    // 2. Penutupan Lapangan
    final courtClosures = _venueClosures.where((vc) =>
        vc.courtId == courtId && _isSameDate(vc.date, date));
    for (final closure in courtClosures) {
      slots.add(UnavailableTimeSlot(
        startHour: closure.startHour,
        endHour: closure.endHour,
        statusLabel: 'Ditutup',
        note: closure.reason,
        statusType: SlotStatusType.closed,
        closureId: closure.id,
        sourceMark: SlotSourceMark.court,
      ));
    }

    // 3. Penutupan Venue (Seluruh Venue)
    final venueClosures = _venueClosures.where((vc) =>
        vc.isWholeVenue &&
        vc.venueId == targetCourt.venue.id &&
        _isSameDate(vc.date, date));
    for (final closure in venueClosures) {
      slots.add(UnavailableTimeSlot(
        startHour: closure.startHour,
        endHour: closure.endHour,
        statusLabel: 'Ditutup',
        note: '${closure.reason} • Seluruh ${MockData.sportivaCenter.name} ditutup',
        statusType: SlotStatusType.closed,
        closureId: closure.id,
        sourceMark: SlotSourceMark.venue,
      ));
    }

    // Urutkan berdasarkan jam mulai naik
    slots.sort((a, b) => a.startHour.compareTo(b.startHour));
    return slots;
  }

  @override
  Future<ClosureSaveResult> addVenueClosure(
    VenueClosure closure, {
    bool confirmed = false,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    // Check overlap
    for (final vc in _venueClosures) {
      if (!_isSameDate(vc.date, closure.date)) continue;
      final isSameScope = (closure.courtId == null || closure.courtId!.isEmpty)
          ? vc.isWholeVenue
          : vc.courtId == closure.courtId;
      if (!isSameScope) continue;
      if (vc.startHour < closure.endHour && vc.endHour > closure.startHour) {
        throw const ClosureOverlapException();
      }
    }

    // Check conflict
    int conflictCount = 0;
    for (final booking in MockData.mockAdminBookings) {
      if (booking.status == BookingStatus.dibatalkan) continue;
      if (!_isSameDate(booking.playDateTime, closure.date)) continue;
      if (closure.courtId != null && closure.courtId!.isNotEmpty) {
        final court = _findCourtByIdOrName(closure.courtId!);
        if (court == null || booking.courtName.toLowerCase() != court.name.toLowerCase()) continue;
      }
      final bStart = booking.playDateTime.hour;
      final bEnd = bStart + booking.durationHours;
      if (bStart < closure.endHour && bEnd > closure.startHour) {
        conflictCount++;
      }
    }

    if (conflictCount > 0 && !confirmed) {
      return ClosureSaveResult(saved: false, conflictCount: conflictCount);
    }

    _venueClosures.add(closure);
    return ClosureSaveResult(
      saved: true,
      conflictCount: conflictCount,
      closureId: closure.id,
    );
  }

  @override
  Future<void> deleteVenueClosure(String closureId) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _venueClosures.removeWhere((vc) => vc.id == closureId);
  }

  @override
  Future<bool> isFullDayVenueClosed({
    required String venueId,
    required DateTime date,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    // TODO: Di server periksa apakah ada SATU penutupan venue yang meliputi seluruh jam operasional.
    return _venueClosures.any((vc) =>
        vc.venueId == venueId &&
        vc.isWholeVenue &&
        _isSameDate(vc.date, date) &&
        vc.isFullDay);
  }

  @override
  Future<bool> isFullDayCourtClosed({
    required String courtId,
    required DateTime date,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    // TODO: Di server periksa apakah ada SATU penutupan lapangan yang meliputi seluruh jam operasional.
    return _venueClosures.any((vc) =>
        vc.courtId == courtId &&
        _isSameDate(vc.date, date) &&
        vc.isFullDay);
  }
}
