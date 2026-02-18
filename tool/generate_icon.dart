import 'dart:io';
import 'dart:math' as math;

void main() {
  const size = 1024;

  final pixels = List<int>.filled(size * size * 4, 0);

  void setPixel(int x, int y, int r, int g, int b, int a) {
    if (x < 0 || x >= size || y < 0 || y >= size) return;
    final idx = (y * size + x) * 4;
    pixels[idx] = r;
    pixels[idx + 1] = g;
    pixels[idx + 2] = b;
    pixels[idx + 3] = a;
  }

  // Orange background with rounded corners
  final radius = size * 0.22;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final dx = x < radius ? radius - x : x > size - radius ? x - (size - radius) : 0.0;
      final dy = y < radius ? radius - y : y > size - radius ? y - (size - radius) : 0.0;
      if (math.sqrt(dx * dx + dy * dy) <= radius) {
        setPixel(x, y, 0xEA, 0x58, 0x0C, 255);
      }
    }
  }

  // White document shape
  final docW = (size * 0.42).round();
  final docH = (size * 0.52).round();
  final docX = (size - docW) ~/ 2;
  final docY = (size - docH) ~/ 2 - (size * 0.02).round();
  final fold = (docW * 0.22).round();
  final cr = (docW * 0.10).round();

  for (var y = docY; y < docY + docH; y++) {
    for (var x = docX; x < docX + docW; x++) {
      if (x > docX + docW - fold && y < docY + fold) continue;
      final lx = x - docX;
      final ly = y - docY;
      final rx = docW - 1 - lx;
      final ry = docH - 1 - ly;
      bool ok = true;
      if (lx < cr && ly < cr) ok = math.sqrt(((cr - lx) * (cr - lx) + (cr - ly) * (cr - ly)).toDouble()) <= cr;
      if (rx < cr && ly < cr && ok) ok = math.sqrt(((cr - rx) * (cr - rx) + (cr - ly) * (cr - ly)).toDouble()) <= cr;
      if (lx < cr && ry < cr && ok) ok = math.sqrt(((cr - lx) * (cr - lx) + (cr - ry) * (cr - ry)).toDouble()) <= cr;
      if (rx < cr && ry < cr && ok) ok = math.sqrt(((cr - rx) * (cr - rx) + (cr - ry) * (cr - ry)).toDouble()) <= cr;
      if (ok) setPixel(x, y, 255, 255, 255, 255);
    }
  }

  // Fold crease (lighter triangle in top-right)
  for (var y = docY; y < docY + fold; y++) {
    for (var x = docX + docW - fold; x < docX + docW; x++) {
      final lx = x - (docX + docW - fold);
      final ly = y - docY;
      if (lx + ly < fold) setPixel(x, y, 0xFF, 0xED, 0xD5, 255);
    }
  }

  // Text lines on the document
  final lineStartX = docX + (docW * 0.14).round();
  final lineEndX = docX + (docW * 0.78).round();
  final lineEndXShort = docX + (docW * 0.55).round();
  final lineStartY = docY + (docH * 0.28).round();
  final lineH = (size * 0.018).round().clamp(8, 22);
  final lineGap = (size * 0.052).round();

  for (var row = 0; row < 4; row++) {
    final ly = lineStartY + row * lineGap;
    final endX = (row == 3) ? lineEndXShort : lineEndX;
    for (var py = ly; py < ly + lineH; py++) {
      for (var px = lineStartX; px < endX; px++) {
        setPixel(px, py, 0xEA, 0x58, 0x0C, 70);
      }
    }
  }

  // Save PNG
  final dir = Directory('assets/icon');
  if (!dir.existsSync()) dir.createSync(recursive: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(_writePng(pixels, size, size));
  print('Icon saved to assets/icon/app_icon.png (${size}x$size)');
}

// ── Minimal PNG writer ────────────────────────────────────────────────────────

List<int> _writePng(List<int> rgba, int w, int h) {
  final out = <int>[];
  out.addAll([137, 80, 78, 71, 13, 10, 26, 10]); // PNG sig

  void chunk(String type, List<int> data) {
    final n = data.length;
    out.addAll([(n >> 24) & 0xFF, (n >> 16) & 0xFF, (n >> 8) & 0xFF, n & 0xFF]);
    final tb = type.codeUnits;
    out.addAll(tb);
    out.addAll(data);
    final crc = _crc([...tb, ...data]);
    out.addAll([(crc >> 24) & 0xFF, (crc >> 16) & 0xFF, (crc >> 8) & 0xFF, crc & 0xFF]);
  }

  chunk('IHDR', [
    (w >> 24) & 0xFF, (w >> 16) & 0xFF, (w >> 8) & 0xFF, w & 0xFF,
    (h >> 24) & 0xFF, (h >> 16) & 0xFF, (h >> 8) & 0xFF, h & 0xFF,
    8, 6, 0, 0, 0,
  ]);

  final raw = <int>[];
  for (var y = 0; y < h; y++) {
    raw.add(0);
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      raw.addAll([rgba[i], rgba[i + 1], rgba[i + 2], rgba[i + 3]]);
    }
  }
  chunk('IDAT', ZLibEncoder().convert(raw));
  chunk('IEND', []);
  return out;
}

int _crc(List<int> data) {
  // Build CRC table on the fly
  final table = List<int>.filled(256, 0);
  for (var n = 0; n < 256; n++) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    table[n] = c;
  }
  var crc = 0xFFFFFFFF;
  for (final b in data) {
    crc = table[(crc ^ b) & 0xFF] ^ (crc >> 8);
  }
  return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}
