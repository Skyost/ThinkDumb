///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';

import 'translations.g.dart';

// Path: <root>
class TranslationsFr with BaseTranslations<AppLocale, Translations> implements Translations {
  /// You can call this constructor and build your own translation instance of this locale.
  /// Constructing via the enum [AppLocale.build] is preferred.
  TranslationsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
    : assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
      _meta =
          meta ??
          TranslationMetadata(
            locale: AppLocale.fr,
            overrides: overrides ?? {},
            cardinalResolver: cardinalResolver,
            ordinalResolver: ordinalResolver,
          );

  /// Metadata for the translations of <fr>.
  final TranslationMetadata<AppLocale, Translations> _meta;
  @override
  TranslationMetadata<AppLocale, Translations> get $meta => _meta;

  late final TranslationsFr _root = this; // ignore: unused_field

  @override
  TranslationsFr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFr(meta: meta ?? this.$meta);

  // Translations
  @override
  late final _Translations$about$fr about = _Translations$about$fr._(_root);
  @override
  late final _Translations$editor$fr editor = _Translations$editor$fr._(_root);
  @override
  late final _Translations$homeWidget$fr homeWidget = _Translations$homeWidget$fr._(_root);
  @override
  late final _Translations$storage$fr storage = _Translations$storage$fr._(_root);
  @override
  late final _Translations$window$fr window = _Translations$window$fr._(_root);
}

// Path: about
class _Translations$about$fr implements Translations$about$en {
  _Translations$about$fr._(this._root);

  final TranslationsFr _root; // ignore: unused_field

  // Translations
  @override
  String title({required Object app}) => 'À propos de ${app}';
  @override
  String version({required Object number}) => 'Version ${number}';
  @override
  String get versionUnavailable => 'Version indisponible';
  @override
  String get storage => 'Think Dumb garde ta note en clair sur cet appareil, sans collecte ni partage de données.';
  @override
  String get widget => 'Toute personne qui voit ton écran d’accueil peut lire toute ta note dans le widget.';
  @override
  String get androidStorage =>
      'Efface les données de l’appli pour supprimer la note et les réglages des widgets. Selon tes préférences, Android peut sauvegarder ces données ou les transférer sur un autre appareil.';
  @override
  String get contact => 'Contacter Skyost sur skyost.eu/#contact.';
  @override
  String get licenses => 'Licences';
  @override
  String get appLicense => 'Licence de l’application';
  @override
  String get thirdParty => 'Composants tiers';
  @override
  String multipleNotices({required Object count}) => '${count} mentions';
  @override
  String get licenseError => 'Impossible de charger les licences.';
  @override
  String get otherNotices => 'Autres mentions';
  @override
  String get close => 'Fermer';
  @override
  String get back => 'Retour';
}

// Path: editor
class _Translations$editor$fr implements Translations$editor$en {
  _Translations$editor$fr._(this._root);

  final TranslationsFr _root; // ignore: unused_field

  // Translations
  @override
  String get label => 'Pense-bête';
  @override
  String get hint => 'Une idée à noter…';
  @override
  String get undo => 'Annuler';
  @override
  String get redo => 'Rétablir';
  @override
  String get bold => 'Gras';
  @override
  String get italic => 'Italique';
  @override
  String get strike => 'Barré';
  @override
  String get highlight => 'Surligner';
  @override
  String get bullets => 'Liste à puces';
  @override
  String get checklist => 'Cases à cocher';
}

// Path: homeWidget
class _Translations$homeWidget$fr implements Translations$homeWidget$en {
  _Translations$homeWidget$fr._(this._root);

  final TranslationsFr _root; // ignore: unused_field

  // Translations
  @override
  String get description => 'Fais défiler ta note et touche-la pour la modifier dans Think Dumb.';
  @override
  String get empty => 'Touche ici pour écrire une note…';
  @override
  String get unavailable => 'Touche ici pour ouvrir ta note dans Think Dumb.';
  @override
  String get updateFailed => 'Note enregistrée, widget non actualisé';
  @override
  String get settings => 'Réglages du widget';
  @override
  String get sample => 'Récupérer les photos\nAppeler Sam à midi';
  @override
  String get showTitle => 'Afficher le titre et l’icône';
  @override
  String get textSize => 'Taille du texte';
  @override
  String get small => 'Petite';
  @override
  String get normal => 'Normale';
  @override
  String get large => 'Grande';
  @override
  String get theme => 'Thème';
  @override
  String get system => 'Système';
  @override
  String get light => 'Clair';
  @override
  String get dark => 'Sombre';
  @override
  String get opacity => 'Opacité du fond';
  @override
  String percent({required Object value}) => '${value} %';
  @override
  String get save => 'Enregistrer';
  @override
  String get cancel => 'Annuler';
  @override
  String get loadFailed => 'Impossible de charger les réglages du widget.';
  @override
  String get saveFailed => 'Impossible d’enregistrer les réglages du widget.';
  @override
  String get previous => 'Page précédente';
  @override
  String get next => 'Page suivante';
  @override
  String page({required Object number, required Object total}) => '${number}/${total}';
  @override
  String get reset => 'Réinitialiser les réglages';
  @override
  String get background => 'Couleur du fond';
  @override
  String get natural => 'Papier';
  @override
  String get honey => 'Miel';
  @override
  String get peach => 'Pêche';
  @override
  String get rose => 'Rose';
  @override
  String get lavender => 'Lavande';
  @override
  String get sky => 'Ciel';
  @override
  String get mint => 'Menthe';
}

// Path: storage
class _Translations$storage$fr implements Translations$storage$en {
  _Translations$storage$fr._(this._root);

  final TranslationsFr _root; // ignore: unused_field

  // Translations
  @override
  String get opening => 'Ouverture de la note';
  @override
  String get openFailed => 'Impossible de lire la note. Le fichier a été conservé.';
  @override
  String get saved => 'Enregistré';
  @override
  String get saving => 'Enregistrement…';
  @override
  String get saveFailed => 'Note non enregistrée';
  @override
  String get retry => 'Réessayer';
  @override
  String get exitTitle => 'Quitter sans enregistrer ?';
  @override
  String get exitWarning => 'La note n’a pas pu être enregistrée. Si tu quittes maintenant, tes dernières modifications seront perdues.';
  @override
  String get exitAnyway => 'Quitter quand même';
  @override
  String get exitCancel => 'Revenir à la note';
}

// Path: window
class _Translations$window$fr implements Translations$window$en {
  _Translations$window$fr._(this._root);

  final TranslationsFr _root; // ignore: unused_field

  // Translations
  @override
  String get pin => 'Garder au premier plan';
  @override
  String get unpin => 'Désépingler la fenêtre';
}
