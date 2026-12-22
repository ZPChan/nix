{
  flake.modules.homeManager.hyprland-caelestia =
    {
      config,
      lib,
      ...
    }:
    {
      wayland.windowManager.hyprland.settings = {

        startupcommands = {
          _var = [
            "caelestia shell -d && caelestia shell ipc lock lock"
          ];
        };

        bind = [
          {
            _args = [
              (lib.generators.mkLuaInline "mainMod .. ' + SHIFT + Escape'")
              (lib.generators.mkLuaInline "hl.dsp.global('caelestia:lock')")
            ];
          }
          {
            _args = [
              (lib.generators.mkLuaInline "mainMod .. ' + N'")
              (lib.generators.mkLuaInline "hl.dsp.global('caelestia:launcher')")
            ];
          }
          {
            _args = [
              (lib.generators.mkLuaInline "mainMod .. ' + P'")
              (lib.generators.mkLuaInline "hl.dsp.global('caelestia:mediaToggle')")
              (lib.generators.mkLuaInline "{locked=true}")
            ];
          }
          {
            _args = [
              "XF86AudioPlay"
              (lib.generators.mkLuaInline "hl.dsp.global('caelestia:mediaToggle')")
              (lib.generators.mkLuaInline "{locked=true}")
            ];
          }
          {
            _args = [
              "XF86AudioPause"
              (lib.generators.mkLuaInline "hl.dsp.global('caelestia:mediaToggle')")
              (lib.generators.mkLuaInline "{locked=true}")
            ];
          }
          {
            _args = [
              "XF86AudioNext"
              (lib.generators.mkLuaInline "hl.dsp.global('caelestia:mediaNext')")
              (lib.generators.mkLuaInline "{locked=true}")
            ];
          }
          {
            _args = [
              "XF86AudioPrev"
              (lib.generators.mkLuaInline "hl.dsp.global('caelestia:mediaPrev')")
              (lib.generators.mkLuaInline "{locked=true}")
            ];
          }
        ];
      };

      home.file = {
        ".config/caelestia/shell.json".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix/modules/programs/hyprland/caelestia-shell.config.json";
      };
    };
}
