<div align="center">
  <a href="https://jonasheinle.de">
    <img src="https://raw.githubusercontent.com/Kataglyphis/jotrockenmitlocken/develop/images/logo.svg" alt="A curly-haired ant, talking" width="200" />
  </a>

  <h1>jotrockenmitlocken</h1>

  <h4>My personal blog as a responsive Flutter/Dart web app, every post in plain Markdown.</h4>
</div>

<!-- readme-badges:start -->
<table align="center">
<tr><td align="right"><b>Build</b></td><td><a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/web.yml"><img alt="Web" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/web.yml?branch=develop&amp;label=Web&amp;style=flat-square"></a></td></tr>
<tr><td align="right"><b>Release</b></td><td><a href="https://github.com/Kataglyphis/jotrockenmitlocken/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/Kataglyphis/jotrockenmitlocken?label=Latest%20release&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/release.yml"><img alt="Release" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/release.yml?branch=main&amp;label=Release&amp;style=flat-square"></a></td></tr>
<tr><td align="right"><b>Quality</b></td><td><a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/lint-gates.yml"><img alt="Lint gates" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/lint-gates.yml?branch=develop&amp;label=Lint%20gates&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/submodule-pins.yml"><img alt="Submodule pins" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/submodule-pins.yml?branch=develop&amp;label=Submodule%20pins&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/code-quality-report.yml"><img alt="Code quality" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/code-quality-report.yml?branch=develop&amp;label=Code%20quality&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/python-static.yml"><img alt="Python static" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/python-static.yml?branch=develop&amp;label=Python%20static&amp;style=flat-square"></a></td></tr>
<tr><td align="right"><b>Security</b></td><td><a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/security-audit.yml"><img alt="Security audit" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/security-audit.yml?branch=develop&amp;label=Security%20audit&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/codeql.yml"><img alt="CodeQL" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/codeql.yml?branch=main&amp;label=CodeQL&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/github-code-scanning/codeql"><img alt="CodeQL" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/github-code-scanning/codeql?label=CodeQL&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/renovate-entrypoint.yml"><img alt="Renovate" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/renovate-entrypoint.yml?branch=develop&amp;label=Renovate&amp;style=flat-square"></a></td></tr>
<tr><td align="right"><b>Tools</b></td><td><a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/nightly.yml"><img alt="Nightly" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/nightly.yml?branch=develop&amp;label=Nightly&amp;style=flat-square"></a> <a href="https://github.com/Kataglyphis/jotrockenmitlocken/actions/workflows/python-refactor.yml"><img alt="Refactor preview" src="https://img.shields.io/github/actions/workflow/status/Kataglyphis/jotrockenmitlocken/python-refactor.yml?branch=develop&amp;label=Refactor%20preview&amp;style=flat-square"></a></td></tr>
<tr><td align="right"><b>Community</b></td><td><a href="https://github.com/Kataglyphis/jotrockenmitlocken"><img alt="Top language" src="https://img.shields.io/github/languages/top/Kataglyphis/jotrockenmitlocken?style=flat-square"></a> <a href="https://www.youtube.com/channel/UC3LZiH4sZzzaVBCUV8knYeg"><img alt="YouTube" src="https://img.shields.io/badge/YouTube-Kataglyphis-FF0000?logo=youtube&amp;logoColor=white&amp;style=flat-square"></a> <a href="https://twitter.com/Cataglyphis_"><img alt="X" src="https://img.shields.io/badge/X-@Cataglyphis__-000000?logo=x&amp;logoColor=white&amp;style=flat-square"></a> <a href="https://www.paypal.com/donate/?hosted_button_id=BX9AVVES2P9LN"><img alt="Donate" src="https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&amp;logoColor=white&amp;style=flat-square"></a></td></tr>
</table>
<!-- readme-badges:end -->

[**Docs site**](https://holdmydocs.jonasheinle.de)

The Flutter app behind [jonasheinle.de](https://jonasheinle.de/): blog posts, book and film
reviews, data tables and downloadable documents. A post is a Markdown file and a page is a JSON
entry, so new content needs no code. The content is private and fetched from WebDAV at build
time. The code is open source; its reusable widgets live in
[ANThology](https://github.com/Kataglyphis/ANThology). Only the website is released.
The Linux and Android apps are built every night. The Windows and iOS apps are not checked.

## Highlights

- **Posts without code:** Markdown files, pages configured in JSON; book and film reviews are posts too.
- **Rendering:** Markdown pages, `.csv` data as tables.
- **Downloads:** CV, thesis and other files to open or save.
- **Three languages:** de, en, fr.
- **Retained pages:** language, theme and window-size changes keep the selected page and its state.
- **Private content, open code:** content arrives through [WebDavClient](https://github.com/Kataglyphis/WebDavClient).

## Quick start

```bash
git clone --recurse-submodules --branch develop https://github.com/Kataglyphis/jotrockenmitlocken.git
cd jotrockenmitlocken
flutter run -d web-server --profile --web-port 8080 --web-hostname 0.0.0.0
```

A local run shows only the sample blog that ships with ANThology. Prerequisites and the
local run: [docs/getting-started.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/docs/getting-started.md).

## Documentation

| Topic | Read |
| --- | --- |
| The API | [holdmydocs.jonasheinle.de](https://holdmydocs.jonasheinle.de) |
| Run it locally, app icons, literature | [getting-started.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/docs/getting-started.md) |
| Quality reports, Ruff, ty | [quality tooling](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/code-quality-tooling.md) |
| Posts: layout, blog posts, books, locales | [publishing-posts.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/docs/publishing-posts.md) |
| Pages, routing, the web shell, storage | [architecture.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/docs/architecture.md) |
| Workflows, the deploy and its checks | [ci.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/docs/ci.md) |
| Rules and commands for agents and contributors | [AGENTS.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/AGENTS.md) |
| Known work | [BACKLOG.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/BACKLOG.md) |
| Changes | [CHANGELOG.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/CHANGELOG.md) |

## Contributing and contact

jotrockenmitlocken is one of the [Kataglyphis repositories](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/repository-family.md),
which share one way to contribute and one contact. Licence: MIT, see [LICENSE](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/LICENSE).
