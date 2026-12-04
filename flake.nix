{
  description = "macOS setup with nix-darwin and Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
    codex-cli-nix.url = "github:sadjow/codex-cli-nix/latest";
    codex-cli-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      nix-homebrew,
      codex-cli-nix,
      ...
    }:
    let
      appleSiliconSystem = "aarch64-darwin";
      codexPackage = codex-cli-nix.packages.${appleSiliconSystem}.default;
    in
    {
      lib.mkAppleSiliconMacBook =
        {
          username,
          homeDirectory ? "/Users/${username}",
        }:
        nix-darwin.lib.darwinSystem {
          system = appleSiliconSystem;
          specialArgs = {
            inherit username homeDirectory;
          };
          modules = [
            ./modules/darwin
            home-manager.darwinModules.home-manager
            nix-homebrew.darwinModules.nix-homebrew
            {
              environment.systemPackages = [ codexPackage ];

              nix-homebrew = {
                enable = true;
                enableRosetta = true;
                autoMigrate = true;
                user = username;
                mutableTaps = true;
              };

              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "before-nix";
              home-manager.extraSpecialArgs = {
                inherit username homeDirectory;
              };
              home-manager.users.${username} = {
                imports = [ ./home ];
                home.file.".local/bin/codex".source = "${codexPackage}/bin/codex";
                home.file.".local/bin/codex-code-mode-host".source =
                  "${codexPackage}/bin/codex-code-mode-host";
              };
            }
          ];
        };

      darwinModules.appleSiliconMacBook = ./modules/darwin;
      homeModules.default = ./home;

      formatter.${appleSiliconSystem} = nixpkgs.legacyPackages.${appleSiliconSystem}.nixfmt-rfc-style;
    };
}
