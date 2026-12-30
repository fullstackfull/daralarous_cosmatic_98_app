import 'package:flutter/material.dart';
import 'package:syriapharmacy/theme/experience/experience.dart';
import 'package:syriapharmacy/theme/experience/experience_contract.dart';

/// What the fifteen colours of a theme look like in the garden at night.
///
/// The server writes the contract's own colour wherever a merchant chose none, so a colour that is
/// still the contract's is drawn as the garden has it, and a colour a merchant chose is drawn as
/// they chose it.
abstract final class GardenPalette {
  static const Map<String, String> _day = {
    'on_accent': '#490D2B',
    'background': '#F8E6F0',
    'surface': '#FFFBFD',
    'surface_alt': '#F7DAE9',
    'text': '#4A0D2B',
    'muted_text': '#79475B',
    'border': '#E9D3DF',
    'highlight': '#F0C061',
    'success': '#26623F',
    'warning': '#744608',
    'error': '#8B2D0E',
    'glass_tint': '#FEFDFE',
  };

  static const Map<String, String> _night = {
    'primary': '#F8CE7E',
    'on_primary': '#490D2B',
    'on_accent': '#490D2B',
    'background': '#1F0612',
    'surface': '#4A0E2B',
    'surface_alt': '#60213D',
    'muted_text': '#CBA3B7',
    'border': '#57283B',
    'highlight': '#F0C061',
    'success': '#6EDC9E',
    'warning': '#F2CF93',
    'error': '#F6B097',
    'glass_tint': '#511A32',
  };

  /// Whether the merchant left [role] as the contract has it.
  static bool isUsual(
      ExperiencePalette asked, Brightness brightness, String role) {
    final usual = ExperienceContract.groups[brightness.name]![role]!;
    return asked.word(role) == usual.fallback;
  }

  static ExperiencePalette of(Experience experience, Brightness brightness) {
    final asked = experience.palette(brightness);
    final garden = brightness == Brightness.dark ? _night : _day;
    return asked.replacing({
      for (final MapEntry(key: role, value: colour) in garden.entries)
        if (isUsual(asked, brightness, role)) role: colour,
    });
  }
}

/// The light of the garden at night: everything a surface, a lamp or a figure is painted with that
/// a theme has no name for. What a merchant chose of the theme's own colours is carried into it.
@immutable
class GardenColors {
  const GardenColors._({
    required this.ground,
    required this.lightAbove,
    required this.lightBelow,
    required this.pane,
    required this.paneOver,
    required this.edgeLit,
    required this.edge,
    required this.line,
    required this.strongLine,
    required this.fill,
    required this.strongFill,
    required this.shade,
    required this.secondInk,
    required this.sand,
    required this.sandBright,
    required this.sandText,
    required this.before,
    required this.rest,
    required this.good,
    required this.goodBright,
    required this.goodFill,
    required this.leaf,
    required this.leafBright,
    required this.back,
    required this.backFill,
    required this.warningFill,
    required this.lamp,
    required this.lampInk,
    required this.lampGlow,
    required this.lampCard,
    required this.lampCardInk,
    required this.heat,
    required this.chart,
  });

  factory GardenColors.of(Experience experience, Brightness brightness) {
    final asked = experience.palette(brightness);
    final palette = GardenPalette.of(experience, brightness);
    bool isUsual(String role) => GardenPalette.isUsual(asked, brightness, role);
    final garden = brightness == Brightness.dark ? _night : _day;
    final isDark = brightness == Brightness.dark;

    final sand = isUsual('accent')
        ? null
        : _Readable(palette.accent, on: palette.surface, ink: palette.text);
    final lampCard = isUsual('accent')
        ? garden.lampCard
        : _lampOf(palette.accent, share: .5);

    return garden._with(
      ground: isUsual('background') ? null : _groundOf(palette.background),
      lightAbove: isUsual('accent')
          ? null
          : isDark
              ? palette.accent.withValues(alpha: .14)
              : Color.lerp(palette.accent, Colors.white, .55)!
                  .withValues(alpha: .7),
      lightBelow: isUsual('primary')
          ? null
          : isDark
              ? Color.lerp(palette.primary, Colors.black, .45)!
                  .withValues(alpha: .24)
              : Color.lerp(palette.primary, Colors.white, .65)!
                  .withValues(alpha: .6),
      leaf: isUsual('primary')
          ? null
          : isDark
              ? palette.primary
              : Color.lerp(palette.primary, Colors.white, .3),
      leafBright: isUsual('primary') ? null : palette.primary,
      pane: isUsual('surface')
          ? null
          : [
              for (final share in isDark ? [.62, .72, .8] : [.96, .88, .84])
                palette.surface.withValues(alpha: share),
            ],
      paneOver: isUsual('surface') ? null : palette.surface,
      sand: sand?.asMark,
      sandText: sand?.asText,
      sandBright: sand?.asText,
      lamp: isUsual('primary')
          ? isDark
              ? lampCard
              : null
          : _lampOf(palette.primary, share: .18),
      lampInk: palette.onPrimary,
      lampGlow: isUsual('primary') && isUsual('accent')
          ? null
          : (isDark ? palette.accent : palette.primary).withValues(alpha: .34),
      lampCard: lampCard,
      lampCardInk: palette.onAccent,
    );
  }

  /// The gradient a page stands on, from its top to its foot.
  final List<Color> ground;

  /// The two fields of light on it: the lamp above, the leaves below.
  final Color lightAbove;
  final Color lightBelow;

  /// A pane of the garden, from its top to its foot; and one that lies over others.
  final List<Color> pane;
  final Color paneOver;

  /// The upper edge of a pane under the ceiling's lamp, and of one further down.
  final Color edgeLit;
  final Color edge;
  final Color line;
  final Color strongLine;
  final Color fill;
  final Color strongFill;

  /// The shade a pane throws.
  final Color shade;

  /// Words between the ink and the quiet ones.
  final Color secondInk;

  final Color sand;
  final Color sandBright;
  final Color sandText;

  /// The period before and everything else, beside the one that is chosen.
  final Color before;
  final Color rest;

  final Color good;
  final Color goodBright;
  final Color goodFill;

  /// The living colour of the shop, in which its stages are lit and what grows on them is drawn. It says nothing: what arrived or was
  /// saved is [good].
  final Color leaf;
  final Color leafBright;

  /// What went back, failed or was called off, and nothing else: a rose and never an alarm.
  final Color back;
  final Color backFill;
  final Color warningFill;

  /// What is lit: the button that leads, the chosen place of the bar.
  final LinearGradient lamp;
  final Color lampInk;
  final Color lampGlow;

  /// The one card of a screen that is a lamp itself, the same by day and by night.
  final LinearGradient lampCard;
  final Color lampCardInk;

  /// From nothing to the most, in six steps.
  final List<Color> heat;

  /// Kinds side by side in a chart, always in this order.
  final List<Color> chart;

  static const Alignment _lampFrom = Alignment(-.5, -.87);
  static const Alignment _lampTo = Alignment(.5, .87);

  static const LinearGradient _sandLamp = LinearGradient(
    begin: _lampFrom,
    end: _lampTo,
    colors: [Color(0xFFEFE9E5), Color(0xFFF0C061), Color(0xFFD5A547)],
    stops: [0, .46, 1],
  );

  static const GardenColors _day = GardenColors._(
    ground: [Color(0xFFFCF3F9), Color(0xFFF7E5EE), Color(0xFFF7D8E9)],
    lightAbove: Color(0xE6F9E3B0),
    lightBelow: Color(0xB8EDB7D3),
    pane: [Color(0xF0FFFFFF), Color(0xD1FEF2F7), Color(0xC7FCF4F8)],
    paneOver: Color(0xFFFEFDFE),
    edgeLit: Color(0xFFFFFFFF),
    edge: Color(0xE6FFFFFF),
    line: Color(0x1C571234),
    strongLine: Color(0x38571234),
    fill: Color(0x0E571234),
    strongFill: Color(0x1A571234),
    shade: Color(0x6B701C46),
    secondInk: Color(0xFF673348),
    sand: Color(0xFF9F751F),
    sandBright: Color(0xFF856219),
    sandText: Color(0xFF694B0C),
    before: Color(0xFFA38544),
    rest: Color(0xFFA7778C),
    good: Color(0xFF347850),
    goodBright: Color(0xFF245B3B),
    goodFill: Color(0xFFD1EFDB),
    leaf: Color(0xFFC32D77),
    leafBright: Color(0xFF95205A),
    back: Color(0xFFB3421D),
    backFill: Color(0xFFFCE5DC),
    warningFill: Color(0xFFFAEACB),
    lamp: LinearGradient(
      begin: _lampFrom,
      end: _lampTo,
      colors: [Color(0xFFB52570), Color(0xFF8F1D55), Color(0xFF571134)],
      stops: [0, .48, 1],
    ),
    lampInk: Color(0xFFFCF5FA),
    lampGlow: Color(0x579F1E62),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF490D2B),
    heat: [
      Color(0x0D571234), Color(0xFFF7D8E8), Color(0xFFECB4D0), //
      Color(0xFFE775A9), Color(0xFFC4347C), Color(0xFF7A1649),
    ],
    chart: [
      Color(0xFFD63384), Color(0xFFC28027), Color(0xFF457FB6), //
      Color(0xFFCD5130), Color(0xFF8C52AA), Color(0xFF408C5D),
    ],
  );

  static const GardenColors _night = GardenColors._(
    ground: [Color(0xFF2B081A), Color(0xFF1E0513), Color(0xFF2F0B1C)],
    lightAbove: Color(0x24D5A547),
    lightBelow: Color(0x38C12F7C),
    pane: [Color(0x5C901D57), Color(0x754D172E), Color(0x8F3A0F24)],
    paneOver: Color(0xFF4B0F2B),
    edgeLit: Color(0xB3FCE2B1),
    edge: Color(0x2BF9D9E8),
    line: Color(0x1FF0CFDF),
    strongLine: Color(0x3DF0CFDF),
    fill: Color(0x12F8D9E8),
    strongFill: Color(0x24F8D9E8),
    shade: Color(0xD9000000),
    secondInk: Color(0xFFE5CFDB),
    sand: Color(0xFFEBBB5D),
    sandBright: Color(0xFFF0E9E5),
    sandText: Color(0xFFF8CE7E),
    before: Color(0xFF99814F),
    rest: Color(0xFFAC6884),
    good: Color(0xFF42C882),
    goodBright: Color(0xFFAFECCA),
    goodFill: Color(0xFF1E412C),
    leaf: Color(0xFFFC8EC4),
    leafBright: Color(0xFFF8DAE8),
    back: Color(0xFFFC9874),
    backFill: Color(0xFF561B09),
    warningFill: Color(0xFF542B46),
    lamp: _sandLamp,
    lampInk: Color(0xFF490D2B),
    lampGlow: Color(0x57F0C061),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF490D2B),
    heat: [
      Color(0x0EF8D9E8), Color(0xFF6A1E42), Color(0xFF9A2861), //
      Color(0xFFDC4B8D), Color(0xFFFD9DCD), Color(0xFFFEE2EC),
    ],
    chart: [
      Color(0xFFD961A1), Color(0xFFD08C28), Color(0xFF599DD9), //
      Color(0xFFE75F42), Color(0xFF9A76D6), Color(0xFF48A37F),
    ],
  );

  /// A merchant's own page with the same fall of light the garden has.
  static List<Color> _groundOf(Color background) => [
        Color.lerp(
            background, Colors.white, isDarkColor(background) ? .03 : .3)!,
        background,
        Color.lerp(
            background, Colors.black, isDarkColor(background) ? .16 : .035)!,
      ];

  static LinearGradient _lampOf(Color colour, {required double share}) =>
      LinearGradient(
        begin: _lampFrom,
        end: _lampTo,
        colors: [
          Color.lerp(colour, Colors.white, share)!,
          Color.lerp(colour, Colors.white, share * .4)!,
          colour,
        ],
        stops: const [0, .48, 1],
      );

  GardenColors _with({
    List<Color>? ground,
    Color? lightAbove,
    Color? lightBelow,
    Color? leaf,
    Color? leafBright,
    List<Color>? pane,
    Color? paneOver,
    Color? sand,
    Color? sandBright,
    Color? sandText,
    LinearGradient? lamp,
    Color? lampInk,
    Color? lampGlow,
    LinearGradient? lampCard,
    Color? lampCardInk,
  }) =>
      GardenColors._(
        ground: ground ?? this.ground,
        lightAbove: lightAbove ?? this.lightAbove,
        lightBelow: lightBelow ?? this.lightBelow,
        pane: pane ?? this.pane,
        paneOver: paneOver ?? this.paneOver,
        edgeLit: edgeLit,
        edge: edge,
        line: line,
        strongLine: strongLine,
        fill: fill,
        strongFill: strongFill,
        shade: shade,
        secondInk: secondInk,
        sand: sand ?? this.sand,
        sandBright: sandBright ?? this.sandBright,
        sandText: sandText ?? this.sandText,
        before: before,
        rest: rest,
        good: good,
        goodBright: goodBright,
        goodFill: goodFill,
        leaf: leaf ?? this.leaf,
        leafBright: leafBright ?? this.leafBright,
        back: back,
        backFill: backFill,
        warningFill: warningFill,
        lamp: lamp ?? this.lamp,
        lampInk: lampInk ?? this.lampInk,
        lampGlow: lampGlow ?? this.lampGlow,
        lampCard: lampCard ?? this.lampCard,
        lampCardInk: lampCardInk ?? this.lampCardInk,
        heat: heat,
        chart: chart,
      );
}

/// A merchant's colour brought towards the ink until it can be read on [on].
class _Readable {
  const _Readable(this.colour, {required this.on, required this.ink});

  final Color colour;
  final Color on;
  final Color ink;

  Color get asMark => _reaching(3);
  Color get asText => _reaching(4.5);

  Color _reaching(double contrast) => [
        for (double share = 0; share < 1; share += .1)
          Color.lerp(colour, ink, share)!,
      ].firstWhere((candidate) => contrastOf(candidate, on) >= contrast,
          orElse: () => ink);
}
