{
  programs.yazi = {
    enable = true;
    enableNushellIntegration = true;
    shellWrapperName = "yy";
    settings.mgr = {
      show_hidden = true;
      sort_by = "natural";
      sort_dir_first = true;
    };
    theme.flavor = {
      dark = "noctalia";
      light = "noctalia";
    };
  };
}
