# Getting started

How to run jotrockenmitlocken locally and regenerate its icons. Every build and test command, with
where it runs: [AGENTS.md § 5](../AGENTS.md#5-build-run-test). How the content is laid out and
published: [publishing-posts.md](publishing-posts.md).

## Prerequisites

Flutter ([online documentation](https://flutter.dev/docs)). CI takes Flutter from the family Linux
image, not from a local install ([ci.md](ci.md#the-web-workflow)).

## Run the web server locally for debugging

```bash
git clone --recurse-submodules --branch develop https://github.com/Kataglyphis/jotrockenmitlocken.git
cd jotrockenmitlocken
bash scripts/setup-sqlite3-wasm.sh
flutter run -d web-server --profile --web-port 8080 --web-hostname 0.0.0.0
```

> **Note**: a local run shows only the sample blog that ships with the ANThology package; the
> book/film/... critics and data tables stay empty. Their source content .md files are my
> intellectual property and visible only to me. The Flutter/Dart source code is **open source**.

CI pulls that content off WebDAV before it builds. With the four WebDAV credentials, the same sync
runs in the family image:

```bash
WEBDAV_HOSTNAME=... WEBDAV_USERNAME=... WEBDAV_PASSWORD=... WEBDAV_REMOTE_BASE_PATH=... \
  docker run --rm -e WEBDAV_HOSTNAME -e WEBDAV_USERNAME -e WEBDAV_PASSWORD -e WEBDAV_REMOTE_BASE_PATH \
  -v "$PWD:/workspace" -w /workspace ghcr.io/kataglyphis/kataglyphis_beschleuniger:latest \
  bash scripts/sync-webdav-content.sh
```

How the pages, routing and file actions work: [architecture.md](architecture.md).

## App icons

The web icons live in `web/app-icons/`, not Flutter's `web/icons/`. The production host's Apache
maps `/icons/` to its own icon directory, so every file there answered 404. The hub's web
artefacts gate fails a `web/icons/` again ([`failure-modes.md`](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/failure-modes.md)).
`flutter_launcher_icons` writes only `web/icons/`, so its web generator is off. To regenerate the
web icons from `assets/icons/kataglyphis_app_icon.png`:

1. Set `flutter_launcher_icons: web: generate: true` in `pubspec.yaml` and run
   `dart run flutter_launcher_icons`.
2. Move its output: `mv web/icons/* web/app-icons/ && rmdir web/icons`.
3. Restore `web/manifest.json` and `pubspec.yaml` (`git checkout -- web/manifest.json pubspec.yaml`):
   the generator points the manifest back at `icons/`.
4. Re-encode the PNGs to 8 bits, as the artefacts gate's message says.

## Literature

Flutter/Dart:

- [Johannes Milke](https://www.youtube.com/@JohannesMilke)
- [Package repository for Dart and Flutter apps](https://pub.dev/)
- [Official Flutter web example](https://flutter.github.io/samples/material_3.html)
