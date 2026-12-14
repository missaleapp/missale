import 'package:flutter/material.dart';

import '../../core/guide.dart';
import '../../core/knowledge.dart';
import '../../core/labels.dart';
import '../../data/missal_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/reader/paged_reader.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/reading_styles.dart';
import '../../ui/widgets/row_view.dart';
import '../ordinary/section_view.dart';
import '../settings/settings.dart';

/// The articles about the Mass, in the interface's language.
class KnowledgeScreen extends StatelessWidget {
  const KnowledgeScreen({
    super.key,
    required this.settings,
    required this.repository,
  });

  final Settings settings;
  final MissalRepository repository;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.knowledge)),
      body: SafeArea(
        top: false,
        child: FutureBuilder(
          future: repository.loadKnowledge(),
          builder: (context, snap) {
            final k = snap.data;
            if (k == null) return const SizedBox.shrink();
            return ListView(
              children: [
                for (final a in k.articles)
                  ListTile(
                    title: Text(a.title(lang)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ArticleScreen(
                          article: a,
                          settings: settings,
                          repository: repository,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One article, read like the Mass: by scrolling, or page by page.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({
    super.key,
    required this.article,
    required this.settings,
    required this.repository,
  });

  final KnowledgeArticle article;
  final Settings settings;
  final MissalRepository repository;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final styles = ReadingStyles(
      context,
      font: settings.font,
      scale: settings.textScale,
      justify: settings.justifyText,
    );
    return Scaffold(
      appBar: AppBar(title: Text(article.title(lang))),
      body: SafeArea(
        top: false,
        child: FutureBuilder(
          future: Future.wait([
            repository.loadKnowledge(),
            repository.loadGuide(),
          ]),
          builder: (context, snap) {
            final data = snap.data;
            if (data == null) return const SizedBox.shrink();
            final knowledge = data[0] as Knowledge, guide = data[1] as Guide;
            return PagedReader(
              pageMode: settings.pageMode,
              maxWidth: 680,
              builder: (unit) => [
                unit(SectionTitle(article.title(lang), null)),
                for (final b in article.blocks)
                  switch (b) {
                    KnowledgeHeading() => unit(
                      Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 6),
                        child: Text(
                          b.text(lang),
                          style: withWeight(
                            styles.body.copyWith(color: styles.palette.rubric),
                            FontWeight.w600,
                          ),
                        ),
                      ),
                      keepWithNext: true,
                    ),
                    KnowledgeParagraph() => unit(
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          b.text(lang),
                          style: styles.body,
                          textAlign: styles.align,
                        ),
                      ),
                    ),
                    PosturesTable() => unit(
                      _PosturesTable(
                        knowledge: knowledge,
                        guide: guide,
                        lang: lang,
                        styles: styles,
                      ),
                    ),
                  },
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The people's postures in each form of the Mass, as the guide's signs,
/// with their meaning below.
class _PosturesTable extends StatelessWidget {
  const _PosturesTable({
    required this.knowledge,
    required this.guide,
    required this.lang,
    required this.styles,
  });

  final Knowledge knowledge;
  final Guide guide;
  final String lang;
  final ReadingStyles styles;

  @override
  Widget build(BuildContext context) {
    final p = styles.palette;
    final small = styles.body.copyWith(fontSize: styles.body.fontSize! * 0.8);
    final head = withWeight(small.copyWith(color: p.rubric), FontWeight.w600);
    final sign = actionSignStyle(styles.body, p);
    final rule = BorderSide(color: p.ornament.withValues(alpha: 0.5));
    final actions = {
      for (final r in knowledge.postures) ...r.postures.nonNulls,
    };
    Widget cell(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
      child: child,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Table(
            columnWidths: const {0: FlexColumnWidth(2.4)},
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(horizontalInside: rule, bottom: rule),
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  for (final f in knowledge.postureForms)
                    cell(
                      Text(
                        // "Missa lecta" → "Lecta": the columns are narrow.
                        _short(formLabels[f]!),
                        textAlign: TextAlign.center,
                        style: head,
                      ),
                    ),
                ],
              ),
              for (final r in knowledge.postures)
                TableRow(
                  children: [
                    cell(Text(r.label(lang), style: small)),
                    for (final a in r.postures)
                      cell(
                        Text(
                          a == null ? '—' : guide.actionSymbol(a) ?? '',
                          textAlign: TextAlign.center,
                          style: a == null ? small : sign,
                          semanticsLabel: a == null
                              ? null
                              : guide.actionLabel(a, lang),
                        ),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final a in actions)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${guide.actionSymbol(a)} ', style: sign),
                      TextSpan(text: guide.actionLabel(a, lang), style: small),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _short(String form) {
  final s = form.replaceFirst('Missa ', '');
  return s[0].toUpperCase() + s.substring(1);
}
