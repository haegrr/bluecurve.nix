{ mkFlakePackages, ... }:
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.bluecurve;
  flakePackages = mkFlakePackages pkgs;

  # Without a platform theme, Qt uses its gtk3 theme on GTK-based desktops.
  # In Qt 6 that theme derives the palette from GTK colours, which turns
  # Bluecurve's into a near-white palette that it also takes for a dark one.
  # qtct gives Qt 5 and Qt 6 Bluecurve's own palette instead. Plasma keeps
  # its own platform theme.
  qtct = (config.qt.platformTheme.name or null) == "qtct";

  qtFont = name: size: ''"${name},${toString size},-1,5,50,0,0,0,0,0"'';
  gtkFont = config.gtk.font;

  # Follows GTK's font and icon theme, as the gtk3 platform theme does.
  qtctSettings =
    qtVersion:
    lib.mapAttrs (_: lib.mapAttrs (_: lib.mkDefault)) {
      Appearance = {
        style = "Bluecurve";
        custom_palette = true;
        color_scheme_path = "${
          flakePackages."bluecurve-qt${toString qtVersion}"
        }/share/qt${toString qtVersion}ct/colors/Bluecurve.conf";
        standard_dialogs = "gtk3";
      }
      // lib.optionalAttrs (config.gtk.enable && config.gtk.iconTheme != null) {
        icon_theme = config.gtk.iconTheme.name;
      };
      Fonts =
        lib.optionalAttrs (gtkFont != null) {
          general = qtFont gtkFont.name (if gtkFont.size != null then gtkFont.size else cfg.fonts.size);
        }
        // lib.optionalAttrs cfg.fonts.enable {
          fixed = qtFont "Luxi Mono" cfg.fonts.size;
        };
    };
in
{
  config = lib.mkIf cfg.qt.enable {
    qt = {
      enable = true;
      platformTheme = lib.mkIf (!cfg.kde.enable) {
        name = lib.mkDefault "qtct";
      };
      style = {
        # qtct selects the style itself; QT_STYLE_OVERRIDE would bypass it.
        name = lib.mkIf (!qtct) "Bluecurve";
        package = [
          flakePackages.bluecurve-qt5
          flakePackages.bluecurve-qt6
        ];
      };
      qt5ctSettings = lib.mkIf qtct (qtctSettings 5);
      qt6ctSettings = lib.mkIf qtct (qtctSettings 6);
    };
  };
}
