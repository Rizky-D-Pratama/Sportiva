import 'package:flutter/material.dart';
import '../constants/app_icons.dart';
import '../theme/app_theme.dart';
import 'app_bottom_sheet.dart';
import 'app_button.dart';
import 'app_field.dart';

class AccountEditBottomSheet extends StatefulWidget {
  final String title;
  final String initialValue;
  final String hintText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int? maxLines;

  const AccountEditBottomSheet({
    super.key,
    required this.title,
    required this.initialValue,
    required this.hintText,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
  });

  @override
  State<AccountEditBottomSheet> createState() =>
      _AccountEditBottomSheetState();
}

class _AccountEditBottomSheetState
    extends State<AccountEditBottomSheet> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = _controller.text;
    if (widget.validator != null) {
      final err = widget.validator!(value);
      if (err != null) {
        setState(() {
          _errorText = err;
        });
        return;
      }
    }
    Navigator.of(context).pop(value.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      title: widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppField(
            label: '',
            controller: _controller,
            hintText: widget.hintText,
            keyboardType: widget.keyboardType,
            maxLines: widget.maxLines,
            errorText: _errorText,
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            textInputAction: widget.maxLines == 1 ? TextInputAction.done : TextInputAction.newline,
            textCapitalization: TextCapitalization.none,
          ),
          const SizedBox(height: AppTheme.paddingXLarge),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: AppButton(
                  label: 'Batal',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                flex: 9,
                child: AppButton(
                  label: 'Simpan',
                  leadingIconPath: AppIcons.check,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
