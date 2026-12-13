{
  config,
  lib,
  pkgs,
  ...
}:
let
  gtkTheme = {
    package = pkgs.adw-gtk3;
    name = "adw-gtk3-dark";
  };
  iconTheme = {
    package = pkgs.rose-pine-icon-theme;
    name = "rose-pine";
  };
  cursorTheme = {
    package = pkgs.rose-pine-cursor;
    name = "BreezeX-RosePine-Linux";
  };
  hyprcursorTheme = {
    package = pkgs.rose-pine-hyprcursor;
    name = "rose-pine-hyprcursor";
  };
  cursorSize = 24;
  colorScheme = "prefer-dark";
  fontName = "Nordwand Mono 11";
in
{
  environment.systemPackages = [
    gtkTheme.package
    iconTheme.package
    cursorTheme.package
    hyprcursorTheme.package
    pkgs.adwaita-icon-theme
  ];

  qt = {
    enable = true;
    platformTheme = "qt5ct";
  };

  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        lockAll = true;
        settings."org/gnome/desktop/interface" = {
          gtk-theme = gtkTheme.name;
          icon-theme = iconTheme.name;
          color-scheme = colorScheme;
          font-name = fontName;
          monospace-font-name = fontName;
          cursor-theme = cursorTheme.name;
          cursor-size = lib.gvariant.mkInt32 cursorSize;
        };
      }
    ];
  };

  environment.sessionVariables = {
    XCURSOR_THEME = cursorTheme.name;
    XCURSOR_SIZE = toString cursorSize;
    HYPRCURSOR_THEME = hyprcursorTheme.name;
    HYPRCURSOR_SIZE = toString cursorSize;
  };

  ln = [
    [
      "gtk/gtk.css"
      "${config.home}/.config/gtk-3.0/gtk.css"
    ]
    [
      "gtk/gtk.css"
      "${config.home}/.config/gtk-4.0/gtk.css"
    ]
    [
      "qt/qtct.conf"
      "${config.home}/.config/qt5ct/qt5ct.conf"
    ]
    [
      "qt/qtct.conf"
      "${config.home}/.config/qt6ct/qt6ct.conf"
    ]
    [
      "qt/qt.qss"
      "${config.home}/.config/qt/qt.qss"
    ]
  ];
}
