{ lib, stdenvNoCC, fetchurl }:
stdenvNoCC.mkDerivation rec {
  pname = "material-bibata-cursors";
  version = "1.6.0-rc2";

  src = fetchurl {
    url = "https://github.com/SakibShahariar/material-bibata-cursor/releases/download/v${version}/bibata-material-dark-v${version}.tar.gz";
    hash = "sha256-4M7E+FeAao2f/j2Gu7Fo7d9D1uQFEkrIWop+oAXhFmw=";
  };
  sourceRoot = "bibata-material-dark-v${version}";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/icons
    cp -a Bibata-Material-* $out/share/icons/
    runHook postInstall
  '';

  meta = with lib; {
    description = "Material Design 3 Bibata cursor themes (dark set)";
    homepage = "https://github.com/SakibShahariar/material-bibata-cursor";
    license = licenses.gpl3Plus;
    platforms = platforms.linux;
  };
}
