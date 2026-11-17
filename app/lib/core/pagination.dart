/// Page breaks for page mode.
///
/// The text is laid out as one long column. Pages break, in order of
/// preference:
///  1. before each new section (a forced break);
///  2. between units (a Latin sentence with its translation, a cue box, a
///     heading...), so a sentence and its translation stay together; a
///     heading, rubric or explanation ([keepWithNext]) never ends a page;
///  3. for a unit taller than a page, between lines, at a point where no
///     line of either column (side by side) is cut;
///  4. only if nothing else is possible, at the page edge.
/// What lies outside [start, end) is masked, at both edges.
library;

import 'dart:math';

/// A vertical extent (top, bottom) in content coordinates.
typedef Span = (double, double);

/// A page: content from [start] up to [end]. The screen scrolls to
/// [offset] (at most the scroll limit, so it can be well above [start] on
/// the last pages); the band between [offset] and [start] is masked.
typedef ReaderPage = ({double start, double end, double offset});

List<ReaderPage> paginate({
  required List<Span> units,
  required List<Span> lines,
  List<Span> keepWithNext = const [],
  required List<double> sectionStarts,
  required double viewport,
  required double contentHeight,
  double? maxOffset,
  double margin = 12,
}) {
  // How far the screen can scroll; the reader adds blank space after the
  // text so that even the last page can start at the top.
  maxOffset ??= max(0.0, contentHeight - viewport);
  final sortedUnits = [...units]..sort((a, b) => a.$1.compareTo(b.$1));
  final sortedLines = [...lines]..sort((a, b) => a.$1.compareTo(b.$1));
  final breaks = [...sectionStarts]..sort();
  final glued = keepWithNext.toSet();
  final edges = [
    for (final (t, b) in sortedLines) ...[t, b],
  ]..sort();
  final tallest = sortedLines.fold(0.0, (m, l) => max(m, l.$2 - l.$1));

  /// A break at [y] cuts no line.
  bool clean(double y) {
    for (final (top, bottom) in sortedLines) {
      if (top >= y - 0.5) break;
      if (top < y - tallest - 1) continue;
      if (bottom > y + 0.5) return false;
    }
    return true;
  }

  final pages = <ReaderPage>[];
  var start = 0.0;
  for (var guard = 0; guard < 10000; guard++) {
    final offset = (start - margin).clamp(0.0, maxOffset);
    final limit = offset + viewport;

    double? next;
    // 1. A new section starts a new page.
    for (final f in breaks) {
      if (f > start + 1 && f <= limit + 0.5) {
        next = f;
        break;
      }
    }
    if (next == null && limit >= contentHeight - 0.5) {
      pages.add((start: start, end: contentHeight, offset: offset));
      return pages;
    }
    // 2. Before the first unit that does not fit entirely, together with
    //    the headings and rubrics that introduce it. If those already start
    //    the page, moving them would not help, and a unit taller than a
    //    page has to be split anyway: then fill the page by lines (3).
    if (next == null) {
      for (var i = 0; i < sortedUnits.length; i++) {
        if (sortedUnits[i].$2 <= limit + 0.5) continue;
        if (sortedUnits[i].$2 - sortedUnits[i].$1 > viewport) break;
        var j = i;
        while (j > 0 && glued.contains(sortedUnits[j - 1])) {
          j--;
        }
        final top = sortedUnits[j].$1;
        if (top > start + 1 && clean(top)) next = top;
        break;
      }
    }
    // 3. Inside a tall unit: the lowest clean line boundary on the page,
    //    just before or just after a line.
    if (next == null) {
      for (final y in edges.reversed) {
        if (y > limit) continue;
        if (y <= start + 1) break;
        if (clean(y)) {
          next = y;
          break;
        }
      }
    }
    // 4. Nothing clean: cut at the edge.
    next ??= limit;
    pages.add((start: start, end: next, offset: offset));
    start = next;
  }
  return pages;
}

/// The page showing content position [position].
int pageAt(List<ReaderPage> pages, double position) {
  var i = 0;
  while (i + 1 < pages.length && pages[i + 1].start <= position + 0.5) {
    i++;
  }
  return i;
}
