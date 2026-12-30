// Learn: lessons on engines and their protocols, from first steps to
// building on them. They are a track, as in an old race game: a man on
// every lesson read, the next one marked. The guides for other apps and
// the console stand at its end.

import 'package:flutter/material.dart';

import '../prefs.dart';
import 'apps_guide.dart';
import 'boards.dart';
import 'learn_content.dart';
import 'model.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class LearnPage extends StatelessWidget {
  const LearnPage({super.key, required this.model});

  final EnginesModel model;

  void _open(BuildContext context, Lesson l) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonPage(lesson: l, model: model),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final read = Prefs.instance.read;
    final done = lessons.where((l) => read.contains(l.id)).length;
    final next = lessons.firstWhere(
      (l) => !read.contains(l.id),
      orElse: () => lessons.first,
    );
    Widget level(int n) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(s.learnLevel(n)),
        for (final l in lessons)
          if (l.level == n)
            _Stop(
              lesson: l,
              number: lessons.indexOf(l) + 1,
              read: read.contains(l.id),
              next: l == next && done < lessons.length,
              first:
                  lessons.first == l ||
                  lessons[lessons.indexOf(l) - 1].level != n,
              last:
                  lessons.last == l ||
                  lessons[lessons.indexOf(l) + 1].level != n,
              onOpen: () => _open(context, l),
            ),
      ],
    );
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 1000;
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 28),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: wide ? 1160 : pageMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PageTitle(
                        s.navLearn,
                        subtitle: s.learnIntro,
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          0,
                          20,
                          0,
                          18,
                        ),
                      ),
                      _Hero(
                        lesson: next,
                        done: done,
                        total: lessons.length,
                        onOpen: () => _open(context, next),
                      ),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final n in const [1, 2, 3]) ...[
                              if (n > 1) const SizedBox(width: 28),
                              Expanded(child: level(n)),
                            ],
                          ],
                        )
                      else
                        for (final n in const [1, 2, 3]) level(n),
                      SectionTitle(s.learnPractice),
                      Panel(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            LinkRow(
                              icon: Icons.apps_rounded,
                              title: s.otherApps,
                              sub: s.learnAppsSub,
                              onTap: () => openPage(
                                context,
                                (_) => const AppsGuidePage(),
                              ),
                            ),
                            Divider(height: 1, indent: 54, color: p.border),
                            LinkRow(
                              icon: Icons.terminal_rounded,
                              title: s.navConsole,
                              sub: s.learnConsoleSub,
                              onTap: () => model.openTab(2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The lesson to read now, beside a board.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.lesson,
    required this.done,
    required this.total,
    required this.onOpen,
  });

  final Lesson lesson;
  final int done;
  final int total;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Panel(
      onTap: onOpen,
      padding: const EdgeInsets.all(18),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    done == 0 ? s.startHere : s.continueLearning,
                    style: TextStyle(
                      color: p.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  MixedText(lesson.title(s.tr), style: titleStyle(18, p.text)),
                  const SizedBox(height: 6),
                  MixedText(
                    lesson.sub(s.tr),
                    style: TextStyle(color: p.muted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.lessonsDone(done, total),
                    style: TextStyle(color: p.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            GameBoard(
              'chess',
              size: box.maxWidth > 560 ? 190 : 124,
              live: true,
              radius: 12,
            ),
          ],
        ),
      ),
    );
  }
}

/// One stop of the track.
class _Stop extends StatelessWidget {
  const _Stop({
    required this.lesson,
    required this.number,
    required this.read,
    required this.next,
    required this.first,
    required this.last,
    required this.onOpen,
  });

  final Lesson lesson;
  final int number;
  final bool read, next, first, last;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onOpen,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    children: [
                      for (final hide in [first, last])
                        Expanded(
                          child: Container(
                            width: 3,
                            color: hide ? Colors.transparent : p.border,
                          ),
                        ),
                    ],
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: read ? p.accent : p.raised,
                      border: Border.all(
                        color: next || read ? p.accent : p.border,
                        width: next ? 3 : 2,
                      ),
                    ),
                    child: read
                        ? Icon(Icons.check_rounded, size: 20, color: p.onAccent)
                        : Text(
                            '$number',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: next ? p.accent : p.muted,
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MixedText(
                      lesson.title(s.tr),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.5,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 1),
                    MixedText(
                      lesson.sub(s.tr),
                      style: TextStyle(
                        fontSize: 13.5,
                        color: p.muted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Center(
              child: Text(
                s.minutes(lesson.minutes),
                style: TextStyle(fontSize: 13, color: p.muted),
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

class LessonPage extends StatefulWidget {
  const LessonPage({super.key, required this.lesson, required this.model});

  final Lesson lesson;
  final EnginesModel model;

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  @override
  void initState() {
    super.initState();
    Prefs.instance.markRead(widget.lesson.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final l = widget.lesson;
    final i = lessons.indexOf(l);
    final next = i >= 0 && i + 1 < lessons.length ? lessons[i + 1] : null;
    final tr = s.tr;
    return Scaffold(
      appBar: AppBar(),
      // The lessons are in English and Turkish.
      body: Ltr(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: PageWidth(
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    20,
                    8,
                    20,
                    28 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.title(tr), style: titleStyle(24, p.text)),
                      const SizedBox(height: 8),
                      Text(
                        '${l.sub(tr)} (${s.minutes(l.minutes)})',
                        style: TextStyle(color: p.muted, height: 1.4),
                      ),
                      const SizedBox(height: 10),
                      for (final b in l.blocks) _block(context, b, tr),
                      const SizedBox(height: 24),
                      if (next != null)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          onPressed: () => Navigator.of(context)
                              .pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => LessonPage(
                                    lesson: next,
                                    model: widget.model,
                                  ),
                                ),
                              ),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(s.nextLesson(next.title(tr))),
                        )
                      else
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.check_rounded),
                          label: Text(s.allLessonsDone),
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

  Widget _block(BuildContext context, LessonBlock b, bool tr) {
    final p = Palette.of(context);
    switch (b) {
      case Para(:final en, tr: final t):
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            tr ? t : en,
            style: TextStyle(color: p.text, height: 1.6, fontSize: 15.5),
          ),
        );
      case Heading(:final en, tr: final t):
        return Padding(
          padding: const EdgeInsets.only(top: 26, bottom: 2),
          child: Text(tr ? t : en, style: titleStyle(16, p.text)),
        );
      case Tip(:final en, tr: final t):
        return Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.accent.withAlpha(30),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_rounded, color: p.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr ? t : en,
                  style: TextStyle(color: p.text, height: 1.5),
                ),
              ),
            ],
          ),
        );
      case Terms(:final items):
        return Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Panel(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: p.border),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      14,
                      11,
                      14,
                      11,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].$1,
                          style: monoStyle.copyWith(
                            color: p.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr ? items[i].$3 : items[i].$2,
                          style: TextStyle(color: p.text, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      case Code(:final text):
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CodeBlock(text),
        );
      case Talk(:final lines):
        return Container(
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Color.lerp(p.bg, const Color(0xFF000000), 0.5)
                : p.text,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (sent, line, en, t) in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: sent ? '›  ' : '‹  ',
                              style: monoStyle.copyWith(
                                color: sent
                                    ? const Color(0xFFF2B950)
                                    : const Color(0xFF5BC48D),
                              ),
                            ),
                            TextSpan(
                              text: line,
                              style: monoStyle.copyWith(
                                color: sent
                                    ? const Color(0xFFF2F2F2)
                                    : const Color(0xFFAEB6BF),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (en.isNotEmpty)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 22),
                          child: Text(
                            tr ? t : en,
                            style: const TextStyle(
                              color: Color(0xFF7D8793),
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
    }
  }
}
