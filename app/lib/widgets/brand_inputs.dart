import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';
import 'brand_icon.dart';

InputDecoration _decoration({String? hint, Widget? prefix, Widget? suffix, String? error, double radius = BrandTokens.radiusField}) {
  final border = OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide.none);
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: BrandTokens.ink3,
    hintText: hint,
    hintStyle: BrandText.label(),
    errorText: error,
    errorStyle: BrandText.caption(BrandTokens.danger),
    prefixIcon: prefix,
    suffixIcon: suffix,
    prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 20),
    suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 20),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(borderSide: const BorderSide(color: BrandTokens.yellow, width: 1.5)),
    errorBorder: border.copyWith(borderSide: const BorderSide(color: BrandTokens.danger, width: 1.5)),
    focusedErrorBorder: border.copyWith(borderSide: const BorderSide(color: BrandTokens.danger, width: 1.5)),
  );
}

/// Figma "Input / Search": ink-3, radius 12, 44 high, search icon at the start.
class SearchInput extends StatefulWidget {
  const SearchInput({super.key, required this.hint, required this.onChanged, this.width, this.initial = ''});

  final String hint;
  final ValueChanged<String> onChanged;
  final double? width;
  final String initial;

  @override
  State<SearchInput> createState() => _SearchInputState();
}

class _SearchInputState extends State<SearchInput> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void didUpdateWidget(SearchInput old) {
    super.didUpdateWidget(old);
    if (widget.initial != old.initial && widget.initial != _c.text) _c.text = widget.initial;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: widget.width,
        height: BrandTokens.controlHeight,
        child: TextField(
          controller: _c,
          onChanged: widget.onChanged,
          style: BrandText.bodyStrong(),
          cursorColor: BrandTokens.yellow,
          decoration: _decoration(
            hint: widget.hint,
            radius: BrandTokens.radiusControl,
            prefix: const Padding(padding: EdgeInsetsDirectional.only(start: 16, end: 8), child: BrandIcon('search', size: 20)),
          ),
        ),
      );
}

/// Label above a field (Figma modal fields: SemiBold 12 mute label, 4 gap, 44-high ink-3 field, radius 10).
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: BrandText.cellStrong(BrandTokens.mute)),
          const SizedBox(height: BrandTokens.s4),
          child,
        ],
      );
}

class BrandTextField extends StatelessWidget {
  const BrandTextField({
    super.key,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.maxLines = 1,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.autofocus = false,
    this.onSubmitted,
    this.suffix,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final int maxLines;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final bool enabled;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        obscureText: obscure,
        maxLines: maxLines,
        minLines: maxLines > 1 ? maxLines : null,
        validator: validator,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        autofocus: autofocus,
        enabled: enabled,
        onFieldSubmitted: onSubmitted,
        style: BrandText.body(),
        cursorColor: BrandTokens.yellow,
        decoration: _decoration(hint: hint, suffix: suffix),
      );
}

/// Dropdown styled as a Figma field (44 high, ink-3, chevron at the end).
class BrandDropdown<T> extends StatelessWidget {
  const BrandDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.validator,
  });

  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
        initialValue: value,
        items: items,
        onChanged: onChanged,
        validator: validator,
        isExpanded: true,
        dropdownColor: BrandTokens.ink2,
        borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
        icon: const BrandIcon('chevron_down', size: 18),
        style: BrandText.body(),
        menuMaxHeight: 360,
        decoration: _decoration(hint: hint).copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11)),
      );
}

/// Tappable field that opens a date picker; shows the formatted value.
class DateField extends StatelessWidget {
  const DateField({super.key, required this.value, required this.onChanged, required this.format, this.hint, this.allowClear = true});

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String Function(DateTime) format;
  final String? hint;
  final bool allowClear;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(BrandTokens.radiusField),
        onTap: () async {
          final now = DateTime.now();
          final d = await showDatePicker(
            context: context,
            initialDate: value ?? now,
            firstDate: DateTime(now.year - 3),
            lastDate: DateTime(now.year + 3),
          );
          if (d != null) onChanged(d);
        },
        child: Container(
          height: BrandTokens.controlHeight,
          padding: const EdgeInsetsDirectional.only(start: 14, end: 12),
          decoration: BoxDecoration(color: BrandTokens.ink3, borderRadius: BorderRadius.circular(BrandTokens.radiusField)),
          child: Row(children: [
            Expanded(
              child: Text(value == null ? (hint ?? '') : format(value!),
                  style: value == null ? BrandText.label() : BrandText.cell()),
            ),
            if (value != null && allowClear)
              InkWell(onTap: () => onChanged(null), child: const Icon(Icons.close, size: 16, color: BrandTokens.mute))
            else
              const BrandIcon('calendar', size: 18),
          ]),
        ),
      );
}
