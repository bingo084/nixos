{
  fetchFromGitHub,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation {
  pname = "mactahoe-icon-theme";
  version = "2026.09.10";

  src = fetchFromGitHub {
    owner = "vinceliuice";
    repo = "MacTahoe-icon-theme";
    rev = "839848b9a8a38a92a6936e30c4abe35cc6f2546d";
    hash = "sha256-NAahlBOYub0QlqkYStamoCbyWh+H5JG/iFm4Ws9EU3A=";
  };

  # 只安装图标，指针由 Niri 单独配置。
  postPatch = ''
    substituteInPlace install.sh \
      --replace-fail 'install_theme && install_cursor_theme' 'install_theme' \
      --replace-fail 'gtk-update-icon-cache' ':'
  '';

  # 仅含图标和相对链接，跳过逐文件修正。
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/icons"
    bash install.sh -d "$out/share/icons" -n MacTahoe -t default -b
    runHook postInstall
  '';
}
