# Overlays

Checked against homebrew-core `f805fc31c607` on 2026-12-13. 23 formulae. None match upstream, so there is no overlay to drop.

`brew` reads the file at the repository root. `.origin/<name>.rb` is the upstream snapshot, `.patch` is the diff against it, and `.rev` is the homebrew-core commit that snapshot was taken from.

On three snapshots, upstream has since changed only the bottle `manifest_sha256`. The overlay did not pick that up, so the diff still has the old checksum: `libsodium`, `portaudio`, `ripgrep`. That does not change what the edit does.

## Your own Java, not Homebrew `openjdk`

Upstream installs a script whose `JAVA_HOME` comes from the `openjdk` formula.

- `apktool`, `bfg` — the dependency is removed. The script runs `java` from `JAVA_HOME` when it is set, otherwise `java` from `PATH`.
- `jadx` — the same for `jadx` and `jadx-gui`: the binaries in `libexec` are invoked directly, with no `env_script` for Homebrew Java.
- `gradle` — `openjdk@25` instead of `openjdk`, and no `gradle-completion` formula.
- `bundletool` — only the `openjdk` dependency is removed. The script still calls `write_jar_script`, which sets Homebrew `JAVA_HOME`. That is weaker than the wrappers above.

## Skip tests and man pages

Heavy build dependencies that exist only for the formula's own docs or tests.

- `abseil` — no test helpers and no `googletest`.
- `edencommon` — GMock, GoogleTest, and the test directories are removed from CMake. The line about the FBThrift Python part is already in upstream.
- `watchman` — tests are cut out of `CMakeLists.txt` so the build does not pull in `googletest`.
- `eza` — man pages shipped with the release, instead of building them with `pandoc`.
- `git-lfs`, `ripgrep` — no `asciidoctor` and no man-page install. `git-lfs` also drops the HTML docs.
- `mmv` — `help2man` is removed. Upstream marks that dependency "for patch", but the formula itself never runs `help2man`.
- `jpeg-xl` — `sphinx-doc`, `asciidoc`, and `docbook-xsl` are removed. The formula already sets `JPEGXL_ENABLE_DOXYGEN=OFF`, and Sphinx is only used by the Doxygen/readthedocs target. Man pages are disabled with `JPEGXL_ENABLE_MANPAGES=OFF`. `chafa` needs this overlay because it depends on `jpeg-xl`.
- `fish` — `sphinx-doc` is removed and docs are disabled with `-DWITH_DOCS=OFF`. The 4.10.0 source tarball no longer ships prebuilt man pages or HTML. Stable installs copy them from the official `fish-4.10.0.app.zip` release asset. HEAD has no matching zip, so a HEAD install has no man pages or HTML.
- `libuv` — `sphinx-doc`, `python-setuptools`, and `sphinx-copybutton` are removed. The formula no longer runs `make -C docs man`. The 1.53.0 source tarball has no prebuilt man page. Stable installs copy `libuv.1` from the Homebrew `arm64_sequoia` bottle. HEAD has no matching bottle, so a HEAD install has no man page.
- `gdk-pixbuf` — `docutils` is removed and man pages are disabled with `-Dman=false`.
- `fribidi` — `help2man` is removed. The release tarball already ships `bin/fribidi.1`; the overlay copies that file instead of regenerating it.

## A different source URL

The official host in the formula is replaced with GitHub or SourceForge. The version stays the same, except `portaudio`, which uses a different archive and a different checksum.

- `entr` — a GitHub tag instead of `eradman.com`. Livecheck watches git tags, not the downloads page.
- `libarchive` — a GitHub release instead of `libarchive.org`. Livecheck: `github_latest`.
- `libsodium` — a GitHub release instead of `download.libsodium.org`. Livecheck: `github_latest`.
- `mpg123` — SourceForge only. The `mpg123.de` URL is removed both as the primary source and as a mirror. Livecheck still hits `mpg123.de`.
- `portaudio` — the `v19.7.0` tag archive on GitHub instead of `files.portaudio.com`. Those are not the same bytes as the official `pa_stable_v190700_20210406.tgz`, so `sha256` changed too. Livecheck: `github_latest`.
- `chafa` — the GitHub release asset instead of `hpjansson.org`. The bytes and `sha256` are the same. Livecheck: `github_latest`.

## Building on this machine

Upstream does not have this. Homebrew does not build bottles for these cases.

- `folly` — on Intel macOS the `math_operation_avx2_disable` and `math_operation_sse2_disable` targets are built with `-mno-sse2`, and the macOS 15 SDK rejects `_Float16`. The patch adds `-D_Float16=float` for those targets.
- `hf` — `pypi.org` resets TLS on the Fastly addresses the network reaches first. The build points pip at `https://pypi.tuna.tsinghua.edu.cn/simple`. Another URL that also responded: `https://mirrors.aliyun.com/pypi/simple`. A real install was not run through that one.
- `librist` — tag `v0.2.21` moved on 2026-12-09 (`6318ea2d`), so the GitLab archive no longer matches the bottle checksum. This tree already has the `#if HAVE_MBEDTLS` guard, so the upstream patch is dropped: it does not apply.
- `openjdk@25` — `configure` looks for `metal`. In Xcode that binary is a stub until a separate Metal toolchain image is mounted. The script calls `xcrun metal` only when `metal` is not on `PATH`, and that call runs inside the build sandbox, which cannot mount the image. The overlay mounts the image before the sandbox and puts its `bin` on `PATH`.
- `tmux` — macOS does not prompt for local network access from a Mach-O with no `Info.plist`. The build writes one (`com.github.tmux`, `NSLocalNetworkUsageDescription`) and links it in with `-Wl,-sectcreate,__TEXT,__info_plist`, then ad-hoc signs the binary. On macOS the bottle is not poured, because pouring skips that link. `utf8proc` stays enabled.
- `nnn` — the source tarball already contains `plugins/`, but the formula does not install them. The overlay puts that directory in `pkgshare`. `nnn` reads plugins only from `${XDG_CONFIG_HOME:-$HOME/.config}/nnn/plugins`, and Homebrew postinstall cannot write to the real home directory, so the installed `nnn` is a wrapper: it copies missing plugin files into that config directory, then runs the real binary. Existing files are kept. The bottle is not poured, because it does not contain the plugins.
