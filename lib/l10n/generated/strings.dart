import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'strings_ar.dart';
import 'strings_en.dart';
import 'strings_hi.dart';
import 'strings_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings)!;
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('hi'),
    Locale('ur'),
  ];

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Shaadi Studio'**
  String get title;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Designs'**
  String get browse;

  /// No description provided for @drafts.
  ///
  /// In en, this message translates to:
  /// **'My cards'**
  String get drafts;

  /// No description provided for @hero.
  ///
  /// In en, this message translates to:
  /// **'Your wedding,\nyour invitation'**
  String get hero;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Create a card'**
  String get start;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Choose a design'**
  String get collection;

  /// No description provided for @wedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get wedding;

  /// No description provided for @nikah.
  ///
  /// In en, this message translates to:
  /// **'Nikah'**
  String get nikah;

  /// No description provided for @mehndi.
  ///
  /// In en, this message translates to:
  /// **'Mehndi'**
  String get mehndi;

  /// No description provided for @walima.
  ///
  /// In en, this message translates to:
  /// **'Walima'**
  String get walima;

  /// No description provided for @reception.
  ///
  /// In en, this message translates to:
  /// **'Reception'**
  String get reception;

  /// No description provided for @engagement.
  ///
  /// In en, this message translates to:
  /// **'Engagement'**
  String get engagement;

  /// No description provided for @haldi.
  ///
  /// In en, this message translates to:
  /// **'Haldi'**
  String get haldi;

  /// No description provided for @baraat.
  ///
  /// In en, this message translates to:
  /// **'Baraat'**
  String get baraat;

  /// No description provided for @ivory.
  ///
  /// In en, this message translates to:
  /// **'Ivory arches'**
  String get ivory;

  /// No description provided for @midnight.
  ///
  /// In en, this message translates to:
  /// **'Moonlit garden'**
  String get midnight;

  /// No description provided for @ruby.
  ///
  /// In en, this message translates to:
  /// **'Royal ruby'**
  String get ruby;

  /// No description provided for @rose.
  ///
  /// In en, this message translates to:
  /// **'Rose garden'**
  String get rose;

  /// No description provided for @indigo.
  ///
  /// In en, this message translates to:
  /// **'Blue palace'**
  String get indigo;

  /// No description provided for @sage.
  ///
  /// In en, this message translates to:
  /// **'Olive grove'**
  String get sage;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Please join us to celebrate'**
  String get invite;

  /// No description provided for @andWord.
  ///
  /// In en, this message translates to:
  /// **'&'**
  String get andWord;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit invitation'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved to My cards'**
  String get saved;

  /// No description provided for @event.
  ///
  /// In en, this message translates to:
  /// **'Celebration'**
  String get event;

  /// No description provided for @first.
  ///
  /// In en, this message translates to:
  /// **'First name on card'**
  String get first;

  /// No description provided for @second.
  ///
  /// In en, this message translates to:
  /// **'Second name on card'**
  String get second;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get date;

  /// No description provided for @venue.
  ///
  /// In en, this message translates to:
  /// **'Venue and address'**
  String get venue;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Invitation message'**
  String get message;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @qr.
  ///
  /// In en, this message translates to:
  /// **'Add a map QR code'**
  String get qr;

  /// No description provided for @qrNote.
  ///
  /// In en, this message translates to:
  /// **'Opens a Google Maps search for your venue. Check the address before sharing.'**
  String get qrNote;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Please fill in this field'**
  String get requiredField;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Your invitation'**
  String get ready;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share invitation'**
  String get share;

  /// No description provided for @saveImage.
  ///
  /// In en, this message translates to:
  /// **'Save PNG'**
  String get saveImage;

  /// No description provided for @savePdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get savePdf;

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get fileSaved;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t finish that action. Please try again.'**
  String get error;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Your saved cards will appear here'**
  String get empty;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this card from your device?'**
  String get confirmDelete;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discard;

  /// No description provided for @discardButton.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardButton;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Event details'**
  String get details;

  /// No description provided for @style.
  ///
  /// In en, this message translates to:
  /// **'Card style'**
  String get style;

  /// No description provided for @cardLang.
  ///
  /// In en, this message translates to:
  /// **'Invitation language'**
  String get cardLang;

  /// No description provided for @lettering.
  ///
  /// In en, this message translates to:
  /// **'Name style'**
  String get lettering;

  /// No description provided for @classic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get classic;

  /// No description provided for @script.
  ///
  /// In en, this message translates to:
  /// **'Calligraphy'**
  String get script;

  /// No description provided for @bold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get bold;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled invitation'**
  String get untitled;

  /// No description provided for @sampleOne.
  ///
  /// In en, this message translates to:
  /// **'Aisha'**
  String get sampleOne;

  /// No description provided for @sampleTwo.
  ///
  /// In en, this message translates to:
  /// **'Zayn'**
  String get sampleTwo;

  /// No description provided for @sampleDate.
  ///
  /// In en, this message translates to:
  /// **'18 April 2027 · 7 PM'**
  String get sampleDate;

  /// No description provided for @sampleVenue.
  ///
  /// In en, this message translates to:
  /// **'Rosewood Gardens'**
  String get sampleVenue;

  /// No description provided for @one.
  ///
  /// In en, this message translates to:
  /// **'Aarav'**
  String get one;

  /// No description provided for @two.
  ///
  /// In en, this message translates to:
  /// **'Meera'**
  String get two;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Save or share'**
  String get photos;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Create a copy'**
  String get copy;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Card options'**
  String get options;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved cards could not be read. Restart the app to try again.'**
  String get loadFailed;

  /// No description provided for @jaaliSandstone.
  ///
  /// In en, this message translates to:
  /// **'Sandstone jaali'**
  String get jaaliSandstone;

  /// No description provided for @jaaliEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald jaali'**
  String get jaaliEmerald;

  /// No description provided for @mandalaSaffron.
  ///
  /// In en, this message translates to:
  /// **'Saffron mandala'**
  String get mandalaSaffron;

  /// No description provided for @mandalaPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum mandala'**
  String get mandalaPlum;

  /// No description provided for @marigoldHaldi.
  ///
  /// In en, this message translates to:
  /// **'Haldi marigolds'**
  String get marigoldHaldi;

  /// No description provided for @marigoldMehndi.
  ///
  /// In en, this message translates to:
  /// **'Mehndi marigolds'**
  String get marigoldMehndi;

  /// No description provided for @paisleyHenna.
  ///
  /// In en, this message translates to:
  /// **'Henna paisley'**
  String get paisleyHenna;

  /// No description provided for @paisleyTeal.
  ///
  /// In en, this message translates to:
  /// **'Peacock paisley'**
  String get paisleyTeal;

  /// No description provided for @starPearl.
  ///
  /// In en, this message translates to:
  /// **'Pearl stars'**
  String get starPearl;

  /// No description provided for @starEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald stars'**
  String get starEmerald;

  /// No description provided for @minimalBlush.
  ///
  /// In en, this message translates to:
  /// **'Blush minimal'**
  String get minimalBlush;

  /// No description provided for @minimalCharcoal.
  ///
  /// In en, this message translates to:
  /// **'Charcoal minimal'**
  String get minimalCharcoal;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @photoNote.
  ///
  /// In en, this message translates to:
  /// **'The photo stays on this device until you share the card.'**
  String get photoNote;

  /// No description provided for @guests.
  ///
  /// In en, this message translates to:
  /// **'Guest names'**
  String get guests;

  /// No description provided for @guestsHint.
  ///
  /// In en, this message translates to:
  /// **'One name per line, for example Khan family'**
  String get guestsHint;

  /// No description provided for @guestLine.
  ///
  /// In en, this message translates to:
  /// **'Dear {name}'**
  String guestLine(String name);

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get everyone;

  /// No description provided for @forGuest.
  ///
  /// In en, this message translates to:
  /// **'Personalise for a guest'**
  String get forGuest;

  /// No description provided for @saveAll.
  ///
  /// In en, this message translates to:
  /// **'Save a card for each guest'**
  String get saveAll;

  /// No description provided for @savingProgress.
  ///
  /// In en, this message translates to:
  /// **'Saving {done} of {total}'**
  String savingProgress(int done, int total);

  /// No description provided for @savedAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card saved} other{{count} cards saved}}'**
  String savedAll(int count);

  /// No description provided for @removeBackground.
  ///
  /// In en, this message translates to:
  /// **'Remove background'**
  String get removeBackground;

  /// No description provided for @restoreBackground.
  ///
  /// In en, this message translates to:
  /// **'Restore background'**
  String get restoreBackground;

  /// No description provided for @noPerson.
  ///
  /// In en, this message translates to:
  /// **'No people were found in this photo. Try a closer photo.'**
  String get noPerson;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contact;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licenses;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version of Shaadi Studio is available.'**
  String get updateBody;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'hi', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return StringsAr();
    case 'en':
      return StringsEn();
    case 'hi':
      return StringsHi();
    case 'ur':
      return StringsUr();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
