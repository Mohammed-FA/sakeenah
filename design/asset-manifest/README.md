# Asset inventory

## From the design kit (`helper/`)

| Asset | Used as |
|---|---|
| `design-tokens.json` | `design/design-tokens/`, app theme, dashboard styles |
| `assets/branding/app-icon*` | App icons, splash, dashboard icon |
| `assets/icon-library/neutral/*.svg` | `mobile/assets/icons`, dashboard icons |
| `assets/geometric-pattern.svg` | `mobile/assets/patterns` |
| `assets/*-header.png`, `assets/mosque-reminders.png` | **Replaced** by the photographs below, whose licence is known |
| `screens/**` | Reference only, never shipped |

`heart.svg`, `trash.svg` and `layers.svg` were drawn for this project in the style of the kit. The Arabic wordmark is drawn in code with Tajawal.

## Photographs

Found through Openverse, resized and converted to WebP. Full records are in [photos.json](photos.json). They are real photographs, not generated images.

| File in `mobile/assets/images` | Original title | Licence | Origin | Used in |
|---|---|---|---|---|
| `mosque_night.webp` | Free Sheikh Zayed Mosque night | CC0 | [source](https://www.rawpixel.com/image/5923671/photo-image-moon-public-domain-free) | home_page.dart, more_pages.dart, onboarding_page.dart, settings_pages.dart |
| `kaaba_night.webp` | Free Kaaba Mecca image | CC0 | [source](https://www.rawpixel.com/image/5922887/photo-image-background-desktop-wallpaper) | more_pages.dart, qibla_pages.dart |
| `kaaba.webp` | Islam religion kabba ceremony crowd | CC0 | [source](https://www.rawpixel.com/image/5909717/image-book-public-domain-black) | home_page.dart, more_pages.dart, onboarding_page.dart, qibla_pages.dart, widgets.dart |
| `kaaba_close.webp` | Free Kaaba image | CC0 | [source](https://www.rawpixel.com/image/5921401/free-kaaba-image-public-domain-cc0-photo) | qibla_pages.dart |
| `kaaba_door.webp` | None | CC0 | [source](https://www.rawpixel.com/image/5957954/free-public-domain-cc0-photo) | more_pages.dart |
| `makkah_sunset.webp` | None | CC0 | [source](https://www.rawpixel.com/image/5952945/free-public-domain-cc0-photo) | more_pages.dart |
| `hassan_ii.webp` | Free Hassan II Mosque Casablanca | CC0 | [source](https://www.rawpixel.com/image/5907026/photo-image-public-domain-free-building) | more_pages.dart |
| `hassan_ii_minaret.webp` | None | CC0 | [source](https://www.rawpixel.com/image/5958916/free-public-domain-cc0-photo) | more_pages.dart |
| `madinah_dusk.webp` | None | CC0 | [source](https://www.rawpixel.com/image/5952884/free-public-domain-cc0-photo) | home_page.dart, more_pages.dart, onboarding_page.dart, reminders_pages.dart |
| `madinah_dome_night.webp` | None | CC0 | [source](https://www.rawpixel.com/image/5941413/free-public-domain-cc0-photo) | more_pages.dart |
| `madinah_day.webp` | Free Al Masjid Nabawi image | CC0 | [source](https://www.rawpixel.com/image/5908998/photo-image-public-domain-free-mosque) | more_pages.dart, reminders_pages.dart |
| `madinah_sunset.webp` | The Prophet’s Mosque in Medina, Saudi Arabia at sunset, featuring a large green dome and tall minarets illuminated in golden light | CC0 | [source](https://wordpress.org/photos/photo/5146890aa2/) | home_page.dart, more_pages.dart, settings_pages.dart |
| `madinah_minaret.webp` | The grand illuminated minaret of the Prophet Mosque in Medina standing against a dark night sky. | CC0 | [source](https://wordpress.org/photos/photo/816ae8da24/) | more_pages.dart |
| `quran_stand.webp` | None | CC0 | [source](https://www.rawpixel.com/image/5943674/free-public-domain-cc0-photo) | home_page.dart, quran_page.dart |
| `quran_open.webp` | Close hand holding holy quran | CC0 | [source](https://www.rawpixel.com/image/5918580/image-public-domain-hand-free) | audio_pages.dart |
| `quran_beads.webp` | None | CC0 | [source](https://www.rawpixel.com/image/5959007/free-public-domain-cc0-photo) | adhkar_pages.dart, home_page.dart |

## Sound

| File | Origin | Licence |
|---|---|---|
| `adhan_1.mp3` | "The Adhan – Aaqib Azeez", Wikimedia Commons | CC0 |
| `adhan_2.mp3` | "Beautiful adhan.ogg", Wikimedia Commons | CC0 |
| `chime.mp3` | Synthesised for this project with ffmpeg | Own work |

Copies: `android/app/src/main/res/raw` and, cut to 29 seconds as `.caf`, `ios/Runner/Sounds`.

## Fonts

| Font | Licence |
|---|---|
| Tajawal Regular, Medium, Bold | SIL OFL 1.1 (text in `mobile/assets/fonts`) |
| Amiri Quran | SIL OFL 1.1 (text in `mobile/assets/fonts`) |

## Content

| Content | Origin | Terms |
|---|---|---|
| Quran text, Uthmani and simple | [Tanzil](https://tanzil.net) | CC BY 3.0, unaltered, with attribution in the app |
| Tafsir al-Muyassar | King Fahd Complex, through Tanzil | For non-commercial use, see Tanzil's translation terms. **Ask for permission before selling the app** |
| Adhkar | Hisn al-Muslim by Sa'id al-Qahtani, data from asellam/HisnElMuslim | Data set MIT. The book's own rights belong to its author |
| Names of Allah | aladhan.com API | Free service |
| Cities | [GeoNames](https://www.geonames.org) | CC BY 4.0, with attribution in the app |
| Recitations | [mp3quran.net](https://mp3quran.net), streamed, not shipped | Their terms |
