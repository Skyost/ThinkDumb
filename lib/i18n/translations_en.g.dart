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

  /// en: 'Think Dumb saves your note on this device without encrypting it. The app doesn’t collect or share your data.'
  String get storage => 'Think Dumb saves your note on this device without encrypting it. The app doesn’t collect or share your data.';

  /// en: 'Anyone who can see your home screen can scroll through the entire note in the widget.'
  String get widget => 'Anyone who can see your home screen can scroll through the entire note in the widget.';

  /// en: 'Clear the app’s storage to delete the note and widget settings. Android may back them up or transfer them to another device, depending on your settings.'
  String get androidStorage => 'Clear the app’s storage to delete the note and widget settings. Android may back them up or transfer them to another device, depending on your settings.';

  /// en: 'Contact Skyost at skyost.eu/#contact.'
  String get contact => 'Contact Skyost at skyost.eu/#contact.';

  /// en: 'Licenses'
  String get licenses => 'Licenses';

  /// en: 'Application license'
  String get appLicense => 'Application license';

  /// en: 'Third-party components'
  String get thirdParty => 'Third-party components';

  /// en: '$count notices'
  String multipleNotices({required Object count}) => '${count} notices';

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

  /// en: 'Scroll to read your note. Tap to edit it in Think Dumb.'
  String get description => 'Scroll to read your note. Tap to edit it in Think Dumb.';

  /// en: 'Tap to write a note…'
  String get empty => 'Tap to write a note…';

  /// en: 'Tap to open your note in Think Dumb.'
  String get unavailable => 'Tap to open your note in Think Dumb.';

  /// en: 'Note saved, widget not updated'
  String get updateFailed => 'Note saved, widget not updated';

  /// en: 'Widget settings'
  String get settings => 'Widget settings';

  /// en: 'Pick up the photos Call Sam after lunch'
  String get sample => 'Pick up the photos\nCall Sam after lunch';

  /// en: 'Show title and icon'
  String get showTitle => 'Show title and icon';

  /// en: 'Text size'
  String get textSize => 'Text size';

  /// en: 'Small'
  String get small => 'Small';

  /// en: 'Normal'
  String get normal => 'Normal';

  /// en: 'Large'
  String get large => 'Large';

  /// en: 'Theme'
  String get theme => 'Theme';

  /// en: 'System'
  String get system => 'System';

  /// en: 'Light'
  String get light => 'Light';

  /// en: 'Dark'
  String get dark => 'Dark';

  /// en: 'Background opacity'
  String get opacity => 'Background opacity';

  /// en: '$value%'
  String percent({required Object value}) => '${value}%';

  /// en: 'Save'
  String get save => 'Save';

  /// en: 'Cancel'
  String get cancel => 'Cancel';

  /// en: 'Couldn’t load the widget settings.'
  String get loadFailed => 'Couldn’t load the widget settings.';

  /// en: 'Couldn’t save the widget settings.'
  String get saveFailed => 'Couldn’t save the widget settings.';

  /// en: 'Previous page'
  String get previous => 'Previous page';

  /// en: 'Next page'
  String get next => 'Next page';

  /// en: '$number/$total'
  String page({required Object number, required Object total}) => '${number}/${total}';

  /// en: 'Reset settings'
  String get reset => 'Reset settings';

  /// en: 'Background color'
  String get background => 'Background color';

  /// en: 'Paper'
  String get natural => 'Paper';

  /// en: 'Honey'
  String get honey => 'Honey';

  /// en: 'Peach'
  String get peach => 'Peach';

  /// en: 'Rose'
  String get rose => 'Rose';

  /// en: 'Lavender'
  String get lavender => 'Lavender';

  /// en: 'Sky'
  String get sky => 'Sky';

  /// en: 'Mint'
  String get mint => 'Mint';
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

  /// en: 'Quit without saving?'
  String get exitTitle => 'Quit without saving?';

  /// en: 'Your note couldn’t be saved. If you quit now, you’ll lose your latest changes.'
  String get exitWarning => 'Your note couldn’t be saved. If you quit now, you’ll lose your latest changes.';

  /// en: 'Quit anyway'
  String get exitAnyway => 'Quit anyway';

  /// en: 'Back to note'
  String get exitCancel => 'Back to note';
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
