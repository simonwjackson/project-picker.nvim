{
  description = "Project picker for Neovim with tmux session integration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      overlays.default = final: prev: {
        vimPlugins = prev.vimPlugins // {
          project-picker-nvim = prev.vimUtils.buildVimPlugin {
            pname = "project-picker.nvim";
            version = "0.1.0";
            src = ./.;
            meta = {
              description = "Project picker for Neovim with tmux session integration";
              homepage = "https://github.com/simonwjackson/project-picker.nvim";
              license = prev.lib.licenses.mit;
            };
          };
        };
      };

      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.vimUtils.buildVimPlugin {
            pname = "project-picker.nvim";
            version = "0.1.0";
            src = ./.;
          };
        }
      );

      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.mkShell {
            buildInputs = with pkgs; [
              fd
              tmux
              neovim
              lua-language-server
            ];
          };
        }
      );
    };
}
