// Learn: lessons on engines and their protocols, grouped from first steps
// to building on them, with the guides for other apps and a way into the
// console to try things out.

import 'package:flutter/material.dart';

import '../prefs.dart';
import 'apps_guide.dart';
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
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageTitle(s.navLearn, subtitle: s.learnIntro),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _Hero(
                    lesson: next,
                    done: done,
                    total: lessons.length,
                    onOpen: () => _open(context, next),
                  ),
                ),
                for (final level in const [1, 2, 3]) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SectionTitle(s.learnLevel(level)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth >= 620 ? 2 : 1;
                        final items = [
                          for (final l in lessons)
                            if (l.level == level) l,
                        ];
                        return Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final l in items)
                              SizedBox(
                                width: cols == 2
                                    ? (c.maxWidth - 10) / 2
                                    : c.maxWidth,
                                child: _LessonCard(
                                  lesson: l,
                                  read: read.contains(l.id),
                                  onOpen: () => _open(context, l),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SectionTitle(s.learnPractice),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _LinkCard(
                        icon: Icons.apps_rounded,
                        colour: p.accent,
                        title: s.otherApps,
                        sub: s.learnAppsSub,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AppsGuidePage(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _LinkCard(
                        icon: Icons.terminal_rounded,
                        colour: p.good,
                        title: s.navConsole,
                        sub: s.learnConsoleSub,
                        onTap: () => model.openTab(1),
                      ),
                    ],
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
    final s = S.instance;
    final c = lesson.colour;
    return Material(
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(c, const Color(0xFF000000), 0.15)!,
                Color.lerp(c, const Color(0xFF000000), 0.55)!,
              ],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      done == 0 ? s.startHere : s.continueLearning,
                      style: const TextStyle(
                        color: Color(0xDDFFFFFF),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lesson.title(s.tr),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lesson.sub(s.tr),
                      style: const TextStyle(color: Color(0xCCFFFFFF)),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : done / total,
                        minHeight: 6,
                        color: Colors.white,
                        backgroundColor: const Color(0x33FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.lessonsDone(done, total),
                      style: const TextStyle(
                        color: Color(0xCCFFFFFF),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0x26FFFFFF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(lesson.icon, color: Colors.white, size: 34),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.read,
    required this.onOpen,
  });

  final Lesson lesson;
  final bool read;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Panel(
      onTap: onOpen,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  lesson.colour,
                  Color.lerp(lesson.colour, const Color(0xFF000000), 0.35)!,
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(lesson.icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title(s.tr),
                  style: TextStyle(fontWeight: FontWeight.w800, color: p.text),
                ),
                const SizedBox(height: 2),
                Text(
                  lesson.sub(s.tr),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
                const SizedBox(height: 4),
                Text(
                  s.minutes(lesson.minutes),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: p.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            read ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
            color: read ? p.good : p.muted,
          ),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.colour,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final IconData icon;
  final Color colour;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colour.withAlpha(36),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colour),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.w800, color: p.text),
                ),
                Text(sub, style: TextStyle(fontSize: 12.5, color: p.muted)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: p.muted),
        ],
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
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 180,
            backgroundColor: Color.lerp(l.colour, const Color(0xFF000000), 0.5),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 56,
                bottom: 14,
                end: 16,
              ),
              title: Text(
                l.title(tr),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              background: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      l.colour,
                      Color.lerp(l.colour, const Color(0xFF000000), 0.6)!,
                    ],
                  ),
                ),
                child: Align(
                  alignment: const Alignment(0.85, -0.1),
                  child: Icon(l.icon, size: 96, color: const Color(0x33FFFFFF)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: PageWidth(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  28 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${l.sub(tr)} · ${s.minutes(l.minutes)}',
                      style: TextStyle(color: p.muted),
                    ),
                    const SizedBox(height: 8),
                    for (final b in l.blocks) _block(context, b, tr),
                    const SizedBox(height: 24),
                    if (next != null)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LessonPage(lesson: next, model: widget.model),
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
          child: Text(
            tr ? t : en,
            style: TextStyle(
              color: p.text,
              fontWeight: FontWeight.w800,
              fontSize: 19,
              letterSpacing: -0.3,
            ),
          ),
        );
      case Tip(:final en, tr: final t):
        return Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.lesson.colour.withAlpha(30),
            borderRadius: BorderRadius.circular(14),
            border: Border(
              left: BorderSide(color: widget.lesson.colour, width: 4),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_rounded, color: widget.lesson.colour),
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
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: p.border),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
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
            color: const Color(0xFF0A0C0F),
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
                                    ? const Color(0xFFE0A84A)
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
                          padding: const EdgeInsets.only(left: 22),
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
