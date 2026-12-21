{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  kdePackages,
  qt5,
  qt6,
  qtVersion ? 5,
}:
let
  qt =
    if qtVersion == 5 then
      qt5
    else if qtVersion == 6 then
      qt6
    else
      throw "invalid qtVersion ${toString qtVersion}";
in
stdenv.mkDerivation {
  pname = "bluecurve-qt${toString qtVersion}";
  version = "0-unstable-2026-12-21";

  src = fetchFromGitHub {
    owner = "neeeeow";
    repo = "Bluecurve-Qt";
    rev = "adfd374efa3e35ebb4a3fdc96c9e2beacca08ea8";
    hash = "sha256-Hlgp9wRaMkGZ2rhGcOSnH/siXPpVnY1rWSnDCHgDRYs=";
  };

  nativeBuildInputs = [
    cmake
    kdePackages.extra-cmake-modules
  ];

  buildInputs = [
    qt.qtbase
  ];

  cmakeFlags = [
    "-DBUILD_QT5=OFF"
    "-DBUILD_QT6=OFF"
    "-DBUILD_QT${toString qtVersion}=ON"
  ];

  # Bluecurve's palette as a qt5ct/qt6ct color scheme.
  postInstall = ''
    install -Dm644 ${./Bluecurve.conf} "$out/share/qt${toString qtVersion}ct/colors/Bluecurve.conf"
  '';

  dontWrapQtApps = true;

  meta = {
    description = "Bluecurve theme ported to Qt ${toString qtVersion}";
    homepage = "https://github.com/neeeeow/Bluecurve-Qt";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
