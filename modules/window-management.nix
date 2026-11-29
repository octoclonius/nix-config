_: {
  flake.modules.darwin.window-management =
    { config, lib, ... }:
    let
      ctrlOpt = 786432; # Control (0x40000) | Option (0x80000)
      arrow = 8388608; # macOS always tags arrow keys with the fn flag (0x800000)

      # Keyboard Shortcuts > Windows. IDs come from KeyboardSettings.appex's
      # DefaultShortcutsTable.xml; parameters are [ charCode keyCode modifiers ].
      windowHotKeys = {
        "237" = [
          65535
          36
          ctrlOpt
        ]; # Fill: Return
        "240" = [
          65535
          123
          (ctrlOpt + arrow)
        ]; # Tile Left Half
        "241" = [
          65535
          124
          (ctrlOpt + arrow)
        ]; # Tile Right Half
        "242" = [
          65535
          126
          (ctrlOpt + arrow)
        ]; # Tile Top Half
        "243" = [
          65535
          125
          (ctrlOpt + arrow)
        ]; # Tile Bottom Half
        "244" = [
          117
          32
          ctrlOpt
        ]; # Tile Top Left Quarter: u
        "245" = [
          105
          34
          ctrlOpt
        ]; # Tile Top Right Quarter: i
        "246" = [
          106
          38
          ctrlOpt
        ]; # Tile Bottom Left Quarter: j
        "247" = [
          107
          40
          ctrlOpt
        ]; # Tile Bottom Right Quarter: k
      };

      user = config.my.darwin.primaryUser;
      asUser = cmd: ''launchctl asuser "$(id -u -- ${user})" sudo --user=${user} -- ${cmd}'';
    in
    {
      # system.defaults would replace the whole AppleSymbolicHotKeys dict, wiping other
      # shortcuts, so merge entries in one at a time instead.
      system.activationScripts.postActivation.text = ''
        echo >&2 "window shortcuts..."
        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (
            id: params:
            # XML keeps the int/bool types; old-style plist syntax would store strings.
            asUser
              "defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add ${id} ${
                lib.escapeShellArg (
                  lib.generators.toPlist { escape = true; } {
                    enabled = true;
                    value = {
                      parameters = params;
                      type = "standard";
                    };
                  }
                )
              }"
          ) windowHotKeys
        )}
        ${asUser "/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u"}
      '';

      system.defaults = {
        dock = {
          # Spread windows out in Mission Control instead of stacking them per app.
          expose-group-apps = false;
        };

        WindowManager = {
          EnableTiledWindowMargins = false;
          EnableTilingByEdgeDrag = true;
          EnableTilingOptionAccelerator = false;
          EnableTopTilingByEdgeDrag = true;
        };
      };
    };
}
