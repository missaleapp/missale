# Missale Romanum (1962)

An offline missal for the Traditional Latin Mass, following the 1962 Missal and its 1960 rubrics,
for Android phones and e-ink readers. Everything is inside the app: it needs no internet connection,
asks for no permissions and collects nothing.

## What it has

- **Today's Mass**, chosen by the 1962 calendar: the Ordinary with the day's Propers, its
  commemorations, Gloria, Credo, Preface and dismissal, for every day of any year.
- **Latin with a translation beside it**, sentence by sentence: English, Portuguese, Spanish, French
  or German (or Latin alone).
- **The Mass in its three forms**: Low, Solemn and Requiem; Holy Week's ceremonies, Candlemas, Ash
  Wednesday; Masses for the dead, the votive Masses, the Nuptial Mass and the Commons of the Saints.
- **For newcomers**: the people's actions (stand, kneel, sign of the cross) in the text, short
  explanations of each part, and the priest's silent prayers, which can be hidden.
- **Gregorian chant**: the Kyriale, the Credos, the Mass tones, the Marian antiphons and hymns, in
  the Vatican edition's notation; the day's chants linked from the Mass or shown in place.
- **For e-readers**: a page mode turned by taps or the hardware page buttons, a black-and-white
  theme without animations; also classic, night and OLED themes, five reading fonts and text sizes.
- A home-screen widget with the day's Mass.

## Repository

| Path | What |
|---|---|
| `app/` | The Flutter app (`package:missale`) |
| `tools/` | The Dart data pipeline: imports Divinum Officium's texts and calendar, fills what it lacks from public-domain missals and Bibles, engraves the chant |
| `data/SOURCES.md` | Where every text, score and font comes from, and its licence |
| `docs/` | Checks of the texts against other sources, the to-do list, the privacy policy |
| `CLAUDE.md` | Design decisions and conventions for working on the code |

## Building

Requires Flutter (Dart 3.13 or later) and the Android SDK.

```sh
cd app && flutter run                      # on a device or emulator
cd app && flutter analyze && flutter test
cd tools && dart test
```

The generated texts and scores are committed (`app/assets/`), so building the app needs nothing
else. Regenerating them needs a checkout of
[Divinum Officium](https://github.com/DivinumOfficium/divinum-officium) and the other sources; the
commands are in `CLAUDE.md`.

## Sources

The Latin, the calendar and most translations come from
[Divinum Officium](https://github.com/DivinumOfficium/divinum-officium) (MIT). What it lacks comes
from public-domain hand missals and Bibles (Lasance's New Roman Missal, Schott 1894, the
Douay-Rheims, Allioli, Scío) or was translated for this missal; the chant from
[GregoBase](https://gregobase.selapa.net) (CC0), engraved with Gregorio. Every source and its terms:
`data/SOURCES.md`.

## License

The code is under the [MIT License](LICENSE). The texts written for this missal
(its own translations, the people's actions and explanations) are under
[Creative Commons Attribution 4.0](LICENSE-TEXTS). Texts, scores and fonts taken
from others keep their own licenses, listed in `data/SOURCES.md`.

Privacy: the app collects no data ([privacy policy](docs/privacy-policy.html)).
