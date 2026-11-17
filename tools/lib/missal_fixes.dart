/// Corrections to the scanned missals' translations, by language: each a
/// wrong text as the scan reads it, and what the book prints. Only OCR
/// errors, never the book's own wording (but for a plain misprint, marked
/// below, set right as the Bible the book follows reads): each was read in a second OCR of
/// the same book (HathiTrust's Lasance), or in another missal (the Saint
/// Andrew Daily Missal) where the Latin leaves no doubt. Found with
/// `bin/check_missal.dart` (`docs/checks/lasance-check.md`).
///
/// A correction applies wherever its text occurs (with a leading "^", only
/// at the start of a text), as one text serves many
/// Masses; the importer warns when one no longer occurs.
library;

import 'missal_fill.dart';

const missalFixes = <String, List<(String, String)>>{
  'en': [
    // Found on revising every text the app takes from the scan (2026-10):
    // lost large initials ("T", "I" printed apart), both OCRs agreeing on
    // the rest; debris; a heading run into the text.
    ('He Lord saw two brothers', 'The Lord saw two brothers'),
    // The Nuptial Mass and the Requiem of burial (2026-11), as the second
    // OCR reads them: a lost initial, a stray mark, a capital.
    ("make them bless 'Thee", 'make them bless Thee'),
    (
      'Pe Beseech Thee, almighty God,in Thy great goodness',
      'We beseech Thee, almighty God, in Thy great goodness',
    ),
    (
      'God, Whose property is ever to have mercy and to spare, we humbly',
      'O God, Whose property is ever to have mercy and to spare, we humbly',
    ),
    ('possess everlasting Joys.', 'possess everlasting joys.'),
    // The Mass for the defence of the Church (2026-11): debris after stops.
    (
      'before the face of the wind. , Alleluia, alleluia.',
      'before the face of the wind. Alleluia, alleluia.',
    ),
    ('come to save us. Alleluia. " ^ .', 'come to save us. Alleluia.'),
    (
      'He Lord hath satisfied the empty soul: such',
      'The Lord hath satisfied the empty soul: such',
    ),
    (
      'Am grieved in my exercise: and am troubled at the 1. voice',
      'I am grieved in my exercise: and am troubled at the voice',
    ),
    ('29, 12, 13, 15, 16 Because i delivered', 'Because I delivered'),
    ('make strong that which was Weak.', 'make strong that which was weak.'),
    ('V. Ecciua. 44, 15. Let tbe people', 'V. Ecclus. 44, 15. Let the people'),
    (
      'Greater Alleluia, alleluia. V. Blessed is the man that heareth',
      'Alleluia, alleluia. V. Blessed is the man that heareth',
    ),
    ('sin-offering ‘Thou didst', 'sin-offering Thou didst'),
    ('the glory of ‘the Lord among', 'the glory of the Lord among'),
    // A misprint of the book itself (both OCRs read it), corrected as the
    // Douay-Rheims it follows reads (Heb 10:5, "a body thou hast fitted").
    ('but a body Thou has fitted', 'but a body Thou hast fitted'),
    // Lost or misread large initials.
    ('oME, O Lord, and show Thy face', 'Come, O Lord, and show Thy face'),
    (
      'a high throne I saw @ man sitting',
      'Upon a high throne I saw a man sitting',
    ),
    (
      'IvE ear, O Lord, to our supplications',
      'Give ear, O Lord, to our supplications',
    ),
    (
      'ost merciful God, Who, among other',
      'Most merciful God, Who, among other',
    ),
    (
      'ay the offering made by a consecrated',
      'May the offering made by a consecrated',
    ),
    ('ay the Victim of love', 'May the Victim of love'),
    ('Gop, Who sufferest no one', 'O God, Who sufferest no one'),
    (
      'we beseech Thee, O almighty and merciful God, that the souls of our',
      'Grant, we beseech Thee, O almighty and merciful God, that the souls of our',
    ),
    (
      'we beseech Thee, O almighty God, that we, who venerate the birthday',
      'Grant, we beseech Thee, O almighty God, that we, who venerate the birthday',
    ),
    (
      'beseech Thee, O almighty God, that blessed N., Thine apostle, for whose',
      'We beseech Thee, O almighty God, that blessed N., Thine apostle, for whose',
    ),
    ('. cop, Who year by year', 'O God, Who year by year'),
    (
      'op be merciful unto us, and bless us',
      'God be merciful unto us, and bless us',
    ),
    (
      'Hy saints, O Lord, shall bless Thee',
      'Thy saints, O Lord, shall bless Thee',
    ),
    ('We Pleased, We beseech Thee', 'Be pleased, we beseech Thee'),
    (
      'r APPEASED, O Lord, with the gifts',
      'Be appeased, O Lord, with the gifts',
    ),
    (
      'We Appeased, O Lord, with the gifts',
      'Be appeased, O Lord, with the gifts',
    ),
    ('Lled With so great offerings', 'Filled with so great offerings'),
    (
      "we beseech 'Thee, O Lord, with the coming of Thine only-begotten Son",
      'Gladden, we beseech Thee, O Lord, with the coming of Thine only-begotten Son',
    ),
    (
      'we beseech Thee, O almighty God, that we, who have known the fortitude',
      'Grant, we beseech Thee, O almighty God, that we, who have known the fortitude',
    ),
    // Misread words.
    (
      'JV. The enemy shall have no advantage',
      'V. The enemy shall have no advantage',
    ),
    (
      'Letabitur, | Alleluia, alleluia. V. Ps. 88, 6.',
      'Alleluia, alleluia. V. Ps. 88, 6.',
    ),
    ('Thou has set on his head & crown', 'Thou hast set on his head a crown'),
    ('Thy holy inartyrs', 'Thy holy martyrs'),
    ('Thou are a priest forever', 'Thou art a priest forever'),
    ('Thy merey', 'Thy mercy'),
    ("blessed Peter,'T'hine apostle", 'blessed Peter, Thine apostle'),
    (
      'intercession of blessed, N., Thy martyr',
      'intercession of blessed N., Thy martyr',
    ),
    (
      'Ffering to Thee, O Lord, these sacred mysteries in, reverence',
      'Offering to Thee, O Lord, these sacred mysteries in reverence',
    ),
    // "^": only at the start ("ow down" is also in "bow down").
    (
      '^ow down your heads to God. ',
      'Let us pray. Bow down your heads to God. ',
    ),
    (
      '^Let us ow down your heads to God. ',
      'Let us pray. Bow down your heads to God. ',
    ),
    ('I have hated ail wicked Ways', 'I have hated all wicked ways'),
    ('I speak my words to the king', 'I speak my works to the king'),
    ('sacrament has left us', 'sacrament hast left us'),
    ('Lord, Thou has prevented him', 'Lord, Thou hast prevented him'),
    (
      'Sing joyfully to God, al! the earth',
      'Sing joyfully to God, all the earth',
    ),
    ('Son, wny hast Thou', 'Son, why hast Thou'),
    ('Rejoice, O Virgin Mary, &lone', 'Rejoice, O Virgin Mary, for alone'),
    ('Alle- ]uia.', 'Alleluia.'),
    ('hath satisüed the empty soul', 'hath satisfied the empty soul'),
    ('Prov. 31, to 20.', 'Prov. 31, 20.'),
    ('The Lord Joved him', 'The Lord loved him'),
    (
      'with joyfulness, Dg their cary sheaves. t',
      'with joyfulness, carrying their sheaves.',
    ),
    ('being tast bound', 'being fast bound'),
    ('lendest & kindly ear', 'lendest a kindly ear'),
    ('granted | our desires', 'granted our desires'),
    ('benefactors, forc whom', 'benefactors, for whom'),
    ('Peter Ohrysologus', 'Peter Chrysologus'),
    ('as & teacher of holy living', 'as a teacher of holy living'),
    ('merciful io us', 'merciful to us'),
  ],
};

/// [entries] with [fixes] applied to their translations; [unused] gets
/// each fix that found nothing.
List<MissalEntry> applyMissalFixes(
  List<MissalEntry> entries,
  List<(String, String)> fixes,
  List<String> unused,
) {
  final used = <int>{};
  final out = [
    for (final e in entries)
      () {
        var t = e.translation;
        for (var k = 0; k < fixes.length; k++) {
          final (from, to) = fixes[k];
          // "^text": only where a translation starts with it.
          if (from.startsWith('^')) {
            if (t.startsWith(from.substring(1))) {
              t = to + t.substring(from.length - 1);
              used.add(k);
            }
          } else if (t.contains(from)) {
            t = t.replaceAll(from, to);
            used.add(k);
          }
        }
        return identical(t, e.translation)
            ? e
            : MissalEntry(e.heading, e.latin, t, ocr: e.ocr);
      }(),
  ];
  for (var k = 0; k < fixes.length; k++) {
    if (!used.contains(k)) unused.add(fixes[k].$1);
  }
  return out;
}
