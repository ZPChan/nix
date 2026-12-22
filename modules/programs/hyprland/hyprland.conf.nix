{
  flake.modules.homeManager.hyprland =
    { lib, ... }:
    {
      wayland.windowManager.hyprland.settings = {
        startupcommands = {
          _var = [
            "waybar & swaync & hyprpaper & hypridle"
          ];
        };

        layer_rule = {
          match.class = "wofi";
          no_anim = true;
        };

        bind = [
          {
            _args = [
              (lib.generators.mkLuaInline "mainMod .. ' + N'")
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd('wofi --show drun')")
            ];
          }
        ];
      };
    };
}
