{
  programs.zoxide = {
    enable = true;
    # Replace `cd` with zoxide, as on Arch.
    options = [ "--cmd cd" ];
  };
}
