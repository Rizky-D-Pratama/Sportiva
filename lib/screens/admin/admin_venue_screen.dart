import 'package:flutter/material.dart';
import '../../config/app_config.dart';
import '../../constants/app_icons.dart';
import '../../data/repositories/auth_repository.dart';
import '../../models/user.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/account_edit_bottom_sheet.dart';
import '../../widgets/app_bottom_sheet.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_info_notice.dart';
import '../../widgets/app_menu_tile.dart';

/// Admin Screen for managing Venue info (Nama, Alamat, Nomor kontak)
class AdminVenueScreen extends StatefulWidget {
  final AuthRepository authRepository;

  AdminVenueScreen({
    super.key,
    AuthRepository? authRepository,
  }) : authRepository = authRepository ?? AppConfig.authRepository;

  @override
  State<AdminVenueScreen> createState() => _AdminVenueScreenState();
}

class _AdminVenueScreenState extends State<AdminVenueScreen> {
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.authRepository.currentUser;
  }

  Future<void> _showEditNameBottomSheet() async {
    final venue = _currentUser?.venue;
    if (venue == null) return;

    final newName = await showAppBottomSheet<String>(
      context: context,
      builder: (_) => AccountEditBottomSheet(
        title: 'Edit Nama Venue',
        initialValue: venue.name,
        hintText: 'Masukkan nama venue',
        validator: Validators.validateVenueName,
      ),
    );

    if (newName == null) return;

    await _updateVenue(name: newName);
  }

  Future<void> _showEditAddressBottomSheet() async {
    final venue = _currentUser?.venue;
    if (venue == null) return;

    final newAddress = await showAppBottomSheet<String>(
      context: context,
      builder: (_) => AccountEditBottomSheet(
        title: 'Edit Alamat Venue',
        initialValue: venue.location,
        hintText: 'Masukkan alamat venue',
        maxLines: 3,
        validator: Validators.validateVenueAddress,
      ),
    );

    if (newAddress == null) return;

    await _updateVenue(address: newAddress);
  }

  Future<void> _showEditContactBottomSheet() async {
    final venue = _currentUser?.venue;
    if (venue == null) return;

    final newContact = await showAppBottomSheet<String>(
      context: context,
      builder: (_) => AccountEditBottomSheet(
        title: 'Edit Nomor Kontak Venue',
        initialValue: venue.contactNumber ?? '',
        hintText: 'Masukkan nomor kontak venue',
        keyboardType: TextInputType.phone,
        validator: Validators.validateVenueContactNumber,
      ),
    );

    if (newContact == null) return;

    final cleanPhone = Validators.cleanVenuePhone(newContact);
    await _updateVenue(contactNumber: cleanPhone);
  }

  Future<void> _updateVenue({
    String? name,
    String? address,
    String? contactNumber,
  }) async {
    final result = await widget.authRepository.updateVenue(
      name: name,
      address: address,
      contactNumber: contactNumber,
    );

    if (!mounted) return;

    if (result.isSuccess && result.data != null) {
      setState(() {
        _currentUser = result.data!;
      });
      return;
    }

    final message = result.failureType == AuthFailureType.networkError
        ? 'Koneksi terputus. Periksa jaringan internet Anda.'
        : 'Terjadi kesalahan pada server. Silakan coba beberapa saat lagi.';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.all(AppTheme.paddingLarge),
        content: AppInfoNotice(
          message: message,
          variant: AppInfoNoticeVariant.danger,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final venue = _currentUser?.venue;

    final contactText = (venue?.contactNumber != null && venue!.contactNumber!.isNotEmpty)
        ? venue.contactNumber!
        : 'Belum ditambahkan';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppTheme.paddingXLarge,
            12.0,
            AppTheme.paddingXLarge,
            32.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. App Header
              const AppHeader(
                title: 'Kelola Venue',
                showBackButton: true,
              ),
              const SizedBox(height: 24.0),

              if (venue == null) ...[
                const AppInfoNotice(
                  message: 'Anda tidak memiliki venue yang dikelola.',
                  iconPath: AppIcons.info,
                  variant: AppInfoNoticeVariant.danger,
                ),
              ] else ...[
                // 2. Informasi venue Section
                Text(
                  'Informasi venue',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.textPrimary,
                    fontSize: 17.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12.0),
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceCard,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                    border: Border.all(color: colors.borderDefault, width: 1.0),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(32, 40, 32, 0.03),
                        blurRadius: 16.0,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      AppMenuTile(
                        iconPath: AppIcons.building,
                        caption: 'Nama',
                        label: venue.name,
                        valueFontWeight: FontWeight.w500,
                        showChevron: true,
                        onTap: _showEditNameBottomSheet,
                      ),
                      AppMenuTile(
                        iconPath: AppIcons.mapPin,
                        caption: 'Alamat',
                        label: venue.location,
                        valueFontWeight: FontWeight.w500,
                        maxLabelLines: 3,
                        showChevron: true,
                        onTap: _showEditAddressBottomSheet,
                      ),
                      AppMenuTile(
                        iconPath: AppIcons.phone,
                        caption: 'Nomor kontak',
                        label: contactText,
                        valueFontWeight: FontWeight.w500,
                        showChevron: true,
                        onTap: _showEditContactBottomSheet,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
