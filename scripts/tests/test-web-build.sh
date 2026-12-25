#!/usr/bin/env bash
# test-web-build.sh: CI, the local container and the nginx test build the site by the same steps, and the nightly run builds the native apps, over a recording flutter, python3 and container engine.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=scripts/lib/antfrastructure.sh
source "${root}/scripts/lib/antfrastructure.sh"
antfrastructure_source linux/scripts/lib/test-harness.sh

work="$(t_mktemp -d)"
log="${work}/steps"
site="${work}/site"
hub="${site}/third_party/ANTfrastructure/linux"

# recorder <file>: a script that logs its name and arguments.
recorder() {
  printf '#!/usr/bin/env bash\nprintf "%%s\\n" "${0##*/} $*" >> %q\n' "${log}" > "$1"
  chmod +x "$1"
}

mkdir -p "${site}/bin" "${site}/scripts" "${hub}/scripts/05-frameworks/flutter" "${hub}/scripts/01-core" "${hub}/webserver/scripts"
cp -R "${root}/scripts/lib" "${root}"/scripts/*.sh "${site}/scripts/"
# The hub's functions are the real ones; the hub's programs only log their call.
for library in 05-frameworks/flutter/lane-prologue.sh 01-core/http-readiness.sh; do
  printf 'source %q\n' "$(antfrastructure_path "linux/scripts/${library}")" > "${hub}/scripts/${library}"
done
for program in setup-sqlite3-wasm.sh fetch-fallback-fonts.py version-web-build.py; do
  recorder "${hub}/scripts/05-frameworks/flutter/${program}"
done
recorder "${hub}/scripts/05-frameworks/flutter/check-flutter-unwinder-order.sh"
recorder "${hub}/webserver/scripts/flutter-nginx-integration-test.sh"
recorder "${site}/bin/python3"
cat > "${site}/bin/flutter" <<EOF
#!/usr/bin/env bash
case "\$*" in
  --version) exit ;;
  "build web "*)
    [ ! -e build/web/old.js ] || echo "flutter found an older build" >> "${log}"
    mkdir -p build/web
    : > build/web/index.html
    ;;
  "build linux "*)
    mkdir -p build/linux/x64/release/bundle
    : > build/linux/x64/release/bundle/jotrockenmitlocken
    ;;
esac
echo "flutter \$*" >> "${log}"
EOF
# The installer finds the checksum of its version in the environment.
cat > "${hub}/scripts/05-frameworks/flutter/setup-flutter.sh" <<EOF
#!/usr/bin/env bash
echo "FLUTTER_SDK_SHA256=\${FLUTTER_SDK_SHA256:-} \${0##*/} \$*" >> "${log}"
EOF
# The container is this shell at the fixture's root, where the image has /workspace, without the host's variables.
cat > "${hub}/scripts/run-in-ci-image.sh" <<EOF
#!/usr/bin/env bash
cd "\$1"
shift
while [ "\$1" != -- ]; do
  echo "engine option \$1" >> "${log}"
  shift
done
shift
exec env -u FLUTTER_VERSION -u FLUTTER_SDK_SHA256 "\$@"
EOF
chmod +x "${site}/bin/flutter"

# steps <command...>: what the command ran in the fixture, a line each, with the paths cut to the checkout.
steps() {
  : > "${log}"
  (cd "${site}" && env -u KATAGLYPHIS_REPO_ROOT -u ANTFRASTRUCTURE_DIR FLUTTER_DIR="${site}" PATH="${site}/bin:${PATH}" "$@") \
    > "${work}/out" 2>&1 || echo "exit $?" >> "${log}"
  sed -e "s|${site}/||g" -e "s|${site}\$|.|" -e 's|third_party/ANTfrastructure|<hub>|g' "${log}"
}

# build_steps [renderer flag]: the one build, as every path must run it.
build_steps() {
  cat <<EOF
flutter config --enable-web
setup-sqlite3-wasm.sh .
flutter build web --release${1:+ $1} --no-web-resources-cdn
python3 <hub>/linux/scripts/05-frameworks/flutter/fetch-fallback-fonts.py --dest build/web/fallback-fonts
python3 scripts/subset-web-fonts.py build/web .
python3 <hub>/linux/scripts/05-frameworks/flutter/version-web-build.py build/web
EOF
}
nginx_step="flutter-nginx-integration-test.sh build/web"

t_case "CI builds the WASM and the CanvasKit bundle, each from an empty build/web"
t_assert_eq "$(build_steps --wasm)" "$(steps bash scripts/ci-container-steps.sh build-web-wasm)"
: > "${site}/build/web/old.js"
t_assert_eq "$(build_steps)" "$(steps bash scripts/ci-container-steps.sh build-web-canvaskit)"

t_case "the nginx test takes the build that is there"
t_assert_eq "${nginx_step}" "$(steps bash scripts/run-nginx-integration-test.sh)"

t_case "without one it builds as CI does"
mv "${site}/build" "${work}/first-build"
t_assert_eq "$(build_steps --wasm)
${nginx_step} --port 8099" "$(steps bash scripts/run-nginx-integration-test.sh --port 8099)"

t_case "the local container builds as CI does"
t_assert_eq "$(build_steps --wasm)" "$(steps bash scripts/build-in-container.sh)"
t_assert_eq "$(build_steps)" "$(steps bash scripts/build-in-container.sh --canvaskit)"

t_case "FLUTTER_VERSION installs that Flutter with its checksum before the build"
t_assert_eq "FLUTTER_SDK_SHA256=5e1f setup-flutter.sh --arch x64 --version 3.49.1 --dir /opt
$(build_steps --wasm)" "$(FLUTTER_VERSION=3.49.1 FLUTTER_SDK_SHA256=5e1f steps bash scripts/build-in-container.sh)"

t_case "ENGINE reaches the runner"
t_assert_eq "engine option --engine
engine option docker
$(build_steps --wasm)" "$(ENGINE=docker steps bash scripts/build-in-container.sh)"

t_case "the nightly run builds the Android and the Linux app, and its verdict waits for both"
nightly="${root}/.github/workflows/nightly.yml"
t_assert_eq "build-apk
build-linux" "$(sed -n 's/^ *phase: //p' "${nightly}" | tr -d '\r')"
t_assert_eq "    needs: [changed, web, native]" "$(grep -F 'needs: [' "${nightly}" | tr -d '\r')"
t_assert_eq "flutter build apk --release --target-platform android-arm64" "$(steps bash scripts/ci-container-steps.sh build-apk)"
t_assert_eq "flutter build linux --release
check-flutter-unwinder-order.sh build/linux/x64/release/bundle/jotrockenmitlocken" \
  "$(steps bash scripts/ci-container-steps.sh build-linux)"

t_case "an unknown option builds nothing"
t_assert_eq "exit 2" "$(steps bash scripts/build-web.sh --wasm)"
t_assert_eq "exit 2" "$(steps bash scripts/build-in-container.sh --wasm)"

t_summary
