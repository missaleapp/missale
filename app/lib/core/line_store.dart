/// A data file as the importer writes it (`tools/lib/line_store.dart`): a
/// header line of JSON, then one JSON record per line. The file stays as
/// its UTF-8 bytes; a record is decoded only when asked for, so a language
/// costs about its file's size in memory, and opening it costs only its
/// header.
library;

import 'dart:convert';
import 'dart:typed_data';

/// The format the app reads; the importer writes it in each header.
const lineStoreFormat = 2;

final _utf8Json = utf8.decoder.fuse(json.decoder);

class LineStore {
  LineStore._(this._bytes, this._starts, this.header);

  /// Reads [bytes]; [header], if given, is the first line already decoded
  /// (see [decodeHeader]: off the UI thread for a large file).
  factory LineStore(Uint8List bytes, {Map<String, dynamic>? header}) {
    final starts = <int>[0];
    for (var i = 0; i < bytes.length; i++) {
      if (bytes[i] == 0x0A && i + 1 < bytes.length) starts.add(i + 1);
    }
    final h = header ?? decodeHeader(bytes);
    return LineStore._(bytes, Int32List.fromList(starts), h);
  }

  factory LineStore.fromString(String text) =>
      LineStore(Uint8List.fromList(utf8.encode(text)));

  /// The first line of [bytes], checked to be of the app's format.
  static Map<String, dynamic> decodeHeader(Uint8List bytes) {
    final end = bytes.indexOf(0x0A);
    final h = _utf8Json.convert(
      Uint8List.sublistView(bytes, 0, end < 0 ? bytes.length : end),
    ) as Map<String, dynamic>;
    if (h['format'] != lineStoreFormat) {
      throw FormatException(
        'data of format ${h['format']}; this app reads $lineStoreFormat '
        '(re-run the importers)',
      );
    }
    return h;
  }

  final Uint8List _bytes;

  /// Where each line starts (line 0 is the header).
  final Int32List _starts;

  final Map<String, dynamic> header;

  /// How many records follow the header.
  int get length => _starts.length - 1;

  /// Record [i] (from 0), decoded now.
  Object? record(int i) {
    final start = _starts[i + 1];
    final end = i + 2 < _starts.length ? _starts[i + 2] - 1 : _bytes.length;
    return _utf8Json.convert(Uint8List.sublistView(_bytes, start, end));
  }
}
