{ inputs }:
final: prev:
let
  inherit (builtins) mapAttrs hasAttr;

  inherit (prev)
    lib
    stdenv
    callPackage
    runCommandLocal
    ;

  inherit (prev.stdenv.hostPlatform) system;

  # Prevent rebuild of huge packages when the overlay is applied on different
  # pkgs revisions.
  pinnedNixosUnstable = import inputs.unstable {
    inherit system;
    config.allowUnfree = true;
  };
  pinnedNixpkgsUnstable = import inputs.nixpkgs {
    inherit system;
    config.allowUnfree = true;
  };

  flakePackages = builtins.mapAttrs (
    _: outputs:
    let
      packages = outputs.packages;
    in
    if hasAttr system packages then packages.${system} else { }
  ) (import ../deps/flakes);

  sources = import ../deps/non-flakes;

  spockLangSkills = callPackage ./by-name/spock-lang/skills.nix {
    src = sources.spock;
  };

  overrideSources =
    names:
    prev.lib.genAttrs names (
      name:
      prev.${name}.overrideAttrs {
        src = sources.${name};
      }
    );

  # There is currently no custom font package, so this function is unused.

  # makeFont =
  #   name:
  #   { pattern }:
  #   stdenv.mkDerivation {
  #     inherit name;

  #     src = sources.${name};

  #     dontBuild = true;

  #     installPhase = ''
  #       fontDir=$out/share/fonts/truetype
  #       mkdir -p $fontDir
  #       ls
  #       cp ${pattern} $fontDir
  #     '';
  #   };

  makeZshPlugin =
    name: meta:
    runCommandLocal name
      {
        inherit meta;
      }
      ''
        cp -r ${sources.${name}} $out
      '';

  customZshPlugins = mapAttrs makeZshPlugin {
    "zsh-auto-notify" = {
      description = "ZSH plugin that automatically sends out a notification when a long running task has completed.";
      homepage = "https://github.com/MichaelAquilina/zsh-auto-notify";
    };
    "zsh-fzy" = {
      description = "Use the fzy fuzzy-finder in Zsh";
      homepage = "https://github.com/aperezdc/zsh-fzy";
    };
    "zsh-nix-shell" = {
      description = "zsh plugin that lets you use zsh in nix-shell shells.";
      homepage = "https://github.com/chisui/zsh-nix-shell";
    };
    "zsh-fast-syntax-highlighting" = {
      description = "Feature-rich syntax highlighting for ZSH";
      homepage = "https://github.com/zdharma-continuum/fast-syntax-highlighting";
    };
    "zsh-history-filter" = {
      description = "Zsh plugin to filter out some commands from being added to you history";
      homepage = "https://github.com/MichaelAquilina/zsh-history-filter";
    };
  };
in
{
  customPackages = {
    # pinned packages from external flakes
    # Is it better to declare these as custom packages?
    epubinfo = flakePackages.epubinfo.default;
    squasher = flakePackages.squasher.default;

    capnp-ls = lib.mkIf (flakePackages ? capnp-ls) flakePackages.capnp-ls.default;

    # a custom wrapper for existing packages
    d2-format = callPackage ./by-name/d2-format { };

    # a variant of existing packages in nixpkgs
    ffmpeg-qsv = pinnedNixosUnstable.callPackage ./by-name/ffmpeg/qsv.nix { };

    # unpackaged in nixpkgs
    spock-lang = callPackage ./by-name/spock-lang {
      src = sources.spock;
      skills = spockLangSkills;
    };
    spock-lang-skills = spockLangSkills;
    # h5i = callPackage ./by-name/h5i { };
  };

  customDataPackages = {
    # data packages
    wordnet-sqlite = callPackage ./by-name/wordnet-sqlite { inherit sources; };
  };

  # Explicitly declare as custom packages.
  inherit customZshPlugins;
  # inherit customFontPackages;

  inherit (inputs.nixos-unstable-small.legacyPackages.${system}) zizmor;

  handlr-regex = prev.handlr-regex.overrideAttrs {
    patches = [
      ./patches/handlr-regex/shared-mime-info-2.5.patch
    ];
  };
}
