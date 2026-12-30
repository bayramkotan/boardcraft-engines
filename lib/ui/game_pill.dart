// The game a page shows, beside its title: a tap opens the list of all
// games with their boards.

import 'package:flutter/material.dart';

import 'boards.dart';
import 'palette.dart';
import 'strings.dart';

class GamePill extends StatelessWidget {
  const GamePill({
    super.key,
    required this.games,
    required this.value,
    required this.onChoose,
    this.label,
  });

  /// The ids to choose from; 'all' and 'ai' may be among them.
  final List<String> games;
  final String value;
  final ValueChanged<String> onChoose;

  /// How an id is written (the games' own names when not given).
  final String Function(String id)? label;

  String _name(String id) {
    final s = S.instance;
    return switch (id) {
      'all' => s.all,
      'ai' => s.ai,
      _ => label?.call(id) ?? s.game(id),
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return PopupMenuButton<String>(
      tooltip: S.instance.chooseGame,
      position: PopupMenuPosition.under,
      borderRadius: BorderRadius.circular(999),
      constraints: const BoxConstraints(minWidth: 220, maxHeight: 560),
      onSelected: onChoose,
      itemBuilder: (context) => [
        for (final g in games)
          PopupMenuItem(
            value: g,
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 32,
                  child: switch (g) {
                    'all' => Icon(Icons.apps_rounded, color: p.muted),
                    'ai' => Icon(Icons.hub_rounded, color: p.muted),
                    _ when label == null => GameBoard(
                      g,
                      size: 32,
                      square: true,
                      radius: 7,
                    ),
                    _ => Icon(
                      g == value
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      size: 20,
                      color: g == value ? p.accent : p.muted,
                    ),
                  },
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    _name(g),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: g == value ? p.accent : p.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(13, 7, 7, 7),
        decoration: BoxDecoration(
          color: p.accent.withAlpha(34),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _name(value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: p.accent,
                ),
              ),
            ),
            Icon(Icons.expand_more_rounded, size: 20, color: p.accent),
          ],
        ),
      ),
    );
  }
}
