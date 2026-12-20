# MangoHud overlay; settings are the ones MangoJuice generated on Arch.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  baseSettings = {
    legacy_layout = "false";
    gpu_stats = true;
    gpu_load_change = true;
    vram = true;
    gpu_core_clock = true;
    gpu_mem_clock = true;
    gpu_temp = true;
    gpu_mem_temp = true;
    gpu_fan = true;
    gpu_power = true;
    gpu_voltage = true;
    throttling_status = true;
    cpu_stats = true;
    cpu_load_change = true;
    core_load = true;
    core_load_change = true;
    cpu_temp = true;
    ram = true;
    procmem = true;
    procmem_shared = true;
    swap = true;
    fps = true;
    fps_metrics = "avg,0.01,0.001";
    text_outline = 0;
    resolution = true;
    display_server = true;
    frame_timing = true;
    frame_timing_detailed = true;
    histogram = true;
    wine = true;
    winesync = true;
    toggle_logging = "Shift_L+F2";
    toggle_hud_position = "Shift_R+F11";
    output_folder = "/tmp";
    fps_limit_method = "late";
    toggle_fps_limit = "Shift_L+F1";
    background_alpha = 0.5;
    position = "top-left";
    toggle_hud = "Shift_R+F12";
    font_size_secondary = 15;
    font_file = "${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFont-ExtraBold.ttf";
    font_glyph_ranges = "korean, chinese, chinese_simplified, japanese, cyrillic, thai, vietnamese, latin_ext_a, latin_ext_b";
    gpu_color = "2e9762";
    cpu_color = "2e97cb";
    fps_value = "30,60";
    fps_color = "cc0000,ffaa7f,92e79a";
    gpu_load_value = "60,90";
    gpu_load_color = "92e79a,ffaa7f,cc0000";
    cpu_load_value = "60,90";
    cpu_load_color = "92e79a,ffaa7f,cc0000";
    background_color = "000000";
    frametime_color = "00ff00";
    vram_color = "ad64c1";
    ram_color = "c26693";
    wine_color = "eb5b5b";
    engine_color = "eb5b5b";
    text_color = "ffffff";
    media_player_color = "ffffff";
    network_color = "e07b85";
    battery_color = "92e79a";
    horizontal_separator_color = "ffffff";
    media_player_format = "{title};{artist};{album}";
  };
in
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  programs.mangohud = {
    enable = true;
    settings = lib.filterAttrs (_: v: v != null) (
      baseSettings // osConfig.andromeda.gaming.mangohud.settings
    );
  };
}
