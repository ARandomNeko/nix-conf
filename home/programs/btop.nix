{
  programs.btop = {
    enable = true;
    package = null; # Use the system package built without GPU monitoring.

    settings = {
      color_theme = "Default";
      theme_background = false;
      vim_keys = true;
    };
  };
}
