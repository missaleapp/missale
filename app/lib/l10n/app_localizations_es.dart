// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get homeOrdo =>
      'Solo las partes comunes a toda Misa, sin las lecturas ni oraciones del día';

  @override
  String get homeToday =>
      'La Misa completa de hoy: lecturas, oraciones y cantos';

  @override
  String get homeChant => 'Los cantos de la Misa, antífonas e himnos';

  @override
  String get homeOccasions =>
      'Misas sin fecha propia: de difuntos, votivas, la Misa crismal, el Común de los Santos';

  @override
  String get homeSettings => 'Opciones: idioma, tema, fuente';

  @override
  String get settings => 'Opciones';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get home => 'Inicio';

  @override
  String get massForm => 'Forma de la Misa';

  @override
  String loadError(String error) {
    return 'No se pudieron cargar los textos: $error';
  }

  @override
  String get appLanguage => 'Idioma';

  @override
  String get appLanguageNote =>
      'El idioma de los menús y de la traducción junto al latín.';

  @override
  String get showTranslation => 'Traducción';

  @override
  String get showTranslationNote =>
      'Mostrar la traducción junto al latín. Desactivada: solo el latín.';

  @override
  String get rubricsOnly => 'Solo las rúbricas';

  @override
  String get rubricsOnlyNote =>
      'Traducir solo las rúbricas, los títulos y la guía: las oraciones solo en latín.';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeClassic => 'Clásico';

  @override
  String get themeNight => 'Noche';

  @override
  String get themeOled => 'Negro (OLED)';

  @override
  String get themeEink => 'E-ink';

  @override
  String get einkNote =>
      'Negro sobre blanco, sin animaciones. Las rúbricas aparecen en cursiva en lugar de en rojo.';

  @override
  String get layout => 'Disposición';

  @override
  String get layoutAuto => 'Automática';

  @override
  String get layoutSideBySide => 'Lado a lado';

  @override
  String get layoutStacked => 'Una sobre otra';

  @override
  String get font => 'Fuente';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String get uiScale => 'Tamaño de la interfaz';

  @override
  String get uiScaleAuto => 'Automático';

  @override
  String get uiScaleNote =>
      'Los menús y títulos siguen el tamaño del texto. Aquí se ajustan además: el automático los agranda en pantallas que dibujan el texto pequeño, como algunos lectores electrónicos.';

  @override
  String get homeTodayPropers =>
      'Solo los textos propios de hoy: lecturas y oraciones';

  @override
  String get boldResponses => 'Respuestas del pueblo en negrita';

  @override
  String get boldResponsesNote =>
      'Imprimir en negrita lo que responden el acólito y el pueblo, en el latín y en la traducción.';

  @override
  String get justifyText => 'Texto justificado';

  @override
  String get justifyTextNote =>
      'Márgenes izquierdo y derecho alineados, como en un misal impreso.';

  @override
  String get compactText => 'Texto compacto';

  @override
  String get compactTextNote =>
      'Una oración repetida palabra por palabra aparece una sola vez, con su número: (3×) Dómine, non sum dignus.';

  @override
  String get propersOnly => 'Solo los textos propios del día';

  @override
  String get propersOnlyNote =>
      'Para quienes ya conocen el Ordinario: la Misa del día muestra solo lo que cambia cada día (Introito, Colecta, lecturas, Prefacio...). El Ordo Missæ sigue completo.';

  @override
  String get reading => 'Lectura';

  @override
  String get showRubrics => 'Mostrar las rúbricas';

  @override
  String get showRubricsNote =>
      'Las instrucciones al sacerdote, impresas en rojo';

  @override
  String get hideSilent => 'Ocultar las oraciones en silencio';

  @override
  String get hideSilentNote =>
      'Mostrar solo lo que se dice en voz alta. Las oraciones que el sacerdote dice en silencio (Ofertorio, Canon, antes de la Comunión) quedan reducidas a una marca, para no esperar algo que ya ocurrió.';

  @override
  String get pageMode => 'Modo página';

  @override
  String get pageModeNote =>
      'Pasar páginas en lugar de desplazarse: toque la derecha de la pantalla (o la izquierda para volver), o use los botones de volumen / de página.';

  @override
  String get guide => 'Guía para principiantes';

  @override
  String get showActions => 'Gestos de los fieles';

  @override
  String get showActionsNote =>
      'Cuándo arrodillarse, ponerse de pie o sentarse, hacer la señal de la cruz, golpearse el pecho... Las posturas siguen la costumbre común; la práctica local varía.';

  @override
  String get actionSignsNote =>
      'Dentro de las oraciones, estos signos indican los gestos del pueblo en el momento en que se hacen:';

  @override
  String get explanations => 'Explicaciones';

  @override
  String get explanationsNote => 'Qué sucede en cada parte de la Misa.';

  @override
  String get chant => 'Canto';

  @override
  String get chantMode => 'Canto en la Misa';

  @override
  String get chantOff => 'Desactivado';

  @override
  String get chantLinks => 'Enlaces';

  @override
  String get chantInline => 'Partituras en el texto';

  @override
  String get chantModeNote =>
      'Enlaces: un ♪ en cada parte cantada abre la partitura del día. Partituras en el texto: la partitura aparece antes de las palabras.';

  @override
  String get hideChantText => 'Ocultar el texto de las partes cantadas';

  @override
  String get hideChantTextNote =>
      'La partitura ya lleva las palabras en latín: no se muestran el texto que la sigue ni su traducción.';

  @override
  String get chantLibrary => 'Canto gregoriano';

  @override
  String get chantKyriale => 'Kyriale';

  @override
  String get chantCredo => 'Credo';

  @override
  String get chantRequiem => 'Misa de difuntos';

  @override
  String get chantTones => 'Tonos de la Misa';

  @override
  String get chantAntiphons => 'Antífonas marianas';

  @override
  String get chantHymns => 'Himnos y secuencias';

  @override
  String get chantPrefaces => 'Prefacios';

  @override
  String chantSource(String source) {
    return 'Fuente: $source';
  }

  @override
  String chantMode1(String mode) {
    return 'Modo $mode';
  }

  @override
  String get chantToday => 'Los cantos de hoy';

  @override
  String get chantOtherMass => 'Otra Misa';

  @override
  String get addedPrayers => 'Oraciones añadidas a esta Misa';

  @override
  String get addedJoined =>
      'Bajo una sola conclusión con la oración de la Misa';

  @override
  String get addedVotive =>
      'Una oración votiva, después de las conmemoraciones';

  @override
  String get addedNone => 'Ninguna';

  @override
  String get chantChoice => 'Cantos de la Misa';

  @override
  String get chantChoiceNote =>
      'La elección del Kyriale es una costumbre, no una rúbrica: elija lo que canta su coro. Por tradición, la Misa I es propia del Tiempo Pascual, la XVII de los domingos de Adviento y Cuaresma, la IX y la X de Nuestra Señora; la IV se canta a menudo en las fiestas de los Apóstoles.';

  @override
  String chantByRubrics(String mass) {
    return 'Como indica el Kyriale ($mass)';
  }

  @override
  String get knowledge => 'Sobre la Misa';

  @override
  String get homeKnowledge =>
      'Las formas de la Misa, las posturas de los fieles, el año litúrgico, los monaguillos, el canto';

  @override
  String get addedVotiveNotAllowed =>
      'Solo en una Misa rezada, en un día de IV clase.';

  @override
  String get about => 'Acerca de';

  @override
  String get aboutNote => 'Fuentes, licencias, versión';

  @override
  String get aboutIntro =>
      'Un misal de la Misa Tradicional en latín (Missale Romanum 1962), hecho para leerse sin conexión. Sus textos vienen de las fuentes siguientes; lo que ninguna da se tradujo para este misal.';

  @override
  String aboutVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get aboutTexts => 'Textos';

  @override
  String get aboutChant => 'Canto';

  @override
  String get aboutFonts => 'Tipos de letra';

  @override
  String get aboutDo =>
      'El latín, el calendario y la mayor parte de las traducciones';

  @override
  String get aboutLasance =>
      'Oraciones y cantos en inglés que faltan en Divinum Officium';

  @override
  String get aboutDouay => 'Lecturas en inglés que faltan en Divinum Officium';

  @override
  String get aboutScio =>
      'Lecturas en español (Nuevo Testamento) que faltan en Divinum Officium';

  @override
  String get aboutTorresAmat =>
      'Lecturas en español del Antiguo Testamento que faltan en Divinum Officium';

  @override
  String get aboutSpanishMissals =>
      'Oraciones y cantos en español que faltan en Divinum Officium, leídos de facsímiles de los libros';

  @override
  String get aboutGueranger =>
      'Oraciones y cantos en francés que faltan en Divinum Officium';

  @override
  String get aboutGlaire =>
      'Lecturas en francés que faltan en Divinum Officium';

  @override
  String get aboutAllioli => 'Lecturas en alemán';

  @override
  String get aboutGermanMissals => 'Oraciones y cantos en alemán';

  @override
  String get aboutOwn =>
      'Lo que ninguna fuente traduce, las acciones de los fieles y las explicaciones';

  @override
  String get aboutGregobase => 'Transcripciones de los cantos';

  @override
  String get aboutGregorio =>
      'El grabado de las partituras y el tipo de las notas, Greciliae';

  @override
  String get aboutFontList =>
      'Los tipos de lectura; Junicode también para ℣ ℟ ✠';

  @override
  String get publicDomain => 'Dominio público';

  @override
  String get aboutLicences => 'Licencias';

  @override
  String get aboutOwnLicence =>
      'El código de la aplicación está bajo la Licencia MIT; los textos escritos para este misal, bajo la licencia Creative Commons Atribución 4.0 (CC BY 4.0).';

  @override
  String get feedback => 'Informar de un problema o sugerir una mejora';

  @override
  String get feedbackNote =>
      'Abre un formulario; los datos de la aplicación se copian para que los pegue allí';

  @override
  String get feedbackCopied =>
      'Se copiaron los datos de la aplicación: péguelos en el formulario.';

  @override
  String feedbackByEmail(String email) {
    return 'Se copiaron los datos de la aplicación. Escriba a $email y péguelos en el mensaje.';
  }

  @override
  String feedbackNoBrowser(String url, String email) {
    return 'No se pudo abrir el navegador. Visite $url o escriba a $email y pegue los datos copiados.';
  }
}
