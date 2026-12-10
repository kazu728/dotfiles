{ config, ... }:

{
  nix = {
    gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };
    optimise.automatic = true;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  programs.zsh.enable = true;

  users.users.kazuki.home = "/Users/kazuki";

  time.timeZone = "Asia/Tokyo";

  system = {
    stateVersion = 7;
    startup.chime = false;
    primaryUser = "kazuki";

    defaults = {
      controlcenter = {
        BatteryShowPercentage = true;
        Bluetooth = true;
        Sound = true;
      };

      finder = {
        FXPreferredViewStyle = "Nlsv";
        FXRemoveOldTrashItems = true;
        _FXShowPosixPathInTitle = true;
      };

      dock = {
        autohide = true;
        autohide-delay = 0.0;
        autohide-time-modifier = 0.0;
        expose-animation-duration = 0.0;
        launchanim = false;
        show-recents = false;
      };
      NSGlobalDomain = {
        "com.apple.sound.beep.feedback" = 0;
        "com.apple.sound.beep.volume" = 0.000;
        "com.apple.trackpad.scaling" = 3.0;
        "com.apple.trackpad.trackpadCornerClickBehavior" = 1;
        AppleShowAllExtensions = true;
        InitialKeyRepeat = 15;
        KeyRepeat = 2;
        NSAutomaticWindowAnimationsEnabled = false;
        NSWindowResizeTime = 0.001;
      };

      trackpad = {
        Clicking = true;
        TrackpadRightClick = true;
      };

      CustomUserPreferences = {
        "com.apple.assistant.support"."Assistant Enabled" = false;
        "com.apple.HIToolbox".AppleEnabledInputSources = [
          {
            InputSourceKind = "Keyboard Layout";
            "KeyboardLayout ID" = 252;
            "KeyboardLayout Name" = "ABC";
          }
          {
            InputSourceKind = "Input Mode";
            "Bundle ID" = "com.apple.inputmethod.Kotoeri.RomajiTyping";
            "Input Mode" = "com.apple.inputmethod.Japanese";
          }
          {
            InputSourceKind = "Keyboard Input Method";
            "Bundle ID" = "com.apple.inputmethod.Kotoeri.RomajiTyping";
          }
          {
            InputSourceKind = "Non Keyboard Input Method";
            "Bundle ID" = "com.apple.CharacterPaletteIM";
          }
          {
            InputSourceKind = "Non Keyboard Input Method";
            "Bundle ID" = "com.apple.50onPaletteIM";
          }
          {
            InputSourceKind = "Non Keyboard Input Method";
            "Bundle ID" = "com.apple.PressAndHold";
          }
        ];
        "com.apple.symbolichotkeys".AppleSymbolicHotKeys = {
          "28".enabled = false;
          "29".enabled = false;
          "30".enabled = false;
          "31".enabled = false;
          "184".enabled = false;
        };
        "com.knollsoft.Rectangle" = {
          alternateDefaultShortcuts = true;
          subsequentExecutionMode = 5;
          leftHalf = {
            keyCode = 123;
            modifierFlags = 1572864;
          };
          rightHalf = {
            keyCode = 124;
            modifierFlags = 1572864;
          };
          maximize = {
            keyCode = 3;
            modifierFlags = 524288;
          };
        };
        "com.superlogical.rex" = {
          "rex.client.remoteControl" = true;
          "Workspace.activityGrouping" = "session";
          "Workspace.activityGroupingResetToPriority" = true;
          "Workspace.appearance" = "dark";
          "Workspace.darkUsesExtendedThemePalette" = true;
          "Workspace.inactivePaneContentOpacity" = 1.0;
          "Workspace.inactivePaneSurfaceOpacity" = 1.0;
          "Workspace.interfaceStyle" = "useTheme";
          "Workspace.lightThemeID" = "merino-light";
          "Workspace.paneDensity" = "compact";
          "Workspace.paneHeaderVisibility" = "always";
          "Workspace.playsProgramActivitySounds" = false;
          "Workspace.shellIconTheme" = "default";
          "Workspace.showsActivePaneBorder" = false;
          "Workspace.showsPaneHeaders" = true;
          "Workspace.showsProgramActivityDockBadge" = false;
          "Workspace.showsProgramActivityNotifications" = false;
          "Workspace.showsProgramStatusInTabs" = true;
          "Workspace.sidebarPosition" = "left";
          "Workspace.sidebarTextPointSize" = 13.0;
          "Workspace.smoothResizeEnabled" = true;
          "Workspace.tabBarEdge" = "top";
          "Workspace.tabIconColorMode" = "always";
          "Workspace.tabIconCount" = 0;
          "Workspace.tabIconTintMode" = "off";
          "Workspace.tabStyle" = "vertical";
          "Workspace.tabsFillAvailableSpace" = false;
          "Workspace.terminalCursorBlinkIntervalMilliseconds" = 0;
          "Workspace.terminalCursorBlinkUsesCustomInterval" = false;
          "Workspace.terminalCursorStyle" = "bar";
          "Workspace.terminalSelectionRoundedCorners" = false;
          "Workspace.terminalSmoothScrolling" = false;
          "Workspace.terminalUsesDisplayP3" = false;
          "Workspace.tintsPanesWithProgramBackground" = true;
          "Workspace.toolbarBehavior" = "alwaysShow";
        };
        "~${config.system.primaryUser}/Library/Preferences/ByHost/com.apple.screensaver".idleTime = 3600;
      };
    };

    activationScripts.postActivation.text = ''
      pmset -b displaysleep 60
    '';

    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToControl = true;
    };
  };

  networking = {
    computerName = "mba";
    localHostName = "mba";

    applicationFirewall = {
      enable = true;
      blockAllIncoming = false;
      allowSigned = true;
      allowSignedApp = true;
      enableStealthMode = true;
    };
  };

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  nix-homebrew = {
    enable = true;
    user = config.system.primaryUser;
  };

  homebrew = {
    enable = true;
    enableZshIntegration = true;
    onActivation.cleanup = "zap";
    casks = [
      "appcleaner"
      "bitwarden"
      "chatgpt"
      "claude"
      "cloudflare-warp"
      "discord"
      "ghostty"
      "google-chrome"
      "google-chrome@canary"
      "google-drive"
      "keycastr"
      "orbstack"
      "rectangle"
      "rex-app"
      "secretive"
      "slack"
      "spotify"
      "tailscale-app"
      "twingate"
      "wireshark-app"
      "zoom"
      "zulip"
    ];
  };
}
