{
  appimageTools,
  fetchurl,
}: let
  pname = "mark-shot";
  version = "0.2.9";
  src = fetchurl {
    url = "https://github.com/jswysnemc/mark-shot/releases/download/v${version}/mark-shot-native-${version}-linux-x86_64.AppImage";
    hash = "sha256-wwM7IsXox53jYjawqKIQd4ZldscPuoLtXHeFbpdpj80=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
  appimageTools.wrapType2 {
    inherit pname version src;
    extraInstallCommands = ''
      install -Dm644 ${contents}/*.desktop -t $out/share/applications
      install -Dm644 ${contents}/*.svg -t $out/share/icons/hicolor/scalable/apps
    '';
  }
