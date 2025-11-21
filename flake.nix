{
  description = "Development environment for Computer Organization course at NCKU EE";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux"  "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          riscvGnuToolchain = pkgs.stdenv.mkDerivation {
            pname = "riscv-gnu-toolchain";
            version = "git-latest";
            src = pkgs.fetchFromGitHub {
              owner = "riscv-collab";
              repo  = "riscv-gnu-toolchain";
              rev = "4e7952b5f6c106c01b2e1c056476687e1390105d";
              sha256 = "sha256-nK0753o/NAbiiyeRRCVZ5sJmyX2ATjt0CUcjFBa/G/U=";
              fetchSubmodules = true;
            };

            nativeBuildInputs = with pkgs; [
              autoconf
              automake
              autogen
              curl
              python313
              python313Packages.tomli
              gawk
              bison
              flex
              texinfo
              gperf
              libtool
              patchutils
              bc
              ninja
              cmake
              git
              flock
              which
            ];

            buildInputs = with pkgs; [
              zlib
              glib
              libmpc
              libslirp
              mpfr
              expat
              gmp
              libgcc
            ];

            postPatch = ''
              sed -i '267,361d' Makefile.in
            '';

            dontUseCmakeConfigure = true;
            configureFlags = [
              "--disable-gdb"
              "--disable-multilib"
              "--with-arch=rv32i"
              "--with-abi=ilp32"
            ];
            dontUseNinjaBuild = true;
            hardeningDisable = [ "all" ];
            dontInstall = true;
          };
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              zlib
              cmake ccache
              gtkwave
              python314
              perl valgrind
              cloc
              verilator
              verible
              svls
              bluespec
              clang-tools
              pre-commit
            ] ++ [ riscvGnuToolchain ];

            # export VERILATOR_ROOT="${pkgs.verilator}"
            shellHook = ''
              export TZ="Asia/Taipei"
              echo "Welcome to the Computer Organization course at NCKU EE!"
              echo "This development environment is built by Nix Package Manager"
            '';
          };
        }
      );
    };
}
