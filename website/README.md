# IngUn Media website

Static site, no build step. Vercel serves this folder. Same structure as the IngUn Explorer website.

- `release.js`: version, download URLs, sizes and the per-platform feature table. While `published` is `false`, the site says the files are being prepared and shows no links.
- `index.html`: Thai text. English text is in `EN` in `app.js`, matched by `data-i`.
- `app.js`: language, theme, and the tour. Desktop pictures are app screenshots in `img/app/`. The phone screens are mock-ups drawn in HTML by `app()`; replace them when there are Android screenshots.
- `eq.js`: the equalizer visitors can try. It runs in the browser and is separate from the app's equalizer. The sample track is generated in code.
- `style.css`: colours are the app's tokens; the layout follows the IngUn Explorer site.
- `manual.html`, `manual.css`, `manual.js`, `manual-text.js`: the user guide at `/manual`. All words, in both languages, are in `manual-text.js`; button names there must match `lib/texts.dart`. Parts marked `data-soon` hide once `release.js` says `published`. Pictures: `img/app/` and `img/manual/`.

Before launch: fill in `release.js`, and review the texts about preparing and testing (`f0b`, `d2`) and the phone mock-up captions.

Font: Anuphan, SIL Open Font License (`fonts/OFL.txt`). The MacBook Air and iMac frames are adapted from modern-devices.css (`licenses/modern-devices.txt`).

`vercel.json` sets a Content-Security-Policy. The theme script in the page's `<head>` is allowed by its hash, so a changed script needs a new hash.
