# IngUn Media website

Static site, no build step. Vercel serves this folder. Same structure as the IngUn Explorer website.

- `release.js`: version, download URLs, sizes and the per-platform feature table. `published: false` hides the links and says the files are being prepared.
- `index.html`: Thai text. English text is in `EN` in `app.js`, matched by `data-i`.
- `app.js`: language, theme, and the tour. Pictures are app screenshots in `img/app/`: 1280×800 from a computer, and `phone-*` from Android.
- `eq.js`: the equalizer visitors can try. It runs in the browser and is separate from the app's equalizer. The sample track is generated in code.
- `style.css`: colours are the app's tokens; the layout follows the IngUn Explorer site.
- `manual.html`, `manual.css`, `manual.js`, `manual-text.js`: the user guide at `/manual`. All words, in both languages, are in `manual-text.js`; button names there must match `lib/texts.dart`. Pictures: `img/app/` and `img/manual/`.

For a new release: change the version, links and sizes in `release.js` once the files are up. The addresses name the version. The company site needs no change.

Font: Anuphan, SIL Open Font License (`fonts/OFL.txt`). The MacBook Air and iMac frames are adapted from modern-devices.css (`licenses/modern-devices.txt`).

`vercel.json` sets a Content-Security-Policy. The theme script in the page's `<head>` is allowed by its hash, so a changed script needs a new hash.
