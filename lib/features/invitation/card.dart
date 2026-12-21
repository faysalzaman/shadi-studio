import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/photos.dart';
import '../../l10n/generated/strings.dart';
import 'art.dart';
import 'model.dart';

class InvitationCard extends ConsumerWidget {
  const InvitationCard(
    this.card, {
    super.key,
    this.example = false,
    this.guest,
  });
  final Invitation card;
  final bool example;

  /// Personalises this copy for one guest, such as "Khan family".
  final String? guest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(photoStoreProvider).file(card.photo);
    final addressee = guest?.trim() ?? '';
    final s = lookupStrings(Locale(card.language));
    final d = card.design;
    final showMap = card.qr && card.venue.trim().isNotEmpty;
    final alternate = example && d.index.isOdd;
    final language = card.language;
    final isRtl = rtl(language);
    final latin = language == 'en';
    final script = card.lettering == Lettering.script;
    final nameFont = isRtl
        ? 'Naskh'
        : (language == 'hi' ? 'Deva' : (script ? 'Script' : 'Fraunces'));
    final primary = card.lettering == Lettering.bold
        ? FontWeight.w800
        : FontWeight.w400;
    final size = latin && script ? 65.0 : 48.0;
    final showTwo = example || card.second.trim().isNotEmpty;
    String display(String value, String placeholder) =>
        value.trim().isEmpty && example ? placeholder : value.trim();
    Widget line(
      String value,
      double top,
      double height,
      double font, {
      double width = 266,
      String family = 'DM',
      FontWeight weight = FontWeight.w400,
      double tracking = 0,
      double? wrap,
    }) {
      final text = Text(
        value,
        textAlign: TextAlign.center,
        softWrap: wrap != null,
        style: TextStyle(
          decoration: TextDecoration.none,
          fontFamily: family,
          fontFamilyFallback: fallbacks,
          fontSize: font,
          color: d.text,
          fontWeight: weight,
          height: 1.25,
          letterSpacing: latin ? tracking : 0,
        ),
      );
      return Positioned(
        top: top,
        left: (400 - width) / 2,
        width: width,
        height: height,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: wrap == null ? text : SizedBox(width: wrap, child: text),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 5 / 7,
      child: FittedBox(
        fit: BoxFit.contain,
        child: MediaQuery.withNoTextScaling(
          child: Directionality(
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: SizedBox(
              width: 400,
              height: 560,
              child: CustomPaint(
                painter: PaperArt(d),
                child: Stack(
                  children: [
                    if (photo != null)
                      Positioned(
                        top: 36,
                        left: 158,
                        width: 84,
                        height: 84,
                        child: DecoratedBox(
                          // The tint shows behind photos without a background.
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Color.lerp(d.paper, d.gold, .38)!,
                                Color.lerp(d.paper, d.gold, .12)!,
                              ],
                            ),
                            border: Border.all(color: d.gold, width: 1.6),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(3.5),
                            child: ClipOval(
                              child: Image(
                                image: photoImage(photo),
                                fit: BoxFit.cover,
                                gaplessPlayback: true,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (addressee.isNotEmpty)
                      line(
                        s.guestLine(addressee),
                        124,
                        22,
                        15,
                        width: 230,
                        weight: FontWeight.w700,
                      ),
                    line(
                      card.message.trim().isEmpty
                          ? s.invite
                          : card.message.trim(),
                      addressee.isEmpty ? 129 : 146,
                      addressee.isEmpty ? 47 : 31,
                      17,
                      wrap: 275,
                      weight: FontWeight.w500,
                    ),
                    line(
                      card.occasion.label(s).toUpperCase(),
                      176,
                      35,
                      23,
                      tracking: 3.3,
                      family: 'Fraunces',
                      weight: FontWeight.w600,
                    ),
                    line(
                      display(card.first, alternate ? s.two : s.sampleOne),
                      showTwo ? 210 : 244,
                      75,
                      size,
                      family: nameFont,
                      weight: primary,
                      width: 253,
                    ),
                    if (showTwo) ...[
                      line(
                        s.andWord,
                        278,
                        32,
                        25,
                        family: isRtl ? 'Naskh' : 'Fraunces',
                      ),
                      line(
                        display(card.second, alternate ? s.one : s.sampleTwo),
                        303,
                        75,
                        size,
                        family: nameFont,
                        weight: primary,
                        width: 253,
                      ),
                    ],
                    Positioned(
                      top: 381,
                      left: 135,
                      width: 130,
                      child: Divider(height: 1, thickness: 1.3, color: d.gold),
                    ),
                    line(
                      display(card.date, s.sampleDate),
                      391,
                      30,
                      18,
                      weight: FontWeight.w700,
                      tracking: .4,
                    ),
                    line(
                      display(card.venue, s.sampleVenue),
                      422,
                      showMap ? 36 : 56,
                      16,
                      width: 237,
                      wrap: 237,
                    ),
                    if (showMap)
                      Positioned(
                        top: 460,
                        left: 168,
                        width: 64,
                        height: 64,
                        child: QrImageView(
                          data: card.mapLink.toString(),
                          version: QrVersions.auto,
                          padding: const EdgeInsets.all(6),
                          backgroundColor: Colors.white,
                        ),
                      )
                    else
                      Positioned(
                        top: 489,
                        left: 193,
                        child: Transform.rotate(
                          angle: .7854,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              border: Border.all(color: d.gold, width: 2),
                            ),
                          ),
                        ),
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
}
