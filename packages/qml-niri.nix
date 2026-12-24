{
  cmake,
  fetchFromGitHub,
  qt6,
  stdenv,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "qml-niri";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "imiric";
    repo = "qml-niri";
    tag = "v${finalAttrs.version}";
    hash = "sha256-c3bZ2cfMBMkxuADzkZn0jJJsgDXan4p43wBSAju1n0g=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ qt6.qtbase qt6.qtdeclarative ];
  dontWrapQtApps = true;
  cmakeFlags = [ "-DCMAKE_BUILD_RPATH_USE_ORIGIN=ON" ];

  # 上游没有 install 目标，插件需要在同目录找到 libNiri.so。
  installPhase = ''
    runHook preInstall
    dest=$out/${qt6.qtbase.qtQmlPrefix}/Niri
    install -Dm644 Niri/{qmldir,Niri.qmltypes,*.so} -t "$dest"
    runHook postInstall
  '';
})
