# Оверлеи

Сверка с homebrew-core `f805fc31c607` от 2026-12-13. Формул 21. Ни одна не совпадает с апстримом, снимать оверлей нечего.

`brew` берёт файл в корне репозитория. `.origin/<имя>.rb` — снимок апстрима, `.patch` — diff к нему, `.rev` — коммит homebrew-core, с которого снимок снят.

У трёх снимков апстрим с тех пор поменял только `manifest_sha256` бутылки. Оверлей это не подхватил, поэтому в diff есть старая сумма: `libsodium`, `portaudio`, `ripgrep`. На смысл правки это не влияет.

## Свой Java, не Homebrew `openjdk`

Апстрим ставит скрипт с `JAVA_HOME` от формулы `openjdk`.

- `apktool`, `bfg` — зависимость снята. Скрипт запускает `java` из `JAVA_HOME`, если он задан, иначе `java` из `PATH`.
- `jadx` — то же для `jadx` и `jadx-gui`: вызов бинарников из `libexec`, без `env_script` на Homebrew Java.
- `gradle` — `openjdk@25` вместо `openjdk`, без формулы `gradle-completion`.
- `bundletool` — снята только зависимость `openjdk`. Скрипт по-прежнему пишет `write_jar_script`, то есть прописывает `JAVA_HOME` Homebrew. Это слабее, чем обёртки выше.

## Не собирать тесты и man-страницы

Тяжёлые build-зависимости, которые нужны только ради документации или тестов самой формулы.

- `abseil` — без test helpers и `googletest`.
- `edencommon` — из CMake убраны GMock, GoogleTest и каталоги тестов. Строка про Python-часть FBThrift есть и в апстриме.
- `watchman` — тесты вырезаны из `CMakeLists.txt`, чтобы не тянуть `googletest`.
- `eza` — готовые man-страницы с релиза вместо сборки через `pandoc`.
- `git-lfs`, `ripgrep` — без `asciidoctor` и без установки man. У `git-lfs` выкинут и HTML-доки.
- `mmv` — снят `help2man`. В апстриме зависимость помечена «for patch», но сама формула `help2man` не вызывает.

## Другой адрес исходников

Официальный хост в формуле заменён на GitHub или SourceForge. Версия та же, кроме `portaudio`: там другой архив и другая сумма.

- `entr` — тег GitHub вместо `eradman.com`. Livecheck смотрит теги git, не страницу загрузок.
- `libarchive` — релиз GitHub вместо `libarchive.org`. Livecheck: `github_latest`.
- `libsodium` — релиз GitHub вместо `download.libsodium.org`. Livecheck: `github_latest`.
- `mpg123` — только SourceForge. Адрес `mpg123.de` убран и как основной, и как зеркало. Livecheck по-прежнему ходит на `mpg123.de`.
- `portaudio` — архив тега `v19.7.0` на GitHub вместо `files.portaudio.com`. Это не те же байты, что официальный `pa_stable_v190700_20210406.tgz`, поэтому сменилась и `sha256`. Livecheck: `github_latest`.

## Сборка на этой машине

Этого в апстриме нет: бутылок для этих случаев Homebrew не гоняет.

- `folly` — на Intel macOS цели `math_operation_avx2_disable` и `math_operation_sse2_disable` собираются с `-mno-sse2`, и SDK macOS 15 отвергает `_Float16`. Патч добавляет им `-D_Float16=float`.
- `hf` — `pypi.org` обрывает TLS на адресах Fastly, до которых сеть доходит первой. Pip при сборке ведётся на `https://pypi.tuna.tsinghua.edu.cn/simple`. Второй адрес, который тоже отвечал: `https://mirrors.aliyun.com/pypi/simple`. Через него реальная установка не прогонялась.
- `librist` — тег `v0.2.21` сдвинулся 2026-12-09 (`6318ea2d`), архив GitLab больше не совпадает с суммой бутылки. В этом дереве защита `#if HAVE_MBEDTLS` уже есть, поэтому патч апстрима снят: он не накладывается.
- `openjdk@25` — `configure` ищет `metal`. В Xcode это заглушка, пока не смонтирован отдельный Metal toolchain. Скрипт зовёт `xcrun metal` только если `metal` нет в PATH, а этот вызов идёт в песочнице сборки, которая образ смонтировать не может. Оверлей монтирует образ до песочницы и кладёт его `bin` в PATH.
