_: {
  flake.modules.darwin.safari = _: {
    system.defaults.CustomUserPreferences = {
      "com.apple.Safari" = {
        # Safari 27 added pull-to-refresh on trackpad overscroll; there's no UI toggle.
        DebugDisableRefreshControl = true;
      };
    };
  };
}
