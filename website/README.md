# IngUn Media website

Static site, no build step. Vercel serves this folder. Same structure as the IngUn Explorer website.

- `release.js`: version, download URLs, sizes and the per-platform feature table. While `published` is `false`, the site says the app is in development and shows no links.
- `index.html`: Thai text. English text is in `EN` in `app.js`, matched by `data-i`.
- `app.js`: language, theme, and the app mock-ups. The mock-ups are drawn in HTML by `app()`; replace them with real screenshots when the app has them.
- `eq.js`: the equalizer visitors can try. It runs in the browser and is separate from the app's equalizer. The sample track is generated in code.
- `style.css`: layout and neutral colours follow the IngUn Explorer site; the purple is from the logo.

Before launch: set the real address in the `og:url` and `og:image` tags, and review every "กำลังพัฒนา" / "in development" text and the file type list.

Font: Anuphan, SIL Open Font License (`fonts/OFL.txt`). The MacBook Air and iMac frames are adapted from modern-devices.css (`licenses/modern-devices.txt`).

`vercel.json` sets a Content-Security-Policy. The theme script in the page's `<head>` is allowed by its hash, so a changed script needs a new hash.
