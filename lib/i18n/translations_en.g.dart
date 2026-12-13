///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element

class Translations with BaseTranslations<AppLocale, Translations> {
  /// Returns the current translations of the given [context].
  ///
  /// Usage:
  /// final t = Translations.of(context);
  static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

  /// You can call this constructor and build your own translation instance of this locale.
  /// Constructing via the enum [AppLocale.build] is preferred.
  Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
    : assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
      _meta =
          meta ??
          TranslationMetadata(
            locale: AppLocale.en,
            overrides: overrides ?? {},
            cardinalResolver: cardinalResolver,
            ordinalResolver: ordinalResolver,
          );

  /// Metadata for the translations of <en>.
  final TranslationMetadata<AppLocale, Translations> _meta;
  @override
  TranslationMetadata<AppLocale, Translations> get $meta => _meta;

  late final Translations _root = this; // ignore: unused_field

  Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

  // Translations
  late final Translations$about$en about = Translations$about$en._(_root);
  late final Translations$editor$en editor = Translations$editor$en._(_root);
  late final Translations$homeWidget$en homeWidget = Translations$homeWidget$en._(_root);
  late final Translations$storage$en storage = Translations$storage$en._(_root);
  late final Translations$window$en window = Translations$window$en._(_root);
}

// Path: about
class Translations$about$en {
  Translations$about$en._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// en: 'About $app'
  String title({required Object app}) => 'About ${app}';

  /// en: 'Version $number'
  String version({required Object number}) => 'Version ${number}';

  /// en: 'Version unavailable'
  String get versionUnavailable => 'Version unavailable';

  /// en: 'Privacy policy'
  String get privacy => 'Privacy policy';

  /// en: 'Think Dumb saves your note on this device without encrypting it. The app doesn’t collect or share your data.'
  String get storage => 'Think Dumb saves your note on this device without encrypting it. The app doesn’t collect or share your data.';

  /// en: 'Anyone who can see your home screen can read the widget preview.'
  String get widget => 'Anyone who can see your home screen can read the widget preview.';

  /// en: 'Clear the app’s storage to delete the note and preview. Android may back them up or transfer them to another device, depending on your settings.'
  String get androidStorage => 'Clear the app’s storage to delete the note and preview. Android may back them up or transfer them to another device, depending on your settings.';

  /// en: 'Contact Hugo Delaunay (Skyost) at skyost.eu/#contact.'
  String get contact => 'Contact Hugo Delaunay (Skyost) at skyost.eu/#contact.';

  /// en: 'Licenses'
  String get licenses => 'Licenses';

  /// en: 'Couldn’t load the licenses.'
  String get licenseError => 'Couldn’t load the licenses.';

  /// en: 'Other notices'
  String get otherNotices => 'Other notices';

  /// en: 'Close'
  String get close => 'Close';

  /// en: 'Back'
  String get back => 'Back';
}

// Path: editor
class Translations$editor$en {
  Translations$editor$en._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// en: 'Note'
  String get label => 'Note';

  /// en: 'What’s on your mind?'
  String get hint => 'What’s on your mind?';

  /// en: 'Undo'
  String get undo => 'Undo';

  /// en: 'Redo'
  String get redo => 'Redo';

  /// en: 'Bold'
  String get bold => 'Bold';

  /// en: 'Italic'
  String get italic => 'Italic';

  /// en: 'Strikethrough'
  String get strike => 'Strikethrough';

  /// en: 'Highlight'
  String get highlight => 'Highlight';

  /// en: 'Bulleted list'
  String get bullets => 'Bulleted list';

  /// en: 'Checklist'
  String get checklist => 'Checklist';
}

// Path: homeWidget
class Translations$homeWidget$en {
  Translations$homeWidget$en._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// en: 'Tap the note to open Think Dumb.'
  String get description => 'Tap the note to open Think Dumb.';

  /// en: 'Tap to write a note…'
  String get empty => 'Tap to write a note…';

  /// en: 'Note saved, widget not updated'
  String get updateFailed => 'Note saved, widget not updated';
}

// Path: storage
class Translations$storage$en {
  Translations$storage$en._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// en: 'Opening note'
  String get opening => 'Opening note';

  /// en: 'Couldn’t read the note. The file is unchanged.'
  String get openFailed => 'Couldn’t read the note. The file is unchanged.';

  /// en: 'Saved'
  String get saved => 'Saved';

  /// en: 'Saving…'
  String get saving => 'Saving…';

  /// en: 'Note not saved'
  String get saveFailed => 'Note not saved';

  /// en: 'Retry'
  String get retry => 'Retry';
}

// Path: window
class Translations$window$en {
  Translations$window$en._(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// en: 'Keep on top'
  String get pin => 'Keep on top';

  /// en: 'Unpin window'
  String get unpin => 'Unpin window';
}
