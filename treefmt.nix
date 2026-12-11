{
  projectRootFile = "flake.nix";

  programs = {
    nixfmt.enable = true;
    deadnix.enable = true;
    statix.enable = true;
    actionlint.enable = true;
    zizmor.enable = true;
    yamlfmt = {
      enable = true;
      # yamlfmt drops blank lines by default.
      settings.formatter.retain_line_breaks_single = true;
    };
    mdformat.enable = true;
  };
}
