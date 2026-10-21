import 'package:flutter/material.dart';
import '../tokens/hosil_colors.dart';
import '../tokens/hosil_spacing.dart';
import '../tokens/hosil_typography.dart';

/// Standard 48dp height search bar with clear button, submit action, and responsive styling.
class HosilSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final String initialValue;

  const HosilSearchBar({
    super.key,
    this.hintText = 'Qidiruv...',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.initialValue = '',
  });

  @override
  State<HosilSearchBar> createState() => _HosilSearchBarState();
}

class _HosilSearchBarState extends State<HosilSearchBar> {
  late final TextEditingController _controller;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _hasText = widget.initialValue.isNotEmpty;
    _controller.addListener(_updateClearVisibility);
  }

  void _updateClearVisibility() {
    final hasText = _controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_updateClearVisibility);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: HosilSpacing.s48,
      decoration: BoxDecoration(
        color: HosilColors.white,
        borderRadius: BorderRadius.circular(HosilSpacing.s8),
        border: Border.all(color: HosilColors.slate300, width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s12),
      child: Row(
        children: [
          const Icon(Icons.search, color: HosilColors.slate400, size: 20),
          const SizedBox(width: HosilSpacing.s8),
          Expanded(
            child: TextField(
              controller: _controller,
              style: HosilTypography.bodyLarge.copyWith(color: HosilColors.slate900),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: HosilTypography.bodyLarge.copyWith(color: HosilColors.slate400),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              textInputAction: TextInputAction.search,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
            ),
          ),
          if (_hasText)
            IconButton(
              icon: const Icon(Icons.clear, size: 18, color: HosilColors.slate400),
              splashRadius: 16,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
              onPressed: () {
                _controller.clear();
                widget.onChanged?.call('');
                widget.onClear?.call();
              },
            ),
        ],
      ),
    );
  }
}
