{
  linkFarm,
  writeText,
  mactahoe-icon-theme,
}:
linkFarm "hitahoe-icon-theme" {
  "share/icons/HiTahoe/index.theme" = writeText "index.theme" ''
    [Icon Theme]
    Name=HiTahoe
    Inherits=UserOriginal,SystemOriginal,MacTahoe
    Directories=
  '';

  # Qt moves the literal "hicolor" to the end of the inheritance list.
  "share/icons/SystemOriginal" = "/run/current-system/sw/share/icons/hicolor";
  "share/icons/MacTahoe" = "${mactahoe-icon-theme}/share/icons/MacTahoe";
}
