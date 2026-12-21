{
  fetchurl,
  patch,
  runCommand,
  unzip,
}: let
  version = "0.3.29";
  archive = fetchurl {
    url = "https://github.com/viui798/viui-tiger-sentense/releases/download/v${version}/cheese-tiger-v${version}.zip";
    hash = "sha256-+KjFrq6uDyGvpSmKNjQKCkYztaOojuJkdIx1nWdIop4=";
  };
in
  runCommand "cheese-tiger-${version}" {
    nativeBuildInputs = [ patch unzip ];
  } ''
    unzip -q ${archive}
    cd */
    patch -p1 < ${./cheese-correction.patch}
    patch -p1 < ${./cheese-phrases.patch}
    # Nixpkgs builds librime with Lua 5.2, which lacks floor division.
    substituteInPlace lua/charset_comment_filter.lua \
      --replace-fail '(lo + hi) // 2' 'math.floor((lo + hi) / 2)'
    substituteInPlace lua/tiger_sentence_pinyin_index.lua \
      --replace-fail '(low + high) // 2' 'math.floor((low + high) / 2)'
    substituteInPlace lua/input_statistics.lua \
      --replace-fail "local deviceType = '''" "local deviceType = '💻'"

    mkdir "$out"
    cp -r dicts lua models opencc rime.lua symbols.yaml core2022.* \
      tiger_full.* tiger_lookup.* tiger_sentence*.schema.yaml tiger_sentence.*.txt \
      tigress*.dict.yaml tigress.schema.yaml tigress.custom.yaml "$out/"
  ''
