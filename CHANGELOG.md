# Changelog

## [Unreleased]

### 2026-12-31 — sqlite3 3.9.5

- `sqlite3` 3.9.5 with the hub's web build, and the hub at its develop of 31 December.

## [1.8.0] - 2026-12-29

### 2026-12-29 — The loading message and the cookie notice speak French

- A French visitor read both in English. They come from ANTfrastructure's shared web scripts, which know French now.
- The German cookie notice says "du" now, no longer "Sie".

### 2026-12-29 — A release is built once

- `release.yml` with `candidate=true` builds the site on `develop`, shows it on the dev domain and keeps the files. `main`
  then uploads exactly these files instead of building again ([how](docs/ci.md#the-release)).
- A candidate also publishes the docs site.

### 2026-12-27 — The same badges as every repository

- The badges follow the hub's one set: the same names in the same order in every repository, and the rest behind
  `All workflows`. A badge turns red only for a run on the default branch.

### The Android and the Linux app are built every night
- `nightly.yml` builds both in release mode when `develop` moved, and a failed build turns the nightly verdict red. Until
  now nothing built the APK, and only the frame-time run built the Linux app, in profile mode.
- Nothing is uploaded or released, and the APK has a debug key. The README says now which targets are checked: nothing
  builds the Windows and iOS apps.

### The site starts in your language
- The site opened in German for everyone. Now it starts in the first of your browser's languages that it has: German,
  English or French. Without one of them it stays German.
- The tab's title and the page's language attribute follow. The title is German or English, so a French visitor gets the
  English one. Until the site has started, both are German.

### Less of its own code, the same pages
- The licence text of the fallback fonts comes from ANThology. The licences page still lists it, and a test now starts the
  site and looks for every notice that no package brings along.
- The quotes, books, films and games are ANThology's `CsvCollectionPage` now. One file describes the four lists, where
  thirteen files each repeated a part of it. A new test holds their texts, columns, widths, order and review links.
- The frame-time run, its driver and the test for square corners are ANThology's, with the same steps as before.
- The first screen of every main page is now tested for tap targets, labels and contrast, in the light and the dark theme.
  ANThology measures a text's contrast with its own colour. It also fixes the two faults this found: the button for another
  quote was too small to tap, and three colours of code in the light AI post were too pale.
- The documentation button on a project card takes 48 px taps; it took 40.
- The layout test saw nine pages only while they were still loading, except in its first case. Now every case sees the
  whole page.
- The layout test shows the lists in `dummy_assets/data/`. So a pull request and the deploy check the same lists, and an
  edit of a real list cannot stop a deploy.
- ANThology reads the settings, the posts and the profile, as it does for OmniAccelerANT. The site names only its reviews.
- The three posts that OmniAccelerANT shows too stand once, in ANThology. The archive they offer comes from there, and its
  line says "your own projects" now, not "you own projects".
- Opening a web address, the search by words and the load that may be repeated are ANThology's helpers.
- The tests of ANThology's own classes run in ANThology only. The tests here are about this site.

### One script builds the site
- `scripts/build-web.sh` is the whole web build: the pinned `sqlite3.wasm`, the release build in an empty `build/web`, the
  fallback fonts, the smaller fonts and the file versions. CI, `build-in-container.sh` and the nginx test all run it.
- The local container build had no fallback fonts, no smaller fonts and no file versions, and the nginx test had no file
  versions. So a local test did not see what is deployed.
- `build-in-container.sh` takes the image's Flutter, as CI does. `FLUTTER_VERSION` still installs another one first. The
  script also starts on a Windows host with WSL containers, which refused its `--platform` flag.
- A suite in `scripts/tests/` compares the steps of every path. The push hook and the lint workflow run it.

### The Android build asks for what the image ships
- `android/build.gradle.kts` pinned an NDK that the family image no longer has, and a plugin with a CMake build asked for a
  CMake it never had. No CI lane builds the APK, so nothing noticed. The versions come from ANTfrastructure's
  `image-sdk.gradle` now, as in OmniAccelerANT, so they move with the image.

### Two copies less under `.github/`
- `.github/actionlint.yaml` and `.github/FUNDING.yml` are gone. The hub's lint gate brings the runner labels, and the
  account's `.github` repository the sponsor link.

### The pins check on develop always finishes
- `submodule-pins.yml` stopped its running check at the next push, `develop` included, so a commit there could stay without
  a verdict. Only a branch or a pull request replaces its older run now.

### The lint gates have one place for their switches
- `quality-report.toml` holds them in its `[lint-gates]` table. CI, the push hook and a run by hand read them there.
- The badge file names only the CodeQL row. The hub knows the labels of its own workflows.

### The site wears the kataglyphis-theme
- The site has the look of my slides: the brand's own colours, square parts and large titles, from ANThology's
  `kataglyphisTheme`. Pictures, the ant field, the drawing pad and the bars are square too, and a test keeps it that way.
- The empty part of the digit and language bars shows on a light page.
- The start screen's button and the cookie notice are square too, with ANTfrastructure's shared sheets. `sqlite3` moves to
  3.9.4 with them.

### The picture test checks the posts the site lists
- The nightly deploy failed on two old copies of posts that WebDAV still holds and the site no longer shows. The test
  that looks for every picture and film reads the posts from `blog_settings.json` now.

### The K3 post is about AI on RISC-V
- The post about the SpacemiT K3 has a new title and starts with all key measurements of both jobs: computer vision and a
  language model as an agent. The camera is one chapter now, not the topic.
- Two photos show the real board, its webcam and its box, and the preview picture shows the board too.
- The post shows power in watts, no longer energy in joules, and the wait for the model's first word.
- A new chapter shows what the chip's AI cores could reach, with SpacemiT's own results. It explains SpacemiT's new
  plugin for ONNX Runtime and shows how much faster it makes my detector, with a new CSV file. The slides have the same new start.
- The post thanks ArtCraft, whose video editor FilmCraft I use for my videos about the board.
- Two short films show the cat camera and the language model at work. A still picture with a play button stands in the
  post; the film loads and plays in the page only after a press, silent at first, and it comes from this site.
- The photo of the two cats has a calm dark background.

### Two complete benchmarks in the K3 post
- The K3 post shows computer vision and a language model as an agent, both measured on my board. Speed, energy and right
  answers are compared, and real screenshots show the agent at work.
- The data of both benchmarks is there as five CSV files, below the slides. A test checks that their rows have equal
  columns.

### The command palette is shared with OmniAccelerANT
- The commands both apps have come from ANThology now. The palette also finds the cookie, accessibility and copyright
  pages.

## [1.7.0] - 2026-12-23

### The generated localizations follow Flutter 3.50.2
- `lib/l10n/app_localizations.dart` is the file Flutter 3.50.2 writes, and ANThology's pin moves to the commit with
  its own. Before, `flutter pub get` on the next CI image changed both tracked files, and the image's acceptance
  refuses a consumer that changes its own sources.

### Skills lead to their projects
- A skill on the about-me page opens a card with up to three of my projects that use it. The card shows each project's
  picture, name and description, and a click opens it on GitHub. It opens under a resting mouse, on a tap and from the
  keyboard. An arrow marks the skills that have projects.
- `collect_engineering_stats.py` finds the projects on every deploy, by their code and their GitHub topics. The
  Kataglyphis profile lists what GitHub cannot tell, such as NumPy. Archived projects count as references too.

### Power in the K3 post
- The K3 post shows what the board draws at the wall. On the AI cores one detection takes less than half the energy. A
  screenshot shows the smart plug, without its name.
- The post quotes 7-Zip with all cores too, not only with one thread, and it names the board.

### The start screen is the family's
- While the site loads, a small sky compass turns: the polarised sky a desert ant steers by, as on the home page. It and
  the cookie notice follow the browser's light or dark scheme. The notice is a card in the corner, no longer a bar.
- Both come from ANTfrastructure's shared web parts, their colours from DocumANTation's brand sheet, so the page's own
  style block and its two greens are gone.
- The posts on the home page are ANThology's `BlogEntries` and the page "About me" its `AboutMeLayout`, which the
  Kataglyphis Inference Engine shows too. The setting `landingPageAlignment` is gone, for it placed nothing any more.
- The start screen stays until the first page is drawn, so no white page flashes in between.

## [1.6.0] - 2026-12-22

### A post about the SpacemiT K3
- The blog lists "A cat camera on RISC-V" first. Its text, pictures and slides are in
  `assets/documents/blog/spacemitK3/`, the first post with a directory of its own.
- The post compares the K3 and a Raspberry Pi 5 with equal threads and with the best setting of each. It also shows what
  the K3's AI cores can do.
- Git treats PDFs as binary files, and a test checks that every PDF the site offers is one.

### The hub versions the web build
- `build/web` gets its file hashes from ANTfrastructure's `version-web-build.py`; the copy in `scripts/` is gone. The
  hub's tool carries the same `.htaccess` rules, `NOTICES` included, and the pin moves to the commit that has them.

### The pin suite's Pester follows the hub

- `submodule-pins.yml` no longer passes `pester-version: '6.2.0'`. The hub's reusable workflow now reads
  `PESTER_VERSION` from the pinned ANTfrastructure's `versions.env` (6.3.0 at this pin), so the pin suite runs under
  the same Pester as the hub's own lanes.

### The nightly build
- The nightly and release builds read the hub's mutation count through the hub's own loader again. They had failed at that step since the hub split its mutation manifest into one file per target, and a test now runs the script on every pull request.

### A finer look on laptops and phones
- The site uses ANThology's `editorialTheme`, still seeded by the chosen colour: flat surfaces with hairline
  outlines, tighter headings, one corner radius, buttons at least 44 px high, slim scrollbars and fading page changes.
- On a phone the bottom bar shows only the selected page's label, so no label breaks over two lines.
- The start page's hero glows softly in the theme's colours and fades in; on a tablet its name is smaller and the sky
  sits centred. The blog's entries keep to the width of the other pages.
- The language and digit bars run on a faint track; images, the colony and the drawing pad share the rounder corners.
- Every page fades in and rises a little when it is opened from the navigation, and keeps its state and scroll position;
  the name on the start page runs from the text colour into the theme's colour. Neither moves when the system asks for
  less motion.
- With a mouse, the blog's and the lead project's images grow slightly under the pointer.
- The blog's entries are cards that lift under a mouse; section headings carry a short bar in the theme's colour. On
  "Under the hood" the numbers count up and the language bars grow in, once.
- Faster: the start page's search trail paints on its own layer, so the hero is not repainted for its four seconds;
  entrances fade a cached picture instead of repainting the page; blog and project images are decoded at the size they
  are drawn.
- The theme, the motion widgets, the cards, the headings and the image helper live in ANThology, for every app.
- New on the projects page: "More repositories" shows every public repository that is not featured, as cards that open
  it on GitHub, the biggest first, with chips to narrow them down by main language and a live count. One, two or three
  cards to a row by the width; each works with a mouse, a keyboard and a screen reader.
- Each repository card carries GitHub's thin language bar: its three largest languages in their colours, the rest grey.
- A repository card whose project has a docs site links it with its own Documentation button; the card still opens
  the code.
- "Under the hood" gives each repository the same thin language bar as the projects page's cards.
- "Under the hood" draws its language bars in the same GitHub colours. A colour too close to the page, such as
  PowerShell's navy on the dark theme, moves toward the text colour until it stands out.
- On a phone a project's logo sits above its text, so the text gets the whole width.
- On "Under the hood" each repository's name looks like the link it is: in the theme's colour, with an external-link mark,
  and announced as a link to screen readers.
- A long page offers a button back to its top once you are more than a screen down (ANThology's `BackToTop`).
- Every blog post shows how far down you are in a thin bar under the title bar (ANThology's `ReadingProgress`).
- The blog overview shows each post as a card with its picture, title and date, newest first or A–Z, instead of a table.
- The ant colony runs at 1×, 2× or 4× speed by a switch; it still draws the field once a frame.
- On a touch screen the digit pad draws strokes that go down, such as a "1". The page's scrolling used to take any
  vertical finger movement over the pad, so nothing was drawn; a finger that lands on the pad now draws.
- The digit pad has an Undo button (or Ctrl+Z, ⌘Z on a Mac) that takes back the last stroke, and the net reads what is left.
- If the books, films, games or quotes list cannot be read, the page says so in a sentence on an error notice instead of
  showing only the raw error.
- The command palette (Ctrl K) finds every repository by name, main languages or words of its description, and opens
  it on GitHub.
- The start page's blog entries show a reading time beside their date: the post's prose at 200 words a minute, code
  blocks and markup left out.
- On "Über mich" the e-mail address can be selected and copied with one click, for browsers without a mail program
  behind "Schreib mir" (ANThology a19dca3).
- The 404 page offers "Seite durchsuchen" beside the way to the start page; it opens the palette (ANThology 3f5f3f9).
- The palette switches the theme (type "dark", "hell", "clair") and the language (type "English", "Deutsch",
  "Français"); each other language is listed under its own name.
- Typing in the palette filters the list again; every keystroke threw in the browser before, as ANThology's palette
  had no overlay above the app's navigator (ANThology 66f99db).
- An idle start page no longer draws frames on a laptop: the animated blog thumbnail just below the screen used to keep
  13 frames a second going unseen; it now plays only while in view (ANThology's `OnScreenTickers`).
- Resizing the window or turning a phone no longer replays a theme animation that rebuilt every page on each frame, and pictures stay up while they are decoded at the new size (ANThology #42).
- The projects page has a search field above the language chips: every word must appear in a repository's name, description or languages, and it works together with the chip.
- The web build's app-declared Roboto now shares ANThology's identical file, so a first visit fetches Regular once: 68 KB less. The subset fonts keep their original timestamp, which makes the two files equal.
- The built .htaccess compresses NOTICES (1.4 MB on the licences page, about 100 KB gzipped), main.dart.mjs and the app's .json, .md, .csv and .txt assets, and has browsers ask again for NOTICES on every visit.
- Under the hood's language tooltips give sizes in the page's language: "4,7 MB", not "4.66M B".
- The quotes page features a quote of the day above its table, the same for every visitor that day, with buttons for another one and to copy it (ANThology's `FeaturedQuote`).
- The web build cuts the engine's emoji font slices down to the emoji the site uses, where the Python has brotli to write WOFF2; until the CI image ships it (ANTfrastructure CON359), the slices stay whole and the build says so.
- The skills on the about-me page have a search field: a matching heading keeps its group, otherwise only matching skills stay (ANThology #53).
- The quotes, books, films and games lists have a search field: every word typed must appear in the row (ANThology #52).
- With reduced motion set in the system, animated pictures hold their first frame (ANThology #51): the blog overview idles at 0 instead of 21 frames a second in Chrome.
- Each blog post opens with its date, reading time and a button that copies its address (ANThology #50); the reading-time code moved to ANThology, and the home cards use the same line.
- In the dark theme, the 404 page's picture is dimmed, so its white ground no longer glares (ANThology #49).
- A mistyped address offers the page it probably meant on the 404 page, such as "Meintest du /colony?" for `/colonie` (ANThology #48).
- Each repository card on the projects page copies its clone command, `git clone --recurse-submodules …`, from a button beside its name.
- The home page's blog pictures load when the reader scrolls near them (`LoadWhenNear`), not with the page: the first visit without scrolling drops from 9846 to 9088 KB.
- The first visit no longer downloads Roboto's two italic faces (144 KB): Flutter slants Roboto itself (ANThology #47).
- The digit page has a game: it asks for a digit, and a drawing the net reads as that digit at 60 % or more scores; skip, next and end buttons, the score counted. An example on the pad never scores, nor what is drawn over it. On a phone at large text the bar wraps.
- The footer's "external links" heading wraps on a narrow phone at large text, and the layout test now scrolls every page to its end (ANThology #46).
- About me's skill lists say "Andere Frameworks und Bibliotheken" and "Databases" (the profile repository's #9).
- The command palette (Ctrl K) opens each document directly: both CVs and both theses, with their size as the detail.
- Code blocks in blog posts have a copy button in their top right corner (ANThology #45).
- The documents page starts each row with the file type's icon, through ANThology's `FileTile` (#44); phones and the home page's narrow file box stay without.
- "Mit Mauern beginnen" (L) starts the colony anew with two walls between the nest and the food, each open at one end, so the ants have to find the way round.
- "Duft verfliegt" sets how fast the colony's scent fades (fast, normal, slowly): fast, trails never form; slowly, old ones lead ants astray. The running colony takes the new rate at once, and a restart keeps it.
- "Spuren" (T) hides the colony's scent trails, so only ground, walls, food and ants show; the legend drops the trail entries while they are off.
- The colony has an eraser (E) that rubs out walls where it is dragged or tapped.
- On the colony and digit pages, ? or the keyboard button (on screens 600 px wide and up) opens a sheet listing the page's shortcuts. The home page's key cap is now a shared `KeyCap` widget.
- "Bild speichern" saves the colony field as it stands as a PNG, at twice the screen's resolution, through ANThology's new `FileActions.saveBytes` (#43). S does the same.
- Beside the colony's food count, a sparkline of food brought home per 50 steps shows the colony learning: the rate climbs as trails form. It has a tooltip and a screen-reader label with the latest value.
- A legend under the colony field names its colours: nest, food, ants with and without food, both trails and walls. The field's screen-reader label mentions walls.
- The colony field takes walls too: with Wand picked, a drag draws one, and the ants find their way around it. Walls hold no scent, block the ants' sight and leave the nest open; only in wall mode does a drag on the field stop the page from scrolling. `StrokeCapture` moved to `lib/Widgets/` for the digit pad and the colony to share.
- More keys: on the colony page W switches between food and wall and 1, 2 or 4 pick the speed, each named in its button's tooltip; on the digit page Delete or Backspace clears the pad, and its Undo and Clear buttons name their keys (⌘Z on Apple devices). The same rules as before keep them away from focused buttons and text fields.
- On the colony page, Space runs or pauses the colony and R starts it again, unless a button or text field has the keys; the two buttons name their key.
- The ant colony can be 200, 600 or 1500 ants strong; picking a size starts a fresh colony of it.
- The ant colony waits while its field is scrolled out of view, as on a phone reading the text below it, and goes on
  when it comes back: about 48 frames a second less.
- The build shrinks the Roboto files to the characters the site can show, from 990 KB to 411 KB: Latin with its
  extensions, Greek, punctuation, arrows and maths, plus every character of the bundled text and lib/.
  `scripts/subset-web-fonts.py` stops the build if a character in use would go missing. The engine loads all six
  before the first frame.
- The engineering numbers are read and parsed once for the whole app instead of once per page, and the projects page
  and "Under the hood" open with them at once instead of a spinner when they are already read.
- On a Mac or an iPad the start page's palette hint reads ⌘ K instead of Ctrl K.
- The site starts in the device's light or dark mode, as the loading screen before it already did, instead of always
  dark; the switch in the rail or the app bar still changes it.
- About 0.5 MB less to download on a first visit: Font Awesome's solid and regular fonts (405 KB and 85 KB) shipped
  whole because the site used no icon from them, and Flutter only cuts down a family it uses. The check status and the
  repository cards now use one icon of each, which leaves 1.5 KB and 1.8 KB.

### Hooks by absolute path
- `AGENTS.md` sets `core.hooksPath` by absolute path, `"$(git rev-parse --show-toplevel)/…"`: the hub's lint gates warn that a relative one runs no hook in a linked worktree.

### CI on the family's three tiers
- A pull request runs `web.yml`'s fast check: the Dart checks, one WASM build and its smoke test, with no deploy.
- `nightly.yml` runs the full `web.yml` on `develop` once a night when it moved: the dev-domain deploys, the frame
  timings and the docs site move there from every `develop` push. A push to `main` still deploys and releases.
- `codeql.yml` runs CodeQL weekly and on `main`. Every push and pull request gate runs only for `main` and `develop`, one
  run per ref.

## [1.5.0] - 2026-12-16

### Versions and releases
- A push to `main` is a release: `release.yml` checks, deploys the site and its docs, then tags `v<version>`, by the
  [family's versioning rule](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/versioning.md). The README
  shows the newest release in its Release row.

### 2026-12-15 (the docs site looks like its family)
- The hub's markdown builder makes the docs site (`builder: markdown`, `api: dartdoc`). The README is the start page, its
  documentation table the cards and the sidebar, and the API reference sits under `api/`.
- The `dart-doc` phase of `ci-container-steps.sh` is gone. A guide moves from `guide-<name>.html` to `docs/<name>.html`.

### 2026-12-15 (one look on every page)
- About me, Data, Documents, the tables, the text pages and the 404 page now look like the newer pages: title on the
  left, quiet lines instead of thick borders, one green. The perfect day is a bar per activity, the skills are tags.
- On a phone, tables become lists, so nothing is cut off, and the navigation's labels fit on one line.
- On a desktop the footer takes two lines instead of five.
- Every project with a live demo shows a large screenshot of it.

### 2026-12-15 (shared parts come from ANThology)
- The command palette, the profile reader and the frame of the four newest pages now live in ANThology, where
  OmniAccelerANT can use them too. The page titles are headings for screen readers.

### 2026-12-15 (the first screen in the Kataglyphis colours)
- The cookie button's white text had a contrast of 1.4 on light green; it now has 6.5. The loading screen, the phone's
  browser bar and the installed app's start screen take the theme's colours too, instead of mint and blue.

### 2026-12-15 (2.4 MB less to load)
- The web build keeps only the icons the app uses: the four icon fonts shrink from 2.5 MB to 15 KB. The built
  `.htaccess` also compresses the remaining fonts.

### 2026-12-15 (found and shared under the right name)
- Search results and link previews say "Jonas Heinle" instead of the repository's name, with a German description and a
  1200x630 picture of the home page. `robots.txt` and `sitemap.xml` are new.

### 2026-12-15 (returning visitors get the new site)
- Browsers kept `flutter_bootstrap.js` and `main.dart.wasm` for a year, though every build reuses the names.
  `scripts/version-web-build.py` now puts each file's hash into its address. The browser asks for everything else again on
  every visit.

### 2026-12-15 (the sky disc at night)
- The bars on the home page's sky disc stay readable at night in the light theme. Sky and bars now dim by different
  amounts, and a test holds their contrast above 4.5 from day to night in both themes.

### 2026-12-15 (sqlite3 3.9.3)
- The hub pin now fetches the 3.9.3 build of `sqlite3.wasm`. `pubspec.yaml` and the lock follow, because the deploy
  fails when they differ.

### 2026-12-15 (polish for the new pages)
- The colony's scent drains at the walls as it does elsewhere, so ants no longer gather along the edges (none of 600
  after 1500 steps in three seeds, against up to 285 before); a test holds it.
- The neurons page puts the answer right under the pad on narrow screens, offers "Draw an example" for keyboard and
  screen-reader users, and announces each reading as a live region.

### 2026-12-15 (projects)
- A new page, `/projects`, in the navigation and the palette: the featured projects from the Kataglyphis profile,
  OmniAccelerANT first with a screenshot and a button to its live web app, each with its description, languages,
  checks and links to docs and source. BeschleunigerBallett's WebGPU renderer gets a live button too. `scripts/collect_engineering_stats.py` fetches the images and the docs links.
- The palette now lists "Under the hood", the neurons and the colony too; their entries had not landed.

### 2026-12-15 (the profile comes from Kataglyphis)
- The owner's name, email, quotation, photo, links and skills come from the Kataglyphis repository, now a
  submodule at `third_party/Kataglyphis`; `lib/profile.dart` maps its `profile/profile.json` onto ANThology's
  user settings. `assets/settings/user_settings/` and its skills files are gone.

### 2026-12-14 (an ant colony)
- A new page, `/colony`, linked under the home page's title and in the palette: 600 ants find food by scent alone,
  drawn as trails in the theme's colours. A tap puts down food. Without scent the same colony brings home a
  fifth as much; a closing paragraph explains why Cataglyphis, the site's namesake, navigates by sky instead.

### 2026-12-14 (neurons you can touch)
- A new page, `/neurons`, linked under the home page's title and in the palette: draw a digit and a 784-64-10 net
  reads it in plain Dart, showing what it sees, its 64 hidden activations and every digit's probability.
- `scripts/train_digit_model.py` trains it on MNIST with numpy (97.2 % of the test digits, int8 weights of 51 KB) and
  writes a fixture the Dart test compares against. The MNIST notice is on the licences page.

### 2026-12-14 (under the hood)
- A new page, "Under the hood", in the navigation and the palette: the public repositories, the hub's mutations
  and test suites, the CI checks green on each default branch, and the languages as ranked bars. The numbers come
  from `scripts/collect_engineering_stats.py`, which `web.yml` runs before each build; imported copies of upstream
  projects (the onnxruntime mirrors) are left out.

### 2026-12-14 (the real sun and a command palette)
- The sky compass starts with the sun where it stands now (NOAA's solar position, the place guessed from the
  time zone, no location asked for); a slider runs the day, and below the horizon the sky turns to night.
- Ctrl+K or Cmd+K opens a command palette over every page: the pages, the blog entries and the profiles,
  searchable in the current language. The hero offers it as a button. It comes in through ANThology's new
  `overlayBuilder` (Kataglyphis/ANThology#20).

### 2026-12-14 (back to the Kataglyphis style)
- The site uses the Kataglyphis theme and layout again, as it must: the own theme, the Bricolage Grotesque font,
  its licence and the colour overrides in `web/index.html` are gone. The home page keeps the sky compass and the
  trail, now in the theme's colours (primary container, secondary container, primary), in light and dark.

### 2026-12-14 (the sky-compass home page)
- A new home page replaces ANThology's landing page: the name in Bricolage Grotesque, a fisheye of the
  sky's polarization pattern as a fragment shader whose sun follows the pointer, and the path an ant
  integrates home drawn once on load (skipped under reduced motion). The blog's entries follow as rows.
- Its own light and dark theme through ANThology's new `themeBuilder`: zenith blue, sun white, trail gold;
  the loading screen and the cookie notice take the same colours.
- `go_router` moves from the dev to the runtime dependencies; the home page navigates with it.

### 2026-12-05 (AGENTS.md held to the family template)
- `AGENTS.md` § 5 names every workflow and the app; the hub's `agents-drift` gate is on in `web.yml`,
  `lint-gates.yml` and `scripts/run-lint-gates.sh`, reading the guide list from `quality-report.toml`.
  `BACKLOG.md` joins the family layout, and the README links it and the changelog.

### 2026-11-28 (the pin suite runs under Pester 6.2.0)
- `submodule-pins.yml` passes `pester-version: '6.2.0'`, the hub's `:latest` copy, instead of 3.4.0: the hub's
  `run-pester-suite` runs Pester 5 and later since hub 4b8353a00, and the pin suite asserts with `throw`.

### 2026-11-28 (multi-threaded skwasm again, on Flutter 3.50.1)
- `web/flutter_bootstrap.js` drops `forceSingleThreadedSkwasm`: the image's Flutter is 3.50.1, whose skwasm worker
  locks no longer throw `Cannot read properties of undefined (reading 'postMessage')` (flutter/flutter#196127). The
  develop live check on both dev domains logs a `flaky:` line if it comes back (hub CON150).

### 2026-11-28 (sqlite3 3.8.0, and the wasm is fetched, not tracked)
- The hub pin 5f8bc07ae fetches the 3.8.0 build of `web/sqlite3.wasm`, and its web-artefacts check holds the
  lock to the same release, so the deploy failed on the tracked 3.7.1 copy. `pubspec.yaml`'s floor is `^3.8.0`
  and the lock moves that one entry, as OmniAccelerANT did. The wasm is untracked now (owner decision):
  `ci-container-steps.sh` fetches it before the Dart checks and both web builds, as do `build-in-container.sh`
  and `run-nginx-integration-test.sh`. Its `large-files.allow` row goes with it. Run
  `bash scripts/setup-sqlite3-wasm.sh` once before `flutter run -d chrome`.

### 2026-11-27 (the Linux runner loads libgcc_s before Flutter's unwinder)
- `linux/CMakeLists.txt` calls the hub's `kataglyphis_flutter_unwinder_first` before it links `flutter`. Flutter
  3.50's `libflutter_linux_gtk.so` exports LLVM libunwind's `_Unwind_*`, so the first C++ exception in the Linux app
  would abort it; `libgcc_s.so.1` now leads the runner's NEEDED list (hub failure-modes.md, "A Flutter 3.50 Linux
  app aborts at its first C++ exception"). The hub pin moves to 5f8bc07ae, which carries the module. No CI lane
  builds the Linux desktop app, so the hub's `check-flutter-unwinder-order.sh` is not wired in yet.

### 2026-11-24 (AGENTS.md matches the tree)
- `AGENTS.md` says `develop` runs the live-site check on both dev domains, as `web.yml` has done since 2026-11-20; it
  said develop had no check. § 5 says the `flutter` and `dart` commands need Flutter on PATH and shows how to run a
  phase in the family image instead, and the MANDATORY box names the two E2E tests the block already required before a
  commit. No code changed.

### 2026-11-20 (single-threaded skwasm)
- `web/flutter_bootstrap.js` sets `forceSingleThreadedSkwasm: true`: the site is cross-origin isolated, so skwasm
  rendered with web workers, and one of them threw `Cannot read properties of undefined (reading 'postMessage')`
  (`canvaskit/skwasm.js:33`) on about half of the cold loads in the live check (hub CON150). Flutter's own workaround
  until the family's Flutter reaches 3.50.1, which fixes multi-threaded skwasm (flutter/flutter#196127).

### 2026-11-20 (the dev domains get the live-site check)
- `web.yml` runs `check-live-site.py` after each develop upload too: the WASM domain before the CanvasKit build replaces
  `build/web`, then the dev domain. Their URLs come from the `DEV_WASM_SITE_URL` and `DEV_SITE_URL` secrets (hub CON148).

- Ship the app's own MIT licence in every build and list it on the licences page; pin
  ANThology, whose shell now lists the Roboto font's Apache-2.0 text.

- Reuse ANTfrastructure's Flutter gate for Android launcher manifest and resource validation.

- Search local and direct-submodule Bash/PowerShell helpers before adding behavior here;
  extend their shared owner for functionality used by other consumers.
- Pin ANTfrastructure's shared Bash/PowerShell reuse scanner so CI reports
  consumer-to-hub overlap candidates.
- Pin ANTfrastructure to the Renovate driver that updates both direct submodules to their
  remote default branches and initializes missing checkouts on apply, including WSL over
  Windows Git checkouts.
- Verify the Renovate wrapper and shared config in CI without applying updates.
- Add shared CI size, complexity, duplication and Ruff/ty reports, with a manual Python
  refactor preview. Generated local reports stay in ignored `logs/`.
- Keep the selected route and page state when language, theme or layout changes.
- Use ANThology's native open/save dialogs and shared file-action error feedback.
- Reuse ANThology's dev-only layout and navigation contracts, including actual control taps.
- Remove the unused `provider` and `mockito` dependencies.
