import 'package:flutter/material.dart';
import 'device_media.dart';

class SoundMode {
  final String name;
  final String desc;
  final IconData icon;
  final int strength; // 0..1000
  const SoundMode(this.name, this.desc, this.icon, this.strength);
}

/// Sound modes built on Android's 3D (virtualizer) effect. How strong it
/// sounds depends on the phone and the earphones.
class SoundService {
  static const modes = <SoundMode>[
    SoundMode('Normal (2D)', 'Plain stereo sound, no effect', Icons.speaker_rounded, 0),
    SoundMode('3D Surround', 'Wide, all-around sound', Icons.surround_sound_rounded, 850),
    SoundMode('Wide Stage', 'Opens up the sound a little', Icons.open_in_full_rounded, 500),
    SoundMode('Concert Hall', 'Big room feel', Icons.theater_comedy_rounded, 700),
    SoundMode('Nature', 'Soft and airy, light effect', Icons.park_rounded, 300),
  ];

  static String output = 'speaker';

  static Future<String> refreshOutput() async {
    output = await DeviceMedia.outputType();
    return output;
  }

  static String outputLabel(String o) => switch (o) {
        'bluetooth' => 'Bluetooth headphones / speaker',
        'wired' => 'Wired headphones',
        _ => 'Phone speaker',
      };

  static Future<void> apply(int mode, bool auto, int? session) async {
    final out = await refreshOutput();
    final m = modes[mode.clamp(0, modes.length - 1)];
    var strength = m.strength;
    if (auto && out == 'speaker') strength = (strength * 0.4).round();
    if (session == null || session == 0) return;
    await DeviceMedia.virtualizer(session, strength);
  }
}
