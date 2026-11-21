import 'dart:async';

import 'package:flutter/material.dart';
import 'package:clubcommon/clubcommon.dart';

class PlayerUiSearchBar extends StatefulWidget {
  const PlayerUiSearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.title = 'Users and Chats',
    this.accentColor,
    this.debounceDuration = const Duration(milliseconds: 220),
    this.trailing,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String title;
  /// The search icon's colour; the theme's accent by default. ([title] is always the map bar's
  /// blue - ClubOrbitSearchStyle.)
  final Color? accentColor;
  final Duration debounceDuration;

  /// Shown at the right of the field while it's empty (the clear button takes its place once
  /// something is typed) - e.g. the account avatar.
  final Widget? trailing;

  @override
  State<PlayerUiSearchBar> createState() => _PlayerUiSearchBarState();
}

class _PlayerUiSearchBarState extends State<PlayerUiSearchBar> {
  static final OutlineInputBorder _noOutline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide.none,
  );

  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  Timer? _debounceTimer;

  void _handleControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _emitChanged(String value) {
    _debounceTimer?.cancel();
    if (widget.debounceDuration <= Duration.zero) {
      widget.onChanged?.call(value);
      return;
    }
    _debounceTimer = Timer(widget.debounceDuration, () {
      widget.onChanged?.call(value);
    });
  }

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode = FocusNode();
    _controller.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.removeListener(_handleControllerChanged);
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ClubOrbitPalette.of(context);
    final accent = widget.accentColor ?? palette.accent;
    // A solid fill sets the field apart from the background: the theme's input colour on dark
    // themes, a light grey on white.
    final fill = palette.isDark ? palette.input : palette.surface;
    // Not stretched across an iPad: at most 600 wide, centred (as the app's search bars).
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Stack(
      alignment: Alignment.centerLeft,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          onChanged: _emitChanged,
          cursorColor: palette.text,
          selectionControls: MaterialTextSelectionControls(),
          style: ClubOrbitSearchStyle.inputStyle(context),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            prefixIcon: Icon(Icons.search, color: accent),
            suffixIcon: _controller.text.isEmpty
                ? widget.trailing
                : IconButton(
                    onPressed: () {
                      _debounceTimer?.cancel();
                      _controller.clear();
                      widget.onChanged?.call('');
                      setState(() {});
                    },
                    icon: Icon(Icons.clear, color: accent),
                  ),
            border: _noOutline,
            enabledBorder: _noOutline,
            focusedBorder: _noOutline,
            fillColor: fill,
            filled: true,
          ),
        ),
        if (_controller.text.isEmpty)
          IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.only(left: 56),
              // The map search bar's hint font and colours (ClubOrbitSearchStyle).
              // Text.rich, not RichText: it follows the device's text size like the other search
              // bars' hints (RichText ignores it, so this one looked smaller).
              child: Text.rich(
                TextSpan(
                  children: [
                    // Two lines, as the map's search bar: "Search" over what's searched for.
                    TextSpan(
                      text: 'Search\n',
                      style: ClubOrbitSearchStyle.hintStyle(context),
                    ),
                    TextSpan(
                      text: widget.title,
                      style: ClubOrbitSearchStyle.hintAccentStyle(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
      ),
    );
  }
}
