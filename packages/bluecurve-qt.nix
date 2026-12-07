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
  version = "0-unstable-2026-12-06";

  src = fetchFromGitHub {
    owner = "neeeeow";
    repo = "Bluecurve-Qt";
    rev = "39e8ba6a5f21a7ada7ea210f4eae145061f7550c";
    hash = "sha256-o2GP2xwmpnnCCpZYOwjszvYZrkEsUSxHiRTodDwXaq0=";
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

  dontWrapQtApps = true;

  meta = {
    description = "Bluecurve theme ported to Qt ${toString qtVersion}";
    homepage = "https://github.com/neeeeow/Bluecurve-Qt";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
