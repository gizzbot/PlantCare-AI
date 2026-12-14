import 'dart:collection';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:flutter/foundation.dart';

class SeverityResult {
  final double affectedPercentage;
  final String severity;
  final int candidateRegions;
  final String note;

  const SeverityResult({
    required this.affectedPercentage,
    required this.severity,
    required this.candidateRegions,
    required this.note,
  });
}

class SeverityService {
  Future<SeverityResult> estimate(Uint8List imageBytes) async {
    final source = cv.imdecode(imageBytes, cv.IMREAD_COLOR);

    if (source.isEmpty) {
      source.dispose();
      throw Exception('Could not decode image for severity estimation.');
    }

    cv.Mat? hsv;
    cv.Mat? lab;
    cv.Mat? lightness;
    cv.Mat? blurred;

    try {
      hsv = cv.cvtColor(source, cv.COLOR_BGR2HSV);
      lab = cv.cvtColor(source, cv.COLOR_BGR2Lab);
      lightness = cv.extractChannel(lab, 0);
      blurred = cv.gaussianBlur(lightness, (21, 21), 0);

      final width = source.cols;
      final height = source.rows;
      final total = width * height;

      final hsvData = hsv.data;
      final labData = lightness.data;
      final blurData = blurred.data;

      final leaf = List<bool>.filled(total, false);

      for (int i = 0; i < total; i++) {
        final p = i * 3;
        final h = hsvData[p];
        final s = hsvData[p + 1];
        final v = hsvData[p + 2];

        leaf[i] = h >= 5 && h <= 100 &&
            s >= 35 && v >= 25;
      }

      var cleanLeaf = _morph(
        _morph(leaf, width, height, 5, true),
        width, height, 5, false,
      );

      cleanLeaf = _morph(
        _morph(cleanLeaf, width, height, 5, false),
        width, height, 5, true,
      );

      final components = _components(cleanLeaf, width, height);

      if (components.isEmpty) {
        throw Exception('No suitable leaf region was detected.');
      }

      components.sort((a, b) => b.length.compareTo(a.length));

      final largestLeaf = List<bool>.filled(total, false);
      for (final index in components.first) {
        largestLeaf[index] = true;
      }

      final innerLeaf = _morph(
        largestLeaf, width, height, 11, false,
      );

      final darkCore = List<bool>.filled(total, false);
      final yellow = List<bool>.filled(total, false);

      int innerLeafPixels = 0;
      int darkColourPixels = 0;
      int contrastPixels = 0;
      int darkCorePixels = 0;
      int yellowPixels = 0;
  

      for (int i = 0; i < total; i++) {
        if (!innerLeaf[i]) continue;
        innerLeafPixels++;

        final p = i * 3;
        final h = hsvData[p];
        final s = hsvData[p + 1];
        final v = hsvData[p + 2];

        final brown = h >= 5 && h <= 25 &&
        s >= 40 && v >= 25 && v <= 165;

    final dark = v <= 90 && s >= 25;

    final contrast = blurData[i] - labData[i] > 15;

    if (brown || dark) darkColourPixels++;
    if (contrast) contrastPixels++;

    darkCore[i] = (brown || dark) && contrast;

    if (darkCore[i]) darkCorePixels++;

    yellow[i] = h >= 15 && h <= 38 &&
        s >= 55 && v >= 80 && v <= 220;

    if (yellow[i]) yellowPixels++;
      }

      final nearby = _morph(
        darkCore, width, height, 11, true,
      );

      final candidates = List<bool>.generate(
        total,
        (i) => innerLeaf[i] &&
            (darkCore[i] || (yellow[i] && nearby[i])),
      );

      var cleaned = _morph(
        _morph(candidates, width, height, 3, false),
        width, height, 3, true,
      );

      cleaned = _morph(
        _morph(cleaned, width, height, 3, true),
        width, height, 3, false,
      );

      final leafPixels = largestLeaf.where((v) => v).length;

      if (leafPixels == 0) {
        throw Exception('Leaf mask is empty.');
      }

      final minArea = (leafPixels * 0.00003).toInt().clamp(10, total);
      final maxArea = (leafPixels * 0.10).toInt();

      final regions = _components(cleaned, width, height);
      var affectedPixels = 0;
      var regionCount = 0;

      for (final region in regions) {
        final area = region.length;

        if (area < minArea || area > maxArea) continue;

        int minX = width;
        int maxX = 0;
        int minY = height;
        int maxY = 0;

        for (final index in region) {
          final x = index % width;
          final y = index ~/ width;

          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }

        final boxWidth = maxX - minX + 1;
        final boxHeight = maxY - minY + 1;
        final ratio = boxWidth / boxHeight;

        if (ratio > 4 || ratio < 0.25) continue;

        affectedPixels += area;
        regionCount++;
      }

      final percentage = affectedPixels / leafPixels * 100;

      final category = percentage < 10
          ? 'Low'
          : percentage <= 30
              ? 'Moderate'
              : 'High';
if (kDebugMode) {
  debugPrint('--- SEVERITY DEBUG ---');
  debugPrint('Inner leaf pixels: $innerLeafPixels');
  debugPrint('Dark colour pixels: $darkColourPixels');
  debugPrint('Contrast pixels: $contrastPixels');
  debugPrint('Dark core pixels: $darkCorePixels');
  debugPrint('Yellow pixels: $yellowPixels');
  debugPrint('Affected pixels: $affectedPixels');
  debugPrint('Candidate regions: $regionCount');
}
      return SeverityResult(
        affectedPercentage: percentage,
        severity: category,
        candidateRegions: regionCount,
        note: 'Experimental estimate of visible discoloration. '
            'Candidate regions are not confirmed disease lesions.',
      );
    } finally {
      source.dispose();
      hsv?.dispose();
      lab?.dispose();
      lightness?.dispose();
      blurred?.dispose();
    }
  }

  List<bool> _morph(
    List<bool> input,
    int width,
    int height,
    int kernelSize,
    bool dilate,
  ) {
    final output = List<bool>.filled(input.length, false);
    final radius = kernelSize ~/ 2;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        bool value = !dilate;

        for (int ky = -radius; ky <= radius; ky++) {
          for (int kx = -radius; kx <= radius; kx++) {
            final nx = x + kx;
            final ny = y + ky;

            final inside = nx >= 0 && nx < width &&
                ny >= 0 && ny < height;

            final pixel = inside
                ? input[ny * width + nx]
                : false;

            if (dilate && pixel) value = true;
            if (!dilate && !pixel) value = false;
          }
        }

        output[y * width + x] = value;
      }
    }

    return output;
  }

  List<List<int>> _components(
    List<bool> mask,
    int width,
    int height,
  ) {
    final visited = List<bool>.filled(mask.length, false);
    final result = <List<int>>[];

    for (int start = 0; start < mask.length; start++) {
      if (!mask[start] || visited[start]) continue;

      final queue = Queue<int>()..add(start);
      final component = <int>[];
      visited[start] = true;

      while (queue.isNotEmpty) {
        final index = queue.removeFirst();
        component.add(index);

        final x = index % width;
        final y = index ~/ width;

        for (int dy = -1; dy <= 1; dy++) {
          for (int dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) continue;

            final nx = x + dx;
            final ny = y + dy;

            if (nx < 0 || nx >= width ||
                ny < 0 || ny >= height) {
              continue;
            }

            final next = ny * width + nx;

            if (mask[next] && !visited[next]) {
              visited[next] = true;
              queue.add(next);
            }
          }
        }
      }

      result.add(component);
    }

    return result;
  }
}
