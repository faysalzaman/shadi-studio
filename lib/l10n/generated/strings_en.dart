// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Shaadi Studio';

  @override
  String get language => 'Language';

  @override
  String get browse => 'Designs';

  @override
  String get drafts => 'My cards';

  @override
  String get hero => 'Your wedding,\nyour invitation';

  @override
  String get start => 'Create a card';

  @override
  String get collection => 'Choose a design';

  @override
  String get wedding => 'Wedding';

  @override
  String get nikah => 'Nikah';

  @override
  String get mehndi => 'Mehndi';

  @override
  String get walima => 'Walima';

  @override
  String get reception => 'Reception';

  @override
  String get engagement => 'Engagement';

  @override
  String get haldi => 'Haldi';

  @override
  String get baraat => 'Baraat';

  @override
  String get ivory => 'Ivory arches';

  @override
  String get midnight => 'Moonlit garden';

  @override
  String get ruby => 'Royal ruby';

  @override
  String get rose => 'Rose garden';

  @override
  String get indigo => 'Blue palace';

  @override
  String get sage => 'Olive grove';

  @override
  String get invite => 'Please join us to celebrate';

  @override
  String get andWord => '&';

  @override
  String get edit => 'Edit invitation';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved to My cards';

  @override
  String get event => 'Celebration';

  @override
  String get first => 'First name on card';

  @override
  String get second => 'Second name on card';

  @override
  String get date => 'Date and time';

  @override
  String get venue => 'Venue and address';

  @override
  String get message => 'Invitation message';

  @override
  String get optional => 'Optional';

  @override
  String get qr => 'Add a map QR code';

  @override
  String get qrNote =>
      'Opens a Google Maps search for your venue. Check the address before sharing.';

  @override
  String get requiredField => 'Please fill in this field';

  @override
  String get preview => 'Preview';

  @override
  String get ready => 'Your invitation';

  @override
  String get share => 'Share invitation';

  @override
  String get saveImage => 'Save PNG';

  @override
  String get savePdf => 'Save PDF';

  @override
  String get fileSaved => 'File saved';

  @override
  String get error => 'Couldn’t finish that action. Please try again.';

  @override
  String get empty => 'Your saved cards will appear here';

  @override
  String get delete => 'Delete';

  @override
  String get confirmDelete => 'Delete this card from your device?';

  @override
  String get discard => 'Discard changes?';

  @override
  String get discardButton => 'Discard';

  @override
  String get cancel => 'Cancel';

  @override
  String get details => 'Event details';

  @override
  String get style => 'Card style';

  @override
  String get cardLang => 'Invitation language';

  @override
  String get lettering => 'Name style';

  @override
  String get classic => 'Classic';

  @override
  String get script => 'Calligraphy';

  @override
  String get bold => 'Bold';

  @override
  String get untitled => 'Untitled invitation';

  @override
  String get sampleOne => 'Aisha';

  @override
  String get sampleTwo => 'Zayn';

  @override
  String get sampleDate => '18 April 2027 · 7 PM';

  @override
  String get sampleVenue => 'Rosewood Gardens';

  @override
  String get one => 'Aarav';

  @override
  String get two => 'Meera';

  @override
  String get photos => 'Save or share';

  @override
  String get copy => 'Create a copy';

  @override
  String get options => 'Card options';

  @override
  String get loadFailed =>
      'Saved cards could not be read. Restart the app to try again.';

  @override
  String get jaaliSandstone => 'Sandstone jaali';

  @override
  String get jaaliEmerald => 'Emerald jaali';

  @override
  String get mandalaSaffron => 'Saffron mandala';

  @override
  String get mandalaPlum => 'Plum mandala';

  @override
  String get marigoldHaldi => 'Haldi marigolds';

  @override
  String get marigoldMehndi => 'Mehndi marigolds';

  @override
  String get paisleyHenna => 'Henna paisley';

  @override
  String get paisleyTeal => 'Peacock paisley';

  @override
  String get starPearl => 'Pearl stars';

  @override
  String get starEmerald => 'Emerald stars';

  @override
  String get minimalBlush => 'Blush minimal';

  @override
  String get minimalCharcoal => 'Charcoal minimal';

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoNote =>
      'The photo stays on this device until you share the card.';

  @override
  String get guests => 'Guest names';

  @override
  String get guestsHint => 'One name per line, for example Khan family';

  @override
  String guestLine(String name) {
    return 'Dear $name';
  }

  @override
  String get everyone => 'Everyone';

  @override
  String get forGuest => 'Personalise for a guest';

  @override
  String get saveAll => 'Save a card for each guest';

  @override
  String savingProgress(int done, int total) {
    return 'Saving $done of $total';
  }

  @override
  String savedAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards saved',
      one: '1 card saved',
    );
    return '$_temp0';
  }

  @override
  String get removeBackground => 'Remove background';

  @override
  String get restoreBackground => 'Restore background';

  @override
  String get noPerson =>
      'No people were found in this photo. Try a closer photo.';

  @override
  String get about => 'About';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contact => 'Contact us';

  @override
  String get licenses => 'Licences';

  @override
  String get updateTitle => 'Update available';

  @override
  String get updateBody => 'A newer version of Shaadi Studio is available.';

  @override
  String get updateNow => 'Update';

  @override
  String get later => 'Later';
}
