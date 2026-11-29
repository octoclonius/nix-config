_: {
  flake.modules.darwin.homebrew = { config, lib, ... }: {
    options.my.darwin.homebrew.overrides = lib.mkOption {
      type = lib.types.attrs;
      default = { };
    };

    config = {
      homebrew = lib.recursiveUpdate {
        enable = true;
        brews = [
          "gradle"
          # podman's default machine provider; cleanup = "zap" removes it unless listed.
          "krunkit"
          # Dioxus' prebuilt dx links it by absolute path.
          "openssl@3"
          "podman"
        ];
        casks = [
          "android-studio"
          "anytype"
          "blender"
          "discord"
          "opencode-desktop"
          "sanesidebuttons"
          "steam"
          "ungoogled-chromium"
          "visual-studio-code@insiders"
          "vlc"
        ];
        onActivation = {
          cleanup = "zap";
        };
      } config.my.darwin.homebrew.overrides;
    };
  };
}
