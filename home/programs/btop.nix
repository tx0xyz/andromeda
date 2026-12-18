{ lib, osConfig, ... }:
{
  programs.btop = {
    enable = true;
    settings = {
      color_theme = lib.mkDefault "TTY";
      theme_background = false;
      rounded_corners = true;
      graph_symbol = "braille";
      shown_boxes = "cpu mem proc";
      update_ms = 100;
      proc_sorting = "memory";
      proc_left = true;
      proc_mem_bytes = true;
      cpu_bottom = true;
      cpu_single_graph = true;
      cpu_invert_lower = true;
      show_cpu_watts = true;
      mem_below_net = true;
      io_mode = true;
      disks_filter = osConfig.andromeda.btop.disksFilter;
      # The config is a read-only store symlink; btop cannot write it back.
      save_config_on_exit = false;
    };
  };
}
