{
  description = "Lamdu: a programming language designed to be useful and delightful";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      mkHaskellPackages =
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (pkgs.haskell.lib.compose)
            appendConfigureFlag
            disableLibraryProfiling
            doJailbreak
            dontCheck
            dontHaddock
            markUnbroken
            overrideCabal
            ;

          callGH =
            hfinal:
            {
              name,
              owner,
              repo ? name,
              rev,
              hash,
              subdir ? "",
              fetchSubmodules ? false,
            }:
            let
              src = pkgs.fetchFromGitHub {
                inherit
                  owner
                  repo
                  rev
                  hash
                  fetchSubmodules
                  ;
              };
              pkgSrc = if subdir == "" then src else "${src}/${subdir}";
            in
            disableLibraryProfiling (
              dontHaddock (
                dontCheck (
                  doJailbreak (hfinal.callCabal2nix name pkgSrc { })
                )
              )
            );

          lamduSrc = pkgs.lib.cleanSourceWith {
            src = ./.;
            filter =
              path: type:
              let
                baseName = baseNameOf path;
              in
              !(builtins.elem baseName [
                ".git"
                ".jj"
                ".direnv"
                ".stack-work"
                "dist-newstyle"
                "flake.lock"
                ".envrc"
              ])
              && pkgs.lib.cleanSourceFilter path type;
          };
        in
        pkgs.haskell.packages.ghc910.override {
          overrides = hfinal: hprev: {
            storable-offset = markUnbroken (doJailbreak hprev.storable-offset);
            inline-c-objc = markUnbroken (doJailbreak hprev.inline-c-objc);

            language-ecmascript = doJailbreak (
              dontCheck (
                callGH hfinal {
                  name = "language-ecmascript";
                  owner = "jswebtools";
                  rev = "a1e47e69e68f6f70f8eca40d28dd8b702262a123";
                  hash = "sha256-W9mVrw/1uFBcu9l1Sud73H34OGC7iiChulRLSTwFSnU=";
                }
              )
            );

            text-trie = doJailbreak (
              callGH hfinal {
                name = "text-trie";
                owner = "lamdu";
                rev = "07124aa86ec0edf6685c2f916f812f8ae0261693";
                hash = "sha256-ax3ehv9qsKJWrDcorG7QTxkzdeKq9h6ExpO354/oLrE=";
              }
            );

            rocksdb-haskell = doJailbreak (
              callGH hfinal {
                name = "rocksdb-haskell";
                owner = "lamdu";
                rev = "c0b13d11784fff618f6a459e1570bb0b369d2551";
                hash = "sha256-/FY2WksoIH8d6l2PnKR02qMlHI3AG1w96VwhtqwjiAY=";
              }
            );

            bindings-freetype-gl = doJailbreak (
              callGH hfinal {
                name = "bindings-freetype-gl";
                owner = "lamdu";
                rev = "a2088891162ad0d0988a2646c88496d2d28a2304";
                hash = "sha256-FlFPuLziplhhY//X/1nlIiam+yFty4bCFF2lyqerRhE=";
                fetchSubmodules = true;
              }
            );

            lamdu-calculus = doJailbreak (
              callGH hfinal {
                name = "lamdu-calculus";
                owner = "lamdu";
                rev = "c95ecab6bd152f4e28df5062bb6cb7fda034d347";
                hash = "sha256-jk25Zt3PUCC+AaGEGbr5qBDnFL1QYvUL7mScOKUo/ck=";
              }
            );

            momentu = doJailbreak (
              callGH hfinal {
                name = "momentu";
                owner = "lamdu";
                rev = "c844afbfc95fb7391f9b9d1023630fea40a3fc9f";
                hash = "sha256-f7SYcjGn8XCCCglowCLyY3HUuQfswP2Zz78Zst5kc6s=";
              }
            );

            GLFW-b = doJailbreak (
              callGH hfinal {
                name = "GLFW-b";
                owner = "lamdu";
                rev = "506abf792cfd98f9a4e6d0bc526b74f848dc413e";
                hash = "sha256-xkL11JjQXG62xTE4sgCIU+kxQCPIJ4/j6aOrXns+oPE=";
              }
            );

            bindings-GLFW = appendConfigureFlag "-fExposeNative" (
              doJailbreak (
                callGH hfinal {
                  name = "bindings-GLFW";
                  owner = "lamdu";
                  rev = "28c1e5444367dd06f460af6604de96e4d795b019";
                  hash = "sha256-/sryAaGx949gI4DclhtqRaIu5nGexDmKjHsVrwigCYs=";
                  fetchSubmodules = true;
                }
              )
            );

            hypertypes = doJailbreak (
              callGH hfinal {
                name = "hypertypes";
                owner = "lamdu";
                rev = "d99cf72533f3b5a2b5fe359d60000252655c3fe5";
                hash = "sha256-Sw2OzRjEsxUsnrdCykXVLRaW9GFA6Dgr5lHDl/PrUCM=";
              }
            );

            hypertypes-ast = callGH hfinal {
              name = "hypertypes-ast";
              owner = "lamdu";
              rev = "315caafd5394e53034a5e74cb86832c02e013112";
              hash = "sha256-T3YZfkzdmfs9/i6i+LMZIZLqaUYz4H51T0xceIUoOSs=";
            };

            graphics-drawingcombinators = doJailbreak (
              callGH hfinal {
                name = "graphics-drawingcombinators";
                owner = "lamdu";
                rev = "39500dd189b0676468848d1f452ac31c7f0ec461";
                hash = "sha256-2IQJQ7wGblnCRgzRFz90vUsqs2YBthNlXEvZ1gkrlgA=";
              }
            );

            freetype2 = doJailbreak (
              callGH hfinal {
                name = "freetype2";
                owner = "lamdu";
                rev = "f59a2ab94621364db78a50fdd23c2b11e773a503";
                hash = "sha256-HJzsbDgI+vOHavAyfn+P4g9sAJhynR/8Vg9hkLklRl8=";
              }
            );

            freetype-gl = doJailbreak (
              callGH hfinal {
                name = "freetype-gl";
                owner = "lamdu";
                repo = "FreetypeGL";
                rev = "18ca298d8fd48ad18f75264553b57714bf070c77";
                hash = "sha256-PGcCI21gUUo54PZGi1Ca5M9FbXLZUb4O74Ve0P1dR7A=";
              }
            );

            inline-js-core = doJailbreak (
              callGH hfinal {
                name = "inline-js-core";
                owner = "tweag";
                repo = "inline-js";
                rev = "8512b09d2c0533a41d5d2aef182b11a58c420c10";
                hash = "sha256-Hgiq8LJKLLpuMwmjlF3IeHTW2qBipMV6Q7up+mVKlVA=";
                subdir = "inline-js-core";
              }
            );

            Lamdu =
              overrideCabal
                (old: {
                  testToolDepends = (old.testToolDepends or [ ]) ++ [ pkgs.nodejs ];
                  buildTools = (old.buildTools or [ ]) ++ [ pkgs.makeWrapper ];
                  postInstall = (old.postInstall or "") + ''
                    wrapProgram $out/bin/lamdu \
                      --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.nodejs ]}
                  '';
                })
                (
                  disableLibraryProfiling (
                    dontHaddock (doJailbreak (hfinal.callCabal2nix "Lamdu" lamduSrc { }))
                  )
                );
          };
        };
    in
    {
      packages = forAllSystems (
        system:
        let
          haskellPackages = mkHaskellPackages system;
        in
        {
          default = haskellPackages.Lamdu;
          lamdu = haskellPackages.Lamdu;
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          haskellPackages = mkHaskellPackages system;
        in
        {
          default = haskellPackages.shellFor {
            packages = p: [ p.Lamdu ];
            withHoogle = false;
            nativeBuildInputs = [
              pkgs.cabal-install
              pkgs.haskell.packages.ghc910.haskell-language-server
              pkgs.hlint
              pkgs.hpack
              pkgs.nodejs
              pkgs.pkg-config
            ];
          };
        }
      );
    };
}
