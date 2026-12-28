// The engines' websites and source code, by game: opened from the
// settings; the same two links stand on every engine's own page.

import 'package:flutter/material.dart';

import '../catalog.dart';
import '../open_link.dart';
import 'boards.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

/// Opens [url] in the browser; without one it is copied.
Future<void> openOrCopy(BuildContext context, String url) async {
  if (await openLink(url) || !context.mounted) return;
  copyText(context, url);
}

/// The repository of an engine, without the tag its build was made from.
String repositoryOf(EngineEntry e) => e.source.split('/tree/').first;

/// The catalogue's engines, one entry for every repository: the three
/// Maias are one, and so are BoardCraft's own. Grouped by game; those that
/// play several stand under ''.
Map<String, List<EngineEntry>> engineSites(Catalog catalog) {
  final byRepo = <String, List<EngineEntry>>{};
  for (final e in catalog.engines) {
    if (e.homepage.isEmpty && e.source.isEmpty) continue;
    byRepo.putIfAbsent(repositoryOf(e), () => []).add(e);
  }
  final out = <String, List<EngineEntry>>{};
  for (final list in byRepo.values) {
    final games = {for (final e in list) ...e.games.keys};
    out
        .putIfAbsent(games.length == 1 ? games.first : '', () => [])
        .add(list.first);
  }
  // Several games: last.
  final many = out.remove('');
  if (many != null) out[''] = many;
  return out;
}

/// The name of an entry: no version, one name for a family.
String siteName(EngineEntry e) => e.id.startsWith('bc-')
    ? 'BoardCraft'
    : e.name.replaceFirst(RegExp(r'\s+[\d.]+$'), '');

class SitesPage extends StatelessWidget {
  const SitesPage({super.key, required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Scaffold(
      appBar: AppBar(title: Text(s.engineSites)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    s.engineSitesNote,
                    style: TextStyle(color: p.muted, height: 1.45),
                  ),
                  for (final MapEntry(key: game, value: engines) in engineSites(
                    catalog,
                  ).entries) ...[
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        if (game.isNotEmpty) ...[
                          GameBoard(game, size: 28, square: true, radius: 7),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Text(
                            game.isEmpty ? s.forManyGames : s.game(game),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: p.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, e) in engines.indexed) ...[
                            if (i > 0) Divider(height: 25, color: p.border),
                            _Site(e),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Site extends StatelessWidget {
  const _Site(this.entry);

  final EngineEntry entry;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final code = entry.id == 'gnugo'
        ? 'https://ftp.gnu.org/gnu/gnugo/'
        : repositoryOf(entry);
    final own = entry.id.startsWith('bc-');
    // Many engines have no other site than their repository.
    final site = own
        ? 'https://boardcraft.me'
        : entry.homepage == code
        ? ''
        : entry.homepage;
    Widget link(IconData icon, String label, String url) => ActionChip(
      avatar: Icon(icon, size: 17, color: p.accent),
      label: Text(label),
      onPressed: () => openOrCopy(context, url),
    );
    String host(String url) => Uri.parse(url).host.replaceFirst('www.', '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          siteName(entry),
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: p.text,
          ),
        ),
        Text(entry.author, style: TextStyle(fontSize: 13, color: p.muted)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (site.isNotEmpty) link(Icons.public_rounded, host(site), site),
            if (code.isNotEmpty)
              link(
                Icons.code_rounded,
                host(code) == 'github.com' ? 'GitHub' : host(code),
                code,
              ),
          ],
        ),
      ],
    );
  }
}
