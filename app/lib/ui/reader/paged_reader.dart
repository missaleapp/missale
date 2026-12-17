import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../core/pagination.dart';
import '../../data/page_keys.dart';
import '../screen_metrics.dart';
import '../theme.dart';

/// Wraps one unit of text (a sentence with its translation, a heading...)
/// so page breaks fall around it. [keepWithNext] marks headings, rubrics
/// and explanations: a page never ends on one. [anchor] names the unit by
/// its text (a section and a Latin line), so that the reader comes back to
/// it when a setting changes what is shown around it.
typedef ReaderUnit = Widget Function(
  Widget child, {
  bool keepWithNext,
  String? anchor,
});

/// Keyboard keys that turn pages in page mode (hardware buttons on Android
/// arrive through [PageKeys] instead).
final _nextKeys = {
  LogicalKeyboardKey.audioVolumeDown,
  LogicalKeyboardKey.pageDown,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.space,
};
final _previousKeys = {
  LogicalKeyboardKey.audioVolumeUp,
  LogicalKeyboardKey.pageUp,
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowLeft,
};

/// A column of text read by scrolling or, in [pageMode], page by page:
/// tap the left third to go back and anywhere else to go forward, or use
/// the volume / page keys. Page breaks follow `core/pagination.dart`.
class PagedReader extends StatefulWidget {
  const PagedReader({
    super.key,
    required this.pageMode,
    required this.maxWidth,
    required this.builder,
    this.pageBreaks = const [],
  });

  final bool pageMode;

  /// Width of the text column on wide screens.
  final double maxWidth;

  /// Builds the content, wrapping each unit of text with the given
  /// [ReaderUnit].
  final List<Widget> Function(ReaderUnit unit) builder;

  /// Widgets that start a new page in page mode (e.g. section headings).
  final List<GlobalKey> pageBreaks;

  @override
  State<PagedReader> createState() => PagedReaderState();
}

class PagedReaderState extends State<PagedReader> {
  final _scroll = ScrollController();

  /// The content column, and one key per unit so pages can break between
  /// units.
  final _contentKey = GlobalKey();
  final _unitKeys = <GlobalKey>[];
  final _unitGlue = <bool>[];
  var _unitCount = 0;

  /// Each unit's name: its anchor (with "#2", "#3" for a repeat), or for a
  /// unit without one, the last anchor before it and how many units after.
  final _unitIds = <String>[];
  final _idCount = <String, int>{};
  final _unitById = <String, int>{};
  String _lastAnchor = '';
  var _sinceAnchor = 0;

  /// The reading position: the unit read at the top of the screen, then
  /// the units before it (taken when it is no longer shown), and where the
  /// screen starts: [_above] pixels above the unit's top (the first unit
  /// starting on the screen), else [_into] its height (a unit taller than
  /// the screen). Kept through every change of layout (text size, form,
  /// translation, page mode), and taken again when the reader scrolls or
  /// turns a page.
  List<String> _trail = const [];
  double _into = 0;
  double? _above;
  var _userScrolling = false;
  var _restoreScheduled = false;

  /// Blank space after the text: a full screen in page mode, so the last
  /// page can start at the top like the others.
  double _tailSpace = 48;

  List<ReaderPage> _pages = const [];
  var _page = 0;

  /// The hardware page buttons, while this reader is the latest open.
  late final PageKeyClaim _pageKeys;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _pageKeys = PageKeys.claim(_onHardwareButton, enabled: widget.pageMode);
  }

  @override
  void didUpdateWidget(PagedReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pageKeys.enabled = widget.pageMode;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _pageKeys.release();
    _scroll.dispose();
    super.dispose();
  }

  /// The unit read at the top of the screen (its anchor: a section and its
  /// first Latin line), for a problem report.
  String? get position => _trail.isEmpty ? null : _trail.first;

  /// The page shown (from 1), in page mode.
  int? get pageNumber => widget.pageMode ? _page + 1 : null;

  /// Runs [action] (e.g. opening another screen) with the hardware page
  /// keys released, so they work normally there. A reader opened meanwhile
  /// (a chant's score) claims them for itself, and gives them back when it
  /// closes.
  Future<T?> withoutPageKeys<T>(Future<T?> Function() action) async {
    _pageKeys.enabled = false;
    try {
      return await action();
    } finally {
      if (mounted) _pageKeys.enabled = widget.pageMode;
    }
  }

  /// Shows the widget with [key]: its page in page mode, otherwise scrolls
  /// to it.
  void showKey(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    // The place left is forgotten (scrolling there remembers the new one).
    _trail = const [];
    if (widget.pageMode) {
      final content = _contentBox;
      if (content == null || _pages.isEmpty) return;
      final top = box.localToGlobal(Offset.zero, ancestor: content).dy;
      setState(() => _page = pageAt(_pages, top));
      _scroll.jumpTo(_pages[_page].offset);
      _remember(_pages[_page].start);
      return;
    }
    final animate = MissalPalette.of(context).animations;
    Scrollable.ensureVisible(
      key.currentContext!,
      duration: animate ? const Duration(milliseconds: 300) : Duration.zero,
    );
  }

  void turnPage(int dir) {
    if (_pages.isEmpty || !_scroll.hasClients) return;
    final next = (_page + dir).clamp(0, _pages.length - 1);
    if (next == _page) return;
    setState(() => _page = next);
    _scroll.jumpTo(_pages[next].offset);
    _remember(_pages[next].start);
  }

  bool get _isCurrent => mounted && ModalRoute.of(context)?.isCurrent == true;

  void _onHardwareButton(int direction) {
    if (_isCurrent && widget.pageMode) turnPage(direction);
  }

  /// Handled keys are not passed on to the system.
  bool _onKey(KeyEvent event) {
    if (!widget.pageMode || !_isCurrent) return false;
    final key = event.logicalKey;
    final dir = _nextKeys.contains(key)
        ? 1
        : (_previousKeys.contains(key) ? -1 : 0);
    if (dir == 0) return false;
    if (event is! KeyUpEvent) turnPage(dir);
    return true;
  }

  Widget _unit(Widget child, {bool keepWithNext = false, String? anchor}) {
    if (_unitCount == _unitKeys.length) {
      _unitKeys.add(GlobalKey());
      _unitGlue.add(false);
      _unitIds.add('');
    }
    _unitGlue[_unitCount] = keepWithNext;
    final String id;
    if (anchor != null) {
      final n = _idCount[anchor] = (_idCount[anchor] ?? 0) + 1;
      id = _lastAnchor = n == 1 ? anchor : '$anchor#$n';
      _sinceAnchor = 0;
    } else {
      id = '$_lastAnchor+${_sinceAnchor++}';
    }
    _unitIds[_unitCount] = id;
    _unitById[id] = _unitCount;
    // Each unit painted once and kept as a layer: scrolling moves layers
    // instead of repainting the whole Mass every frame.
    return KeyedSubtree(
      key: _unitKeys[_unitCount++],
      child: RepaintBoundary(child: child),
    );
  }

  /// The unit [i]'s top and height in the content, if laid out and shown.
  (double, double)? _unitExtent(int i, RenderBox content) {
    final box = _unitKeys[i].currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.height == 0) return null;
    return (
      box.localToGlobal(Offset.zero, ancestor: content).dy,
      box.size.height,
    );
  }

  /// Remembers the unit at [top] (in the content) as the reading position:
  /// the first starting at or below it, if near, else the one it is in.
  void _remember(double top) {
    final content = _contentBox;
    if (content == null || !_scroll.hasClients) return;
    final near = top + _scroll.position.viewportDimension / 3;
    void into(int w) {
      final (wt, wh) = _unitExtent(w, content)!;
      _trail = [for (var j = w; j >= 0; j--) _unitIds[j]];
      _above = null;
      _into = (top - wt) / wh;
    }

    int? within, before;
    for (var i = 0; i < _unitCount; i++) {
      final extent = _unitExtent(i, content);
      if (extent == null) continue;
      final (t, h) = extent;
      if (t + h <= top) {
        before = i;
        continue;
      }
      if (t >= top - 0.5 && t < near) {
        _trail = [for (var j = i; j >= 0; j--) _unitIds[j]];
        _above = t - top;
        return;
      }
      if (within != null || t >= near) {
        into(within ?? i);
        return;
      }
      within = i;
    }
    // The last unit, or none past [top]: a position must still be taken,
    // else the old one would bring the reader back from the last page.
    if (within != null) {
      into(within);
    } else if (before != null) {
      final (t, _) = _unitExtent(before, content)!;
      _trail = [for (var j = before; j >= 0; j--) _unitIds[j]];
      _above = t - top;
    }
  }

  /// Where the reading position is now in the content: the remembered
  /// unit, else the end of the nearest unit before it still shown.
  double? _rememberedTop() {
    final content = _contentBox;
    if (content == null) return null;
    for (var k = 0; k < _trail.length; k++) {
      final i = _unitById[_trail[k]];
      if (i == null || i >= _unitCount) continue;
      final extent = _unitExtent(i, content);
      if (extent == null) continue;
      final (t, h) = extent;
      if (k > 0) return t + h;
      return _above != null ? t - _above! : t + _into * h;
    }
    return null;
  }

  /// After the content is laid out again (a setting changed, a score was
  /// loaded): back to the reading position.
  void _laidOut() {
    if (_restoreScheduled) return;
    _restoreScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restoreScheduled = false;
      if (!mounted) return;
      if (widget.pageMode) {
        _repaginate();
      } else {
        _restore();
      }
    });
  }

  void _restore() {
    if (widget.pageMode || _userScrolling || !_scroll.hasClients) return;
    final top = _rememberedTop();
    if (top == null) return;
    final to = top.clamp(0.0, _scroll.position.maxScrollExtent);
    if ((to - _scroll.offset).abs() > 0.5) _scroll.jumpTo(to);
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || widget.pageMode) return false;
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _userScrolling = true;
    } else if (n is ScrollEndNotification) {
      _userScrolling = false;
      _remember(n.metrics.pixels);
    }
    return false;
  }

  RenderBox? get _contentBox {
    final box = _contentKey.currentContext?.findRenderObject() as RenderBox?;
    return box != null && box.hasSize ? box : null;
  }

  /// Recomputes page breaks after layout; keeps the reader on the page
  /// showing the same text.
  void _repaginate() {
    final content = _contentBox;
    if (!mounted ||
        !widget.pageMode ||
        !_scroll.hasClients ||
        content == null) {
      return;
    }
    double topOf(RenderBox box) =>
        box.localToGlobal(Offset.zero, ancestor: content).dy;
    final units = <Span>[];
    final glued = <Span>[];
    final lines = <Span>[];
    for (var i = 0; i < _unitCount; i++) {
      final box = _unitKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize || box.size.height == 0) continue;
      final top = topOf(box);
      units.add((top, top + box.size.height));
      if (_unitGlue[i]) glued.add(units.last);
      _collectLines(box, content, lines);
    }
    final breaks = <double>[];
    for (final key in widget.pageBreaks) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize && box.size.height > 0) {
        breaks.add(topOf(box));
      }
    }
    final pages = paginate(
      units: units,
      lines: lines,
      keepWithNext: glued,
      sectionStarts: breaks,
      viewport: _scroll.position.viewportDimension,
      contentHeight: content.size.height - _tailSpace,
      maxOffset: _scroll.position.maxScrollExtent,
    );
    final position =
        _rememberedTop() ?? (_pages.isEmpty ? 0.0 : _pages[_page].start);
    final page = pageAt(pages, position);
    if (_samePages(pages, _pages) && page == _page) return;
    setState(() {
      _pages = pages;
      _page = page;
    });
    _scroll.jumpTo(pages[page].offset);
  }

  /// Adds the extent of every text line under [root] (both columns when
  /// side by side), so tall passages can be broken between lines.
  static void _collectLines(
    RenderObject root,
    RenderBox content,
    List<Span> out,
  ) {
    void visit(RenderObject o) {
      if (o is RenderParagraph && o.hasSize) {
        final length = o.text.toPlainText().length;
        final boxes = o.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: length),
        )..sort((a, b) => a.top.compareTo(b.top));
        // Runs of different sizes on one line overlap: merge them into one
        // extent per visual line.
        final merged = <(double, double)>[];
        for (final b in boxes) {
          if (merged.isNotEmpty && b.top < merged.last.$2 - 0.5) {
            merged.last = (merged.last.$1, max(merged.last.$2, b.bottom));
          } else {
            merged.add((b.top, b.bottom));
          }
        }
        final dy = o.localToGlobal(Offset.zero, ancestor: content).dy;
        for (final (top, bottom) in merged) {
          out.add((dy + top, dy + bottom));
        }
        return;
      }
      o.visitChildren(visit);
    }

    visit(root);
  }

  static bool _samePages(List<ReaderPage> a, List<ReaderPage> b) =>
      a.length == b.length &&
      Iterable.generate(a.length).every(
        (i) =>
            (a[i].start - b[i].start).abs() < 0.5 &&
            (a[i].end - b[i].end).abs() < 0.5,
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints box) {
    _unitCount = 0;
    _idCount.clear();
    _unitById.clear();
    _lastAnchor = '';
    _sinceAnchor = 0;
    final pageMode = widget.pageMode;
    // The reader's text keeps its own size (Settings › Text size), not the
    // interface's ([ScreenMetrics.uiScale]).
    final metrics = ScreenMetrics.maybeOf(context);
    final content = MediaQuery(
      data: metrics == null
          ? MediaQuery.of(context)
          : MediaQuery.of(context).copyWith(textScaler: metrics.readingScaler),
      child: _scrollView(pageMode, box),
    );
    if (!pageMode) return content;
    return _paged(context, box, content);
  }

  Widget _scrollView(bool pageMode, BoxConstraints box) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: SingleChildScrollView(
        controller: _scroll,
        physics: pageMode ? const NeverScrollableScrollPhysics() : null,
        child: _OnLayout(
          onLayout: _laidOut,
          child: Padding(
            key: _contentKey,
            padding: EdgeInsets.symmetric(
              horizontal: box.maxWidth < 500 ? 18 : 32,
              vertical: 16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: widget.maxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...widget.builder(_unit),
                    SizedBox(
                      height: _tailSpace = pageMode ? box.maxHeight : 48,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _paged(BuildContext context, BoxConstraints box, Widget content) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _repaginate());
    final page = _pages.isEmpty
        ? null
        : _pages[_page.clamp(0, _pages.length - 1)];
    final p = MissalPalette.of(context);
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) =>
                turnPage(d.localPosition.dx < box.maxWidth / 3 ? -1 : 1),
            child: Stack(
              children: [
                content,
                // Hide what belongs to the previous page (the top margin, or
                // more on the last pages) and what starts the next one.
                if (page != null) ...[
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: page.start - page.offset,
                    child: ColoredBox(
                      key: const Key('page-mask-top'),
                      color: p.page,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: page.end - page.offset,
                    bottom: 0,
                    child: ColoredBox(
                      key: const Key('page-mask'),
                      color: p.page,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        // Fixed height: the page size must not change between turns.
        SizedBox(
          height: 22,
          child: Center(
            child: Text(
              _pages.isEmpty ? '' : '${_page + 1} / ${_pages.length}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: p.muted),
            ),
          ),
        ),
      ],
    );
  }
}

/// Calls [onLayout] each time its child is laid out.
class _OnLayout extends SingleChildRenderObjectWidget {
  const _OnLayout({required this.onLayout, super.child});

  final VoidCallback onLayout;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOnLayout(onLayout);

  @override
  void updateRenderObject(BuildContext context, _RenderOnLayout renderObject) =>
      renderObject.onLayout = onLayout;
}

class _RenderOnLayout extends RenderProxyBox {
  _RenderOnLayout(this.onLayout);

  VoidCallback onLayout;

  @override
  void performLayout() {
    super.performLayout();
    onLayout();
  }
}
