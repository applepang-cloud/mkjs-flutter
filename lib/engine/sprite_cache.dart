import 'dart:ui' as ui;
import 'package:flutter/services.dart' show rootBundle;

import 'move_type.dart';

/// Preloads and stores every fighter sprite frame and arena background as a
/// decoded [ui.Image], keyed for fast lookup during rendering.
class SpriteCache {
  final Map<String, ui.Image> _frames = {};
  final Map<int, ui.Image> _arenas = {};

  ui.Image? frame(String name, String orientation, String type, int index) {
    return _frames['$name/$orientation/$type/$index'];
  }

  ui.Image? arena(int id) => _arenas[id];

  static Future<ui.Image> _load(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final fi = await codec.getNextFrame();
    return fi.image;
  }

  /// Loads all frames for the two given fighters plus both arenas.
  Future<void> loadAll(List<String> fighterNames) async {
    final futures = <Future<void>>[];

    for (final id in [0, 1]) {
      futures.add(
        _load('assets/images/arenas/$id/arena.png').then((img) {
          _arenas[id] = img;
        }),
      );
    }

    for (final name in fighterNames) {
      for (final orient in [Orientation.left, Orientation.right]) {
        MoveType.frameCount.forEach((type, count) {
          for (var i = 0; i < count; i++) {
            final key = '$name/$orient/$type/$i';
            final path = 'assets/images/fighters/$name/$orient/$type/$i.png';
            futures.add(_load(path).then((img) {
              _frames[key] = img;
            }));
          }
        });
      }
    }

    await Future.wait(futures);
  }

  int get frameCount => _frames.length;
}
