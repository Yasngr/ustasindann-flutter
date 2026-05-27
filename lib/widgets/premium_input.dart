import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Türkçe karakter desteği olan premium input widget'ı.
/// [keyboardType] ile giriş tipi, [showTurkishBar] ile klavye üstü
/// Türkçe karakter barı açılıp kapatılabilir.
class PremiumInput extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final bool showTurkishBar; // Türkçe karakter barını göster
  final int? maxLines;
  final void Function(String)? onChanged;
  final String? Function(String?)? validator;

  const PremiumInput({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.showTurkishBar = false,
    this.maxLines = 1,
    this.onChanged,
    this.validator,
  });

  @override
  State<PremiumInput> createState() => _PremiumInputState();
}

class _PremiumInputState extends State<PremiumInput> {
  bool _focused = false;
  final FocusNode _focus = FocusNode();

  // Türkçe özel karakterler
  static const _trChars = [
    'ş', 'Ş', 'ı', 'İ', 'ğ', 'Ğ', 'ü', 'Ü', 'ö', 'Ö', 'ç', 'Ç',
  ];

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _insertChar(String char) {
    final ctrl = widget.controller;
    if (ctrl == null) return;
    final sel = ctrl.selection;
    final text = ctrl.text;

    // İmlecin bulunduğu yere karakteri ekle
    final before = sel.isValid ? text.substring(0, sel.start < 0 ? 0 : sel.start) : text;
    final after  = sel.isValid ? text.substring(sel.end < 0 ? text.length : sel.end) : '';
    final newText = before + char + after;
    final newPos  = (before + char).length;

    ctrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newPos),
    );
    widget.onChanged?.call(newText);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final showBar = widget.showTurkishBar && _focused && !widget.obscureText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          focusNode: _focus,
          obscureText: widget.obscureText,
          keyboardType: widget.keyboardType,
          textCapitalization: widget.textCapitalization,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          onChanged: widget.onChanged,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6)),
            hintText: widget.hint,
            hintStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.4)),
            prefixIcon: Icon(widget.icon, color: colorScheme.primary),
            filled: true,
            fillColor: colorScheme.surfaceContainerHighest,
            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colorScheme.outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colorScheme.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
            ),
          ),
        ),

        // ── Türkçe karakter barı ─────────────────────────────────────────
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: showBar
              ? _TurkishCharBar(chars: _trChars, onTap: _insertChar)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Klavye üstünde gösterilen Türkçe karakter buton barı
class _TurkishCharBar extends StatelessWidget {
  final List<String> chars;
  final void Function(String) onTap;

  const _TurkishCharBar({required this.chars, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      height: 40,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.4)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        itemCount: chars.length,
        itemBuilder: (_, i) {
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap(chars[i]);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colorScheme.primary.withValues(alpha: 0.3)),
              ),
              alignment: Alignment.center,
              child: Text(
                chars[i],
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}