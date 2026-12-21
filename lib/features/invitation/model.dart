import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/strings.dart';

const languages = {
  'en': 'English',
  'ur': 'اردو',
  'hi': 'हिन्दी',
  'ar': 'العربية',
};
bool rtl(String code) => code == 'ar' || code == 'ur';
const fallbacks = ['Deva', 'Naskh', 'DM'];

enum Occasion {
  wedding,
  nikah,
  mehndi,
  walima,
  reception,
  engagement,
  haldi,
  baraat;

  String label(Strings s) => [
    s.wedding,
    s.nikah,
    s.mehndi,
    s.walima,
    s.reception,
    s.engagement,
    s.haldi,
    s.baraat,
  ][index];
}

/// Ornament family painted behind the text. See [PaperArt].
enum Motif { classic, jaali, mandala, marigold, paisley, star, minimal }

enum Design {
  ivory(
    Color(0xfffff4d8),
    Color(0xff5b2025),
    Color(0xffb88943),
    Color(0xffb23342),
    Color(0xff59785c),
    suits: [Occasion.wedding, Occasion.reception, Occasion.engagement],
  ),
  midnight(
    Color(0xff103d3d),
    Color(0xfffff1d1),
    Color(0xffe2ba71),
    Color(0xfff2a095),
    Color(0xff65a192),
    suits: [Occasion.nikah, Occasion.walima],
  ),
  rose(
    Color(0xffffeae9),
    Color(0xff762641),
    Color(0xffb47761),
    Color(0xffc24a68),
    Color(0xff68846e),
    suits: [Occasion.engagement, Occasion.reception, Occasion.mehndi],
  ),
  ruby(
    Color(0xff701b32),
    Color(0xffffedca),
    Color(0xffe4b867),
    Color(0xffffc587),
    Color(0xffc59659),
    suits: [Occasion.wedding, Occasion.baraat],
  ),
  sage(
    Color(0xffedf3df),
    Color(0xff193f38),
    Color(0xffa8894d),
    Color(0xfffcfcf3),
    Color(0xff437561),
    suits: [Occasion.mehndi, Occasion.haldi, Occasion.walima],
  ),
  indigo(
    Color(0xff22365d),
    Color(0xfffaf3df),
    Color(0xffd8b276),
    Color(0xffc3d8f0),
    Color(0xff6e92bf),
    suits: [Occasion.nikah, Occasion.walima, Occasion.wedding],
  ),
  jaaliSandstone(
    Color(0xfff7e4d4),
    Color(0xff6b2418),
    Color(0xffb3643c),
    Color(0xffc8553d),
    Color(0xff7d8450),
    motif: Motif.jaali,
    suits: [Occasion.wedding, Occasion.baraat, Occasion.reception],
  ),
  jaaliEmerald(
    Color(0xff0f3b2e),
    Color(0xfffff3dc),
    Color(0xffdcb873),
    Color(0xfff0b49b),
    Color(0xff6fa685),
    motif: Motif.jaali,
    suits: [Occasion.nikah, Occasion.walima, Occasion.wedding],
  ),
  mandalaSaffron(
    Color(0xfffff0d9),
    Color(0xff7a2c0c),
    Color(0xffd0831a),
    Color(0xffe0592a),
    Color(0xff8a8a2e),
    motif: Motif.mandala,
    suits: [Occasion.haldi, Occasion.mehndi, Occasion.wedding],
  ),
  mandalaPlum(
    Color(0xff3d1838),
    Color(0xfffff0e0),
    Color(0xffe0b26e),
    Color(0xfff2a6b8),
    Color(0xffa3b07a),
    motif: Motif.mandala,
    suits: [Occasion.reception, Occasion.engagement, Occasion.wedding],
  ),
  marigoldHaldi(
    Color(0xfffff4c7),
    Color(0xff6e3300),
    Color(0xffd68400),
    Color(0xfff29a0c),
    Color(0xff5c8a2b),
    motif: Motif.marigold,
    suits: [Occasion.haldi, Occasion.mehndi],
  ),
  marigoldMehndi(
    Color(0xff2e4a1f),
    Color(0xfffff6dc),
    Color(0xfff3c04a),
    Color(0xfff28b1e),
    Color(0xff9cc06a),
    motif: Motif.marigold,
    suits: [Occasion.mehndi, Occasion.haldi, Occasion.baraat],
  ),
  paisleyHenna(
    Color(0xfff6e7d2),
    Color(0xff552a12),
    Color(0xff92502a),
    Color(0xffb8532c),
    Color(0xff6f7b3b),
    motif: Motif.paisley,
    suits: [Occasion.mehndi, Occasion.engagement],
  ),
  paisleyTeal(
    Color(0xff0f4650),
    Color(0xfffdf3df),
    Color(0xffe2bd74),
    Color(0xff7fd0c3),
    Color(0xff86b58a),
    motif: Motif.paisley,
    suits: [Occasion.mehndi, Occasion.reception, Occasion.engagement],
  ),
  starPearl(
    Color(0xfff5f2eb),
    Color(0xff1e3858),
    Color(0xffb0925a),
    Color(0xff8fb0d0),
    Color(0xff6f9182),
    motif: Motif.star,
    suits: [Occasion.nikah, Occasion.walima, Occasion.engagement],
  ),
  starEmerald(
    Color(0xff0c4733),
    Color(0xfffff6e2),
    Color(0xffe3c47c),
    Color(0xfff4dca0),
    Color(0xff74b08f),
    motif: Motif.star,
    suits: [Occasion.nikah, Occasion.walima],
  ),
  minimalBlush(
    Color(0xfffcf2ef),
    Color(0xff4a2c33),
    Color(0xffc29a76),
    Color(0xffe1a2a5),
    Color(0xff94a88e),
    motif: Motif.minimal,
    suits: [Occasion.engagement, Occasion.reception, Occasion.walima],
  ),
  minimalCharcoal(
    Color(0xff2a2a2e),
    Color(0xfff4eadc),
    Color(0xffd3b383),
    Color(0xffe8c4b0),
    Color(0xff9db39a),
    motif: Motif.minimal,
    suits: [Occasion.reception, Occasion.engagement],
  );

  const Design(
    this.paper,
    this.text,
    this.gold,
    this.flower,
    this.green, {
    this.motif = Motif.classic,
    this.suits = const [],
  });
  final Color paper, text, gold, flower, green;
  final Motif motif;

  /// Occasions this design is shown first for in the gallery.
  final List<Occasion> suits;

  String label(Strings s) => switch (this) {
    ivory => s.ivory,
    midnight => s.midnight,
    rose => s.rose,
    ruby => s.ruby,
    sage => s.sage,
    indigo => s.indigo,
    jaaliSandstone => s.jaaliSandstone,
    jaaliEmerald => s.jaaliEmerald,
    mandalaSaffron => s.mandalaSaffron,
    mandalaPlum => s.mandalaPlum,
    marigoldHaldi => s.marigoldHaldi,
    marigoldMehndi => s.marigoldMehndi,
    paisleyHenna => s.paisleyHenna,
    paisleyTeal => s.paisleyTeal,
    starPearl => s.starPearl,
    starEmerald => s.starEmerald,
    minimalBlush => s.minimalBlush,
    minimalCharcoal => s.minimalCharcoal,
  };

  /// Every design, with those suited to [occasion] first.
  static List<Design> forOccasion(Occasion occasion) => [
    ...values.where((d) => d.suits.contains(occasion)),
    ...values.where((d) => !d.suits.contains(occasion)),
  ];
}

enum Lettering { classic, script, bold }

@immutable
class Invitation {
  const Invitation({
    required this.id,
    required this.language,
    this.design = Design.ivory,
    this.occasion = Occasion.wedding,
    this.first = '',
    this.second = '',
    this.date = '',
    this.venue = '',
    this.message = '',
    this.qr = false,
    this.lettering = Lettering.script,
    this.photo,
    this.guests = const [],
  });
  static const maxGuests = 200;
  final String id, language, first, second, date, venue, message;
  final bool qr;
  final Design design;
  final Occasion occasion;
  final Lettering lettering;

  /// File name of the couple photo inside the app's private photo folder.
  final String? photo;

  /// Names for personalised copies, such as "Khan family".
  final List<String> guests;

  static List<String> parseGuests(String text) => text
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .take(maxGuests)
      .toList();

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();
  String get names =>
      [first, second].where((e) => e.trim().isNotEmpty).join(' & ');
  Uri get mapLink => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': venue.trim(),
  });

  Invitation copyWith({
    String? id,
    String? language,
    Design? design,
    Occasion? occasion,
    String? first,
    String? second,
    String? date,
    String? venue,
    String? message,
    bool? qr,
    Lettering? lettering,
    Object? photo = _keep,
    List<String>? guests,
  }) => Invitation(
    id: id ?? this.id,
    language: language ?? this.language,
    design: design ?? this.design,
    occasion: occasion ?? this.occasion,
    first: first ?? this.first,
    second: second ?? this.second,
    date: date ?? this.date,
    venue: venue ?? this.venue,
    message: message ?? this.message,
    qr: qr ?? this.qr,
    lettering: lettering ?? this.lettering,
    photo: identical(photo, _keep) ? this.photo : photo as String?,
    guests: guests ?? this.guests,
  );
  static const _keep = Object();

  Map<String, dynamic> toJson() => {
    'id': id,
    'language': language,
    'design': design.name,
    'occasion': occasion.name,
    'first': first,
    'second': second,
    'date': date,
    'venue': venue,
    'message': message,
    'qr': qr,
    'lettering': lettering.name,
    if (photo != null) 'photo': photo,
    if (guests.isNotEmpty) 'guests': guests,
  };
  factory Invitation.fromJson(Map<String, dynamic> data) => Invitation(
    id: data['id'] as String,
    language: data['language'] as String,
    design: Design.values.byName(data['design']),
    occasion: Occasion.values.byName(data['occasion']),
    first: data['first'],
    second: data['second'],
    date: data['date'],
    venue: data['venue'],
    message: data['message'],
    qr: data['qr'],
    lettering: Lettering.values.byName(data['lettering']),
    photo: data['photo'] as String?,
    guests: [
      for (final name in data['guests'] as List? ?? const []) name as String,
    ],
  );
}
