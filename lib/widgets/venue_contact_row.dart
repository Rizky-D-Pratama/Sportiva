import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_icons.dart';
import '../theme/app_theme.dart';

/// Reusable widget displaying venue contact phone number with a copy button
class VenueContactRow extends StatefulWidget {
  final String phoneNumber;

  const VenueContactRow({
    super.key,
    required this.phoneNumber,
  });

  @override
  State<VenueContactRow> createState() => _VenueContactRowState();
}

class _VenueContactRowState extends State<VenueContactRow> {
  bool _isCopied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copyPhoneNumber() async {
    await Clipboard.setData(ClipboardData(text: widget.phoneNumber));
    if (!mounted) return;

    _timer?.cancel();
    setState(() {
      _isCopied = true;
    });

    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isCopied = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    final iconPath = _isCopied ? AppIcons.check : AppIcons.copy;
    final iconColor = _isCopied ? colors.successForeground : colors.textPrimary;
    final tooltipMessage = _isCopied ? 'Nomor disalin' : 'Salin nomor';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          AppIcons.phone,
          width: AppTheme.iconSizeSmall + 2.0,
          height: AppTheme.iconSizeSmall + 2.0,
          colorFilter: ColorFilter.mode(
            colors.textSecondary,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 6.0),
        Text(
          widget.phoneNumber,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(width: 8.0),
        Tooltip(
          message: tooltipMessage,
          child: InkWell(
            onTap: _copyPhoneNumber,
            borderRadius: BorderRadius.circular(100.0),
            child: SizedBox(
              width: 20.0,
              height: 20.0,
              child: Center(
                child: SvgPicture.asset(
                  iconPath,
                  width: AppTheme.iconSizeSmall,
                  height: AppTheme.iconSizeSmall,
                  colorFilter: ColorFilter.mode(
                    iconColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
