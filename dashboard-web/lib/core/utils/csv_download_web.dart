import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Descarga un archivo `.csv` real en navegadores web usando UTF-8 con BOM.
bool downloadCsvFile({required String filename, required String csvContent}) {
  final Uint8List bytes = Uint8List.fromList(<int>[
    0xEF,
    0xBB,
    0xBF,
    ...utf8.encode(csvContent),
  ]);
  final web.Blob blob = web.Blob(
    <JSAny>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8;'),
  );
  final String url = web.URL.createObjectURL(blob);
  final web.HTMLAnchorElement anchor =
      web.document.createElement('a') as web.HTMLAnchorElement
        ..href = url
        ..download = filename;
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return true;
}
