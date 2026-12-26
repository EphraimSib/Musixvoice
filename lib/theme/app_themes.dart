import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MvTheme {
  final String id;
  final String name;
  final List<Color> background; // 3-stop gradient
  final Color accent;
  final Color accent2;
  final Color glass; // glass panel tint
  final Color glassBorder;
  final Color text;
  final Color subtext;
  final bool pro;

  const MvTheme({
    required this.id,
    required this.name,
    required this.background,
    required this.accent,
    required this.accent2,
    this.glass = const Color(0x2EFFFFFF),
    this.glassBorder = const Color(0x40FFFFFF),
    this.text = Colors.white,
    this.subtext = const Color(0xB3FFFFFF),
    this.pro = false,
  });
}

class MvThemes {
  static const aurora = MvTheme(
    id: 'aurora',
    name: 'Aurora',
    background: [Color(0xFFA9B4F7), Color(0xFF8C7BE8), Color(0xFF6A58D0)],
    accent: Color(0xFFD7C6FF),
    accent2: Color(0xFF8FD6FF),
  );
  static const neon = MvTheme(
    id: 'neon',
    name: 'Neon Grid',
    background: [Color(0xFF07020F), Color(0xFF1B0B3D), Color(0xFF08394D)],
    accent: Color(0xFF00F5D4),
    accent2: Color(0xFFFF2BD6),
    glass: Color(0x1FFFFFFF),
    glassBorder: Color(0x3300F5D4),
  );
  static const sunset = MvTheme(
    id: 'sunset',
    name: 'Sunset',
    background: [Color(0xFFFF9A8B), Color(0xFFD4509B), Color(0xFF5B2A86)],
    accent: Color(0xFFFFD27D),
    accent2: Color(0xFFFFFFFF),
  );
  static const emerald = MvTheme(
    id: 'emerald',
    name: 'Emerald',
    background: [Color(0xFF021B1A), Color(0xFF053B33), Color(0xFF0B6B55)],
    accent: Color(0xFF5CFFB1),
    accent2: Color(0xFFB8FFE3),
    glass: Color(0x1FFFFFFF),
  );
  static const midnight = MvTheme(
    id: 'midnight',
    name: 'Midnight',
    background: [Color(0xFF0B1020), Color(0xFF141B3A), Color(0xFF1F2A5C)],
    accent: Color(0xFF7AA2FF),
    accent2: Color(0xFFB9C8FF),
    glass: Color(0x1AFFFFFF),
  );
  static const rose = MvTheme(
    id: 'rose',
    name: 'Rose Quartz',
    background: [Color(0xFFF8B6D2), Color(0xFFC084FC), Color(0xFF7C5CFF)],
    accent: Color(0xFFFFE3F1),
    accent2: Color(0xFFFFFFFF),
  );
  static const solar = MvTheme(
    id: 'solar',
    name: 'Solar',
    background: [Color(0xFF140A00), Color(0xFF3A1D00), Color(0xFF7A4300)],
    accent: Color(0xFFFFB347),
    accent2: Color(0xFFFFE0A3),
    glass: Color(0x1AFFFFFF),
  );

  // ---- Pro themes ----
  static const carbonGold = MvTheme(
    id: 'carbon_gold', name: 'Carbon Gold', pro: true,
    background: [Color(0xFF0A0A0A), Color(0xFF1A1710), Color(0xFF3A2E0A)],
    accent: Color(0xFFFFD04D), accent2: Color(0xFFFFF1B8),
    glass: Color(0x1AFFFFFF),
  );
  static const oceanDeep = MvTheme(
    id: 'ocean_deep', name: 'Ocean Deep', pro: true,
    background: [Color(0xFF021B33), Color(0xFF05436B), Color(0xFF0B7A9E)],
    accent: Color(0xFF6CE0FF), accent2: Color(0xFFC4F3FF),
  );
  static const crimsonNight = MvTheme(
    id: 'crimson_night', name: 'Crimson Night', pro: true,
    background: [Color(0xFF12030A), Color(0xFF3A0A1C), Color(0xFF6E1030)],
    accent: Color(0xFFFF5C7A), accent2: Color(0xFFFFB3C2),
    glass: Color(0x1AFFFFFF),
  );
  static const forestMist = MvTheme(
    id: 'forest_mist', name: 'Forest Mist', pro: true,
    background: [Color(0xFF0B1F14), Color(0xFF1D4A2E), Color(0xFF3F7A4F)],
    accent: Color(0xFFB6F5A6), accent2: Color(0xFFE5FFD9),
  );
  static const iceViolet = MvTheme(
    id: 'ice_violet', name: 'Ice Violet', pro: true,
    background: [Color(0xFFCFE3FF), Color(0xFF9D8CFF), Color(0xFF5B3FD0)],
    accent: Color(0xFFFFFFFF), accent2: Color(0xFFE3D9FF),
  );

  // ---- 10 more Pro themes ----
  static const cyberPink = MvTheme(
    id: 'cyber_pink', name: 'Cyber Pink', pro: true,
    background: [Color(0xFF12001F), Color(0xFF3A0057), Color(0xFFB0206B)],
    accent: Color(0xFF00F0FF), accent2: Color(0xFFFF7EDB),
  );
  static const lavaFlow = MvTheme(
    id: 'lava_flow', name: 'Lava Flow', pro: true,
    background: [Color(0xFF1A0500), Color(0xFF5A1200), Color(0xFFD13B00)],
    accent: Color(0xFFFFA45C), accent2: Color(0xFFFFD9B0),
  );
  static const arctic = MvTheme(
    id: 'arctic', name: 'Arctic', pro: true,
    background: [Color(0xFF0A2A3F), Color(0xFF1F6A8A), Color(0xFF8FD3E8)],
    accent: Color(0xFFE6FBFF), accent2: Color(0xFFBFEFFF),
  );
  static const royalPurple = MvTheme(
    id: 'royal_purple', name: 'Royal Purple', pro: true,
    background: [Color(0xFF0E0524), Color(0xFF2A0F5E), Color(0xFF5A2BB8)],
    accent: Color(0xFFFFD166), accent2: Color(0xFFEBD9FF),
  );
  static const mintFresh = MvTheme(
    id: 'mint_fresh', name: 'Mint Fresh', pro: true,
    background: [Color(0xFF05201C), Color(0xFF0B5A4B), Color(0xFF21A58A)],
    accent: Color(0xFFB5FFE9), accent2: Color(0xFFE6FFF7),
  );
  static const desertDune = MvTheme(
    id: 'desert_dune', name: 'Desert Dune', pro: true,
    background: [Color(0xFF24140A), Color(0xFF6B3E1E), Color(0xFFC98B4A)],
    accent: Color(0xFFFFE2B8), accent2: Color(0xFFFFF2DE),
  );
  static const galaxy = MvTheme(
    id: 'galaxy', name: 'Galaxy', pro: true,
    background: [Color(0xFF02000F), Color(0xFF140A3D), Color(0xFF3B1E7A)],
    accent: Color(0xFF9AA8FF), accent2: Color(0xFFE0C8FF),
  );
  static const candyPop = MvTheme(
    id: 'candy_pop', name: 'Candy Pop', pro: true,
    background: [Color(0xFF2B0A3D), Color(0xFFB5179E), Color(0xFFFF7BAC)],
    accent: Color(0xFFFFF3A8), accent2: Color(0xFFFFE0F0),
  );
  static const steel = MvTheme(
    id: 'steel', name: 'Steel', pro: true,
    background: [Color(0xFF0D1117), Color(0xFF232B36), Color(0xFF45515F)],
    accent: Color(0xFF7AD7FF), accent2: Color(0xFFC9D6E2),
  );
  static const coralReef = MvTheme(
    id: 'coral_reef', name: 'Coral Reef', pro: true,
    background: [Color(0xFF021B26), Color(0xFF055E6E), Color(0xFFFF6F61)],
    accent: Color(0xFFFFD1C7), accent2: Color(0xFFFFEDE8),
  );

  static const all = [
    aurora, neon, sunset, emerald, midnight, rose, solar,
    carbonGold, oceanDeep, crimsonNight, forestMist, iceViolet,
    cyberPink, lavaFlow, arctic, royalPurple, mintFresh,
    desertDune, galaxy, candyPop, steel, coralReef,
  ];

  static MvTheme byId(String? id) =>
      all.firstWhere((t) => t.id == id, orElse: () => aurora);
}

class ThemeController extends ChangeNotifier {
  MvTheme theme = MvThemes.aurora;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    theme = MvThemes.byId(prefs.getString('theme'));
  }

  Future<void> set(MvTheme t) async {
    theme = t;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', t.id);
  }
}

/// Gives every widget below access to the current theme and rebuilds it
/// when the theme (or any setting passed as [extra]) changes.
class ThemeScope extends InheritedNotifier<Listenable> {
  final ThemeController controller;

  ThemeScope({
    super.key,
    required this.controller,
    required Listenable extra,
    required super.child,
  }) : super(notifier: Listenable.merge([controller, extra]));

  static MvTheme of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ThemeScope>()!
      .controller
      .theme;
}
