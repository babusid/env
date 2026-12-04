{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    extraPackages = with pkgs; [
      lua-language-server
      nil
      nixfmt-rfc-style
      stylua
    ];
    extraWrapperArgs = [
      "--set"
      "NVIM_RUST_ANALYZER"
      "${pkgs.rust-analyzer}/bin/rust-analyzer"
    ];
  };

  xdg.configFile."nvim" = {
    source = ../nvim;
  };
}
