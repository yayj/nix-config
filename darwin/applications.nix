{
  lib,
  modules,
  system,
  ...
}: {
  homebrew = {
    casks =
      [
        "alt-tab"
        "bettertouchtool"
        "calibre"
        "cloudflare-warp"
        "hiddenbar"
        "karabiner-elements"
        "keepingyouawake"
        "kitty"
        "loop"
        "snipaste"
        "squirrel-app"
        "teamviewer"
      ]
      ++ lib.optionals (system == "aarch64-darwin") ["tinycast"]
      ++ lib.optionals (system == "aarch64-darwin") ["raycast"]
      ++ lib.optionals (builtins.elem "browsers" modules) ["brave-browser"]
      ++ lib.optionals (builtins.elem "btc" modules) ["bitcoin-core"]
      ++ lib.optionals (builtins.elem "im" modules) [
        "signal"
        "viber"
      ]
      ++ lib.optionals (builtins.elem "utilities" modules) [
        "adobe-acrobat-reader"
        "appcleaner"
        "iina"
        "microsoft-teams"
        "thunderbird"
        "wireshark-app"
        "zoom"
      ];
    masApps =
      {
        "Windows App" = 1295203466;
      }
      // lib.optionalAttrs (builtins.elem "im" modules) {
        "Telegram" = 747648890;
        "Whatsapp" = 310633997;
      }
      // lib.optionalAttrs (builtins.elem "office" modules) {
        "Keynote" = 361285480;
        "Pages" = 361309726;
        "Numbers" = 361304891;
        "Microsoft PowerPoint" = 462062816;
        "Microsoft Word" = 462054704;
        "Microsoft Excel" = 462058435;
      }
      // lib.optionalAttrs (builtins.elem "xcode" modules) {
        "Xcode" = 497799835;
      };
  };
}
