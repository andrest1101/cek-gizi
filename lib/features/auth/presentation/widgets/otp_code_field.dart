import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/theme/app_radius.dart';
import 'package:cekgizi/core/theme/app_text_styles.dart';
import 'package:cekgizi/core/theme/app_theme.dart';

/// Input kode OTP enam digit dengan enam kotak.
///
/// Mendukung ketik berurutan, backspace ke kotak sebelumnya, dan tempel
/// kode penuh dari clipboard. Nilai akhir dilaporkan lewat [onChanged].
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.onChanged,
    this.enabled = true,
    this.hasError = false,
    this.autofocus = true,
  });

  final ValueChanged<String> onChanged;
  final bool enabled;
  final bool hasError;
  final bool autofocus;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  static const _length = 6;

  final _controllers = List.generate(_length, (_) => TextEditingController());
  final _focusNodes = List.generate(_length, (_) => FocusNode());
  String _value = '';

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _handleChanged(int index, String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final chars = List<String>.filled(_length, '');
    for (var i = 0; i < _value.length && i < _length; i++) {
      chars[i] = _value[i];
    }

    if (digits.isEmpty) {
      if (index < _value.length) {
        chars[index] = '';
        _sync(chars.where((c) => c.isNotEmpty).join());
        _focus(index);
      } else if (index > 0) {
        _focus(index - 1);
      }
      return;
    }

    if (digits.length == 1) {
      chars[index] = digits;
      _sync(chars.where((c) => c.isNotEmpty).join());
      if (index < _length - 1) _focus(index + 1);
      return;
    }

    var target = index;
    for (final digit in digits.split('')) {
      if (target >= _length) break;
      chars[target] = digit;
      target++;
    }
    _sync(chars.where((c) => c.isNotEmpty).join());
    _focus(target.clamp(0, _length - 1));
  }

  void _sync(String value) {
    final compact = value.replaceAll(RegExp(r'\D'), '');
    _value = compact.length > _length ? compact.substring(0, _length) : compact;
    for (var i = 0; i < _length; i++) {
      final digit = i < _value.length ? _value[i] : '';
      if (_controllers[i].text != digit) {
        _controllers[i].value = TextEditingValue(
          text: digit,
          selection: TextSelection.collapsed(offset: digit.length),
        );
      }
    }
    widget.onChanged(_value);
  }

  void _focus(int index) {
    final clamped = index.clamp(0, _length - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNodes[clamped].requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(context);
    final borderColor = widget.hasError ? colors.statusAlert : colors.outline;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: borderColor),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(
        color: widget.hasError ? colors.statusAlert : colors.primary,
        width: 1.5,
      ),
    );

    return Semantics(
      label: AppStrings.authOtpLabel,
      child: Row(
        key: const Key('otp-code-field'),
        children: [
          for (var i = 0; i < _length; i++) ...[
            Expanded(
              child: SizedBox(
                height: 56,
                child: TextField(
                  key: Key('otp-digit-$i'),
                  controller: _controllers[i],
                  focusNode: _focusNodes[i],
                  enabled: widget.enabled,
                  autofocus: widget.autofocus && i == 0,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  textInputAction: i == _length - 1
                      ? TextInputAction.done
                      : TextInputAction.next,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppTextStyles.titleLarge.copyWith(fontSize: 22),
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                    filled: true,
                    fillColor: colors.surfaceVariant,
                    border: border,
                    enabledBorder: border,
                    focusedBorder: focusedBorder,
                  ),
                  onChanged: (value) => _handleChanged(i, value),
                ),
              ),
            ),
            if (i != _length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
