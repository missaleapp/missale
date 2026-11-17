/// Translations assembled by hand from the two OCR readings of Lasance's
/// missal (the 1945 scan, and HathiTrust's OCR of the 1942 edition), where
/// neither could be matched or used as it stands: the Latin the scan read
/// too damaged to find, a large initial lost in both, a line lost in one.
/// `bin/missal_readings.dart` shows both readings of each, with DO's
/// Latin. Each is the book's own wording; where the two editions differ,
/// the 1945 one, unless it is damaged.
///
/// Keyed by DO's file and section; the text fills every section whose
/// Latin is the same. A block of several prayers (a Saint's and a
/// commemoration) has one text per prayer, in order, and a chant one per
/// line of DO's Latin. Conclusions and rubrics come from DO's layout.
library;

const missalTexts = <String, Map<String, List<String>>>{
  'en': {
    // The Common of two Popes and Martyrs, as the book prints it for Sts.
    // Soter and Caius, and Cletus and Marcellinus.
    'Commune/C3bp [Oratio]': [
      'Eternal Shepherd, do Thou look favorably upon Thy flock, which we '
          'beseech Thee to guard and keep for evermore through the blessed '
          'N. and N., Thy Martyrs and Supreme Pontiffs, whom Thou didst '
          'choose to be the chief shepherds of the whole Church.',
    ],
    'Commune/C5a [Oratio]': [
      'O God, Who didst give blessed N. to be a minister of everlasting '
          'salvation unto Thy people, grant, we beseech Thee, that, as we '
          'have had him for our teacher on earth, we may deserve to have him '
          'as our intercessor in heaven.',
    ],
    'Commune/C6a-1 [Oratio]': [
      'Graciously hear us, O God, our Saviour, that, as we rejoice in the '
          'festival of blessed N., Thy virgin, so we may be taught by the '
          'spirit of pious devotion.',
    ],
    'Sancti/12-13r [Oratio]': [
      'Graciously hear us, O God, our Saviour, that, as we rejoice on the '
          'festivity of blessed N., so we may be taught by its spirit of '
          'pious devotion.',
    ],
    'Sancti/07-14 [Secreta]': [
      'May the annual festival of blessed N., Thy confessor and pontiff, we '
          'beseech Thee, O Lord, render us acceptable to Thy loving-kindness, '
          'that through these offices of pious atonement a blessed reward '
          'may attend him and he may win for us the gifts of Thy grace.',
    ],
    'Sancti/07-23cc [Oratio]': [
      'Grant, we beseech Thee, O almighty God, that the august solemnity of '
          'Thy blessed confessor and pontiff, N., may increase our devotion '
          'and promote our salvation.',
    ],
    'Sancti/07-23cc [Secreta]': [
      'May Thy saints, we beseech Thee, O Lord, everywhere make us joyful, '
          'that, while we venerate their merits, we may experience their '
          'patronage.',
    ],
    'Tempora/093-6 [GradualeL3]': [
      'Return, O Lord, a little, and be entreated in favor of Thy servants.',
      'Lord, Thou hast been our refuge, from generation to generation.',
    ],
    'Sancti/05-11r [Oratio]': [
      'O God, Who dost gladden us with the annual solemnity of Thine '
          'apostles, Philip and James, grant, we beseech Thee, that we may '
          'learn from the examples of those in whose merits we rejoice.',
    ],
    // The octave of Christmas.
    'Sancti/12-26 [Secreta]': [
      'Receive our gifts, O Lord, for the commemoration of Thy saints, '
          'that, as suffering hath made them glorious, so devotion may render '
          'us blameless.',
    ],
    'Sancti/12-26 [Postcommunio]': [
      'May the mysteries we have received aid us, O Lord; and by the '
          'intercession of blessed Stephen, Thy martyr, may they confirm us '
          'in Thine everlasting protection.',
    ],
    'Sancti/12-28r [Oratio]': [
      'O God, Whose praise the martyred innocents did this day proclaim, '
          'not by speaking, but by dying, do to death in us all the malice of '
          'sinfulness, that our lives may also proclaim Thy faith, which our '
          'tongues profess.',
    ],
    'Sancti/12-28r [Postcommunio]': [
      'May the votive gifts, O Lord, of which we have partaken, through the '
          'intercession of the Saints gain for us help, both for this life '
          'and life eternal.',
    ],
    'Sancti/06-28r [Postcommunio]': [
      'Keep from all adversity, O Lord, by the apostolic intercessions, '
          'those whom Thou hast filled with heavenly nourishment.',
    ],
    // A Saint's prayer and the commemoration of St. Peter or St. Paul.
    'Sancti/01-25r [Oratio]': [
      'O God, Who hast taught the whole world by the preaching of blessed '
          'Paul, Thy apostle, we beseech Thee, grant us, who this day '
          'celebrate his conversion, that we may advance toward Thee by '
          'following his example.',
      'O God, Who, committing to blessed Peter, Thine apostle, the keys of '
          'the heavenly kingdom, didst bestow on him the pontifical function '
          'of binding and loosing, grant that, by the help of his '
          'intercession, we may be delivered from the bonds of our sins.',
    ],
    'Sancti/02-22 [Secreta]': [
      'We beseech Thee, O Lord, that the prayer of the blessed apostle Peter '
          'may commend the sacrifices and supplications of Thy Church, so '
          'that the celebration we hold for his glory may profit for our '
          'pardon.',
      'Sanctify, O Lord, the offerings of Thy people by the prayer of Thine '
          'apostle Paul, that those things which are pleasing to Thee by '
          'Thine own institution may become the more pleasing by the favor '
          'of his intercession.',
    ],
    'Sancti/06-30 [Oratio]': [
      'O God, Who by the preaching of the blessed apostle Paul didst teach '
          'the multitude of the gentiles, grant us, we pray Thee, that, '
          'honoring his commemoration, we may experience the benefit of his '
          'patronal influence with Thee.',
      'O God, Who, in conferring upon blessed Peter, Thine apostle, the keys '
          'of the heavenly kingdom, didst commit to him the priestly power of '
          'binding and loosing, grant that, by the help of his intercession, '
          'we may be delivered from the bonds of our sin.',
    ],
    'Sancti/06-30 [Postcommunio]': [
      'Having partaken of Thy sacraments, O Lord, we implore Thee, that what '
          'we have celebrated in honor of blessed Paul, Thine apostle, may, by '
          'his intercession, avail us as a healing remedy.',
      'Let the gift we offer bring us joy, O Lord, that, as we declare Thee '
          'wonderful in Thine apostle Peter, so through him we may share the '
          'generosity of Thy forgiveness.',
    ],

    // Chants the scan's layout broke (a verse on the next page, or printed
    // in another Mass), each verse as the book prints it there
    // (2026-10-24; both readings in `bin/missal_readings.dart`).
    // Holy Name: the Paschal Alleluia, "Greater Alleluia" in the book.
    'Tempora/Nat2-0 [GradualeP]': [
      'Alleluia, alleluia.',
      'My mouth shall speak the praise of the Lord: and let all flesh bless '
          'His holy name for ever. Alleluia.',
      'I will extol Thee, O God, my King, and I will bless Thy holy name, '
          'Jesus, for ever; yes, for ever and ever. Alleluia.',
    ],
    'Tempora/Nat2-0 [Tractus]': [
      'O Lord, God of hosts, convert us; and show Thy face, and we shall be '
          'saved; let Thy voice sound in my ears. For Thy voice is sweet, and '
          'Thy face exceedingly beautiful.',
      'Thy name, O Jesus, is oil poured out, therefore the maidens have '
          'loved Thee.',
    ],
    // St Gabriel: the Gradual of St Michael, its Alleluia verse from the
    // Guardian Angels' Tract.
    'Sancti/03-24 [Graduale]': [
      'Bless the Lord all ye His angels: you that are mighty in strength, '
          'that do His will.',
      'O my soul, bless thou the Lord: and all that is within me praise His '
          'holy name.',
      'Alleluia, alleluia.',
      'Bless the Lord, all ye His hosts: you ministers of His who do His '
          'will. Alleluia.',
    ],
    'Sancti/04-23pl [Communio]': [
      'I am the good shepherd: and I know My sheep, and Mine know Me, '
          'alleluia, alleluia.',
    ],
    // St Robert Bellarmine.
    'Sancti/05-13 [Graduale]': [
      'Behold a great priest, who in his days pleased God.',
      'There was not any found like to him, who kept the law of the Most '
          'High. Alleluia, alleluia.',
      'They that instruct many to justice, as stars for all eternity. '
          'Alleluia.',
    ],
    'Sancti/05-13 [Tractus]': [
      'It is good to give praise to the Lord, and to sing to Thy name, O '
          'Most High.',
      'To show forth Thy mercy in the morning, and Thy truth in the night.',
      'For Thou hast given me, O Lord, a delight in Thy doings, and in the '
          'works of Thy hands I shall rejoice.',
    ],
    // DO's Latin has no "Dómine" in the second verse, the book's has.
    'Sancti/06-12o [Graduale]': [
      'Revenge, O Lord, the blood of Thy saints, which hath been shed.',
      'They have given the dead bodies of Thy servants to be meat for the '
          'fowls of the air: the flesh of Thy saints to the beasts of the '
          'earth.',
      'Alleluia, alleluia.',
      'The bodies of the saints are buried in peace: and their names live '
          'unto generation and generation. Alleluia.',
    ],
    'Sancti/06-24 [GradualeP]': [
      'Alleluia, alleluia.',
      'Thou, child, shalt be called the Prophet of the Highest; thou shalt '
          'go before the Lord to prepare His ways. Alleluia.',
      'The just shall spring as the lily: and shall flourish for ever before '
          'the Lord. Alleluia.',
    ],
    // From the Introit of Sts Cyriacus and Companions (Ps 33).
    'Sancti/07-13pl [Tractus]': [
      'Taste and see that the Lord is sweet: blessed is the man that hopeth '
          'in Him.',
      'Fear the Lord, all ye His saints: for there is no want to them that '
          'fear Him.',
      'The rich have wanted and have suffered hunger: but they that seek the '
          'Lord shall not be deprived of any good.',
    ],
    // The Introit "Loquebar"; John 15:16 "Posui vos" is not in the book
    // (it has "Ego vos elegi"): the Douay-Rheims, as missalTextSources says.
    'Sancti/07-15pl [Graduale]': [
      'I spoke of Thy testimonies before kings, and I was not ashamed.',
      'I meditated also on Thy commandments, which I loved exceedingly. '
          'Alleluia, alleluia.',
      'I have appointed you, that you should go, and should bring forth '
          'fruit; and your fruit should remain. Alleluia.',
    ],
    // From the Introit "Dispersit".
    'Sancti/07-20 [GradualeP]': [
      'Alleluia, alleluia.',
      'Blessed is the man that feareth the Lord: he delighteth exceedingly '
          'in His commandments. Alleluia.',
      // DO's Latin has this reference as a verse.
      'Ibid., 9, 3',
      'He hath distributed, he hath given to the poor: his justice remaineth '
          'forever and ever. Alleluia.',
    ],
    'Sancti/08-02 [GradualeP]': [
      'Alleluia, alleluia.',
      'Behold how good and how pleasant it is for brethren to dwell together '
          'in unity: like the precious ointment on the head, that ran down '
          'upon the beard, the beard of Aaron. Alleluia.',
      'I have appointed you, that you should go, and should bring forth '
          'fruit; and your fruit should remain. Alleluia.',
    ],
    // From the Tract of the Immaculate Conception (Ps 86).
    'Sancti/08-26pl [Introitus]': [
      'The foundations thereof are in the holy mountains: the Lord loveth the '
          'gates of Sion above all the tabernacles of Jacob.',
      'Glorious things are said of thee, O city of God.',
      'The foundations thereof are in the holy mountains: the Lord loveth the '
          'gates of Sion above all the tabernacles of Jacob.',
    ],
    // St Peter Claver.
    'Sancti/09-09n [Graduale]': [
      'He shall deliver the poor from the mighty, and the needy that had no '
          'helper; He shall spare the poor and needy, and save the souls of '
          'the poor.',
      'From usuries and iniquity He shall redeem their souls: and their '
          'names shall be honorable before Him. Alleluia, alleluia.',
      'Arise, O Lord God, let Thy hand be exalted, forget not the poor: unto '
          'Thee is the poor man left: Thou wilt be a helper to the orphan. '
          'Alleluia.',
    ],
    'Sancti/09-09n [Tractus]': [
      'He shall deliver the poor from the mighty, and the needy that had no '
          'helper; He shall spare the poor and needy, and save the souls of '
          'the poor.',
      'From usuries and iniquity He shall redeem their souls: and their '
          'names shall be honorable before Him.',
      'The Lord hath sent me to heal the contrite of heart and to preach a '
          'release to the captives.',
      'To the weak I became weak, that I might gain the weak.',
      'I became all things to all men, that I might save all.',
    ],
    'Sancti/10-21pl [Graduale]': [
      'Behold a great priest, who in his days pleased God.',
      'There was not any found like to him, who kept the law of the Most '
          'High. Alleluia, alleluia.',
      'Thou art a priest forever according to the order of Melchisedech. '
          'Alleluia.',
    ],
    'Commune/Propaganda [GradualeP]': [
      'Alleluia, alleluia.',
      'O sing joyfully unto God, all the earth, serve ye the Lord with '
          'gladness: come into His presence with exceeding joy. Alleluia.',
      'Know ye, that the Lord He is God: He made us, and not we ourselves. '
          'Alleluia.',
    ],
    // Ps 44 as the book prints it (the Queenship's Introit verse), then the
    // Tract "Gaude, Maria Virgo" as it prints it for the Queenship.
    'Commune/C10b [Tractus]': [
      'Thou art beautiful above the sons of men: grace is poured abroad in '
          'Thy lips.',
      'My heart hath uttered a good word, I speak my works to the king: my '
          'tongue is the pen of a scrivener, that writeth swiftly.',
      'Tract',
      'Rejoice, O Virgin Mary, for alone thou hast put an end to all '
          'heresies.',
      'Thou that didst believe the words of the archangel Gabriel.',
      'Still a virgin, thou didst bring forth God and man, and after '
          'childbirth thou didst remain an inviolate virgin.',
      'Mother of God, intercede for us.',
    ],
  },
};

/// The source a text is shown with, when not only the missal's: a verse
/// the book does not print, taken from the Bible it follows.
const missalTextSources = <String, Map<String, String>>{
  'en': {
    'Sancti/07-15pl [Graduale]':
        'New Roman Missal (Lasance, 1945); John 15:16 from the Douay-Rheims Bible (1899)',
    'Sancti/08-02 [GradualeP]':
        'New Roman Missal (Lasance, 1945); John 15:16 from the Douay-Rheims Bible (1899)',
  },
};

/// DO's rubrics between the prayers of a block, in each translation.
const missalTextRubrics = <String, Map<String, String>>{
  'en': {
    'Pro S. Petro': 'For St. Peter',
    'Pro S. Paulo': 'For St. Paul',
    'Tractus': 'Tract',
  },
};
