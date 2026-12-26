# cho-house

The website for Cho House Farmstay. It is a set of short plain HTML pages in `docs/`, served by GitHub Pages, with no build step.

- **Words:** each page has its own folder, such as `docs/stay/index.html`. The home page is `docs/index.html`.
- **Menu and footer links:** these are repeated in every page, so change them in all eight files.
- **Photos:** put the file in `docs/assets/img/`, then change the matching `src` on the page. The pictures in `docs/assets/drawings/` are stand-ins until there are photos.
- **Style:** `docs/assets/tokens.css` is a copy of `design_system/tokens.css`. Layout is in `docs/assets/site.css`.

To see it on your computer, run `python3 -m http.server --directory docs` and open http://localhost:8000.

To publish: Settings → Pages → Deploy from a branch → `main`, `/docs`. The address is https://kaldan007.github.io/cho-house/.
