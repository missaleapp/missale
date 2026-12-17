// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get homeOrdo =>
      'Apenas as partes comuns a toda Missa, sem as leituras e orações do dia';

  @override
  String get homeToday =>
      'A Missa completa de hoje: leituras, orações e cantos';

  @override
  String get homeChant => 'Os cantos da Missa, antífonas e hinos';

  @override
  String get homeOccasions =>
      'Missas sem data própria: de defuntos, votivas, a Missa crismal, o Comum dos Santos';

  @override
  String get homeSettings => 'Opções: idioma, tema, fonte';

  @override
  String get settings => 'Opções';

  @override
  String get previousDay => 'Dia anterior';

  @override
  String get nextDay => 'Dia seguinte';

  @override
  String get home => 'Início';

  @override
  String get massForm => 'Forma da Missa';

  @override
  String loadError(String error) {
    return 'Não foi possível carregar os textos: $error';
  }

  @override
  String get appLanguage => 'Idioma';

  @override
  String get appLanguageNote =>
      'O idioma dos menus e da tradução ao lado do latim.';

  @override
  String get showTranslation => 'Tradução';

  @override
  String get showTranslationNote =>
      'Mostrar a tradução ao lado do latim. Desligada: só o latim.';

  @override
  String get rubricsOnly => 'Só as rubricas';

  @override
  String get rubricsOnlyNote =>
      'Traduzir apenas as rubricas, os títulos e o guia: as orações só em latim.';

  @override
  String get appearance => 'Aparência';

  @override
  String get themeClassic => 'Clássico';

  @override
  String get themeNight => 'Noite';

  @override
  String get themeOled => 'Preto (OLED)';

  @override
  String get themeEink => 'E-ink';

  @override
  String get einkNote =>
      'Preto no branco, sem animações. As rubricas aparecem em itálico em vez de vermelho.';

  @override
  String get layout => 'Disposição';

  @override
  String get layoutAuto => 'Automática';

  @override
  String get layoutSideBySide => 'Lado a lado';

  @override
  String get layoutStacked => 'Uma sobre a outra';

  @override
  String get font => 'Fonte';

  @override
  String get textSize => 'Tamanho do texto';

  @override
  String get uiScale => 'Tamanho da interface';

  @override
  String get uiScaleAuto => 'Automático';

  @override
  String get uiScaleNote =>
      'Os menus e títulos acompanham o tamanho do texto. Aqui eles se ajustam ainda mais: o automático os aumenta em telas que desenham o texto pequeno, como alguns leitores digitais.';

  @override
  String get homeTodayPropers =>
      'Só os textos próprios de hoje: leituras e orações';

  @override
  String get boldResponses => 'Respostas do povo em negrito';

  @override
  String get boldResponsesNote =>
      'Imprimir em negrito o que o acólito e o povo respondem, no latim e na tradução.';

  @override
  String get justifyText => 'Texto justificado';

  @override
  String get justifyTextNote =>
      'Margens esquerda e direita alinhadas, como num missal impresso.';

  @override
  String get compactText => 'Texto compacto';

  @override
  String get compactTextNote =>
      'Uma oração repetida palavra por palavra aparece uma só vez, com a contagem: (3×) Dómine, non sum dignus.';

  @override
  String get propersOnly => 'Só os textos próprios do dia';

  @override
  String get propersOnlyNote =>
      'Para quem já conhece o Ordinário: a Missa do dia mostra apenas o que muda a cada dia (Intróito, Coleta, leituras, Prefácio...). O Ordo Missæ continua completo.';

  @override
  String get reading => 'Leitura';

  @override
  String get showRubrics => 'Mostrar as rubricas';

  @override
  String get showRubricsNote =>
      'As instruções ao sacerdote, impressas em vermelho';

  @override
  String get hideSilent => 'Ocultar as orações em silêncio';

  @override
  String get hideSilentNote =>
      'Mostrar só o que se diz em voz alta. As orações que o sacerdote diz em silêncio (Ofertório, Cânon, antes da Comunhão) ficam reduzidas a uma marca, para que você não espere por algo que já aconteceu.';

  @override
  String get pageMode => 'Modo página';

  @override
  String get pageModeNote =>
      'Virar páginas em vez de rolar: toque à direita da tela (ou à esquerda para voltar), ou use os botões de volume / de página.';

  @override
  String get guide => 'Guia para quem começa';

  @override
  String get showActions => 'Gestos dos fiéis';

  @override
  String get showActionsNote =>
      'Quando ajoelhar, ficar de pé ou sentar, fazer o sinal da cruz, bater no peito... As posturas seguem o costume comum; a prática local varia.';

  @override
  String get actionSignsNote =>
      'Dentro das orações, estes sinais indicam os gestos do povo no momento em que se fazem:';

  @override
  String get explanations => 'Explicações';

  @override
  String get explanationsNote => 'O que acontece em cada parte da Missa.';

  @override
  String get chant => 'Canto';

  @override
  String get chantMode => 'Canto na Missa';

  @override
  String get chantOff => 'Desligado';

  @override
  String get chantLinks => 'Ligações';

  @override
  String get chantInline => 'Partituras no texto';

  @override
  String get chantModeNote =>
      'Ligações: um ♪ em cada parte cantada abre a partitura do dia. Partituras no texto: a partitura aparece antes das palavras.';

  @override
  String get hideChantText => 'Ocultar o texto das partes cantadas';

  @override
  String get hideChantTextNote =>
      'A partitura já traz as palavras em latim: o texto depois dela e a sua tradução não são mostrados.';

  @override
  String get chantLibrary => 'Canto gregoriano';

  @override
  String get chantKyriale => 'Kyriale';

  @override
  String get chantCredo => 'Credo';

  @override
  String get chantRequiem => 'Missa dos defuntos';

  @override
  String get chantTones => 'Tons da Missa';

  @override
  String get chantAntiphons => 'Antífonas marianas';

  @override
  String get chantHymns => 'Hinos e sequências';

  @override
  String get chantPrefaces => 'Prefácios';

  @override
  String chantSource(String source) {
    return 'Fonte: $source';
  }

  @override
  String chantMode1(String mode) {
    return 'Modo $mode';
  }

  @override
  String get chantToday => 'Os cantos de hoje';

  @override
  String get chantOtherMass => 'Outra Missa';

  @override
  String get addedPrayers => 'Orações acrescentadas a esta Missa';

  @override
  String get addedJoined => 'Sob uma só conclusão com a oração da Missa';

  @override
  String get addedVotive => 'Uma oração votiva, depois das comemorações';

  @override
  String get addedNone => 'Nenhuma';

  @override
  String get chantChoice => 'Cantos da Missa';

  @override
  String get chantChoiceNote =>
      'A escolha do Kyriale é um costume, não uma rubrica: escolha o que o seu coro canta. Por tradição, a Missa I é própria do Tempo Pascal, a XVII dos domingos do Advento e da Quaresma, a IX e a X de Nossa Senhora; a IV canta-se muitas vezes nas festas dos Apóstolos.';

  @override
  String chantByRubrics(String mass) {
    return 'Como indica o Kyriale ($mass)';
  }

  @override
  String get knowledge => 'Sobre a Missa';

  @override
  String get homeKnowledge =>
      'As formas da Missa, as posturas dos fiéis, o ano litúrgico, os acólitos, o canto';

  @override
  String get addedVotiveNotAllowed =>
      'Só numa Missa rezada, num dia de IV classe.';

  @override
  String get about => 'Sobre';

  @override
  String get aboutNote => 'Fontes, licenças, versão';

  @override
  String get aboutIntro =>
      'Um missal da Missa Tradicional em latim (Missale Romanum 1962), feito para ser lido sem internet. Seus textos vêm das fontes abaixo; o que nenhuma delas traz foi traduzido para este missal.';

  @override
  String aboutVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get aboutTexts => 'Textos';

  @override
  String get aboutChant => 'Canto';

  @override
  String get aboutFonts => 'Fontes tipográficas';

  @override
  String get aboutDo => 'O latim, o calendário e a maior parte das traduções';

  @override
  String get aboutLasance =>
      'Orações e cantos em inglês que faltam ao Divinum Officium';

  @override
  String get aboutDouay => 'Leituras em inglês que faltam ao Divinum Officium';

  @override
  String get aboutScio =>
      'Leituras em espanhol (Novo Testamento) que faltam ao Divinum Officium';

  @override
  String get aboutTorresAmat =>
      'Leituras em espanhol do Antigo Testamento que faltam ao Divinum Officium';

  @override
  String get aboutSpanishMissals =>
      'Orações e cantos em espanhol que faltam ao Divinum Officium, lidos de digitalizações dos livros';

  @override
  String get aboutGueranger =>
      'Orações e cantos em francês que faltam ao Divinum Officium';

  @override
  String get aboutGlaire =>
      'Leituras em francês que faltam ao Divinum Officium';

  @override
  String get aboutAllioli => 'Leituras em alemão';

  @override
  String get aboutGermanMissals => 'Orações e cantos em alemão';

  @override
  String get aboutOwn =>
      'O que nenhuma fonte traduz, as ações dos fiéis e as explicações';

  @override
  String get aboutGregobase => 'Transcrições dos cantos';

  @override
  String get aboutGregorio =>
      'A gravação das partituras e a fonte das notas, Greciliae';

  @override
  String get aboutFontList =>
      'As fontes de leitura; a Junicode também para ℣ ℟ ✠';

  @override
  String get publicDomain => 'Domínio público';

  @override
  String get aboutLicences => 'Licenças';

  @override
  String get aboutOwnLicence =>
      'O código do aplicativo está sob a Licença MIT; os textos escritos para este missal, sob a licença Creative Commons Atribuição 4.0 (CC BY 4.0).';

  @override
  String get feedback => 'Relatar um problema ou sugerir uma melhoria';

  @override
  String get feedbackNote =>
      'Abre um formulário; os dados do app são copiados para você colá-los lá';

  @override
  String get feedbackCopied =>
      'Os dados do app foram copiados: cole-os no formulário.';

  @override
  String feedbackByEmail(String email) {
    return 'Os dados do app foram copiados. Escreva para $email e cole-os na mensagem.';
  }

  @override
  String feedbackNoBrowser(String url, String email) {
    return 'Não foi possível abrir o navegador. Acesse $url ou escreva para $email e cole os dados copiados.';
  }
}
