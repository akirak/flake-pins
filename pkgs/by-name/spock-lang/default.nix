{
  lib,
  rustPlatform,
  pkg-config,
  aws-lc,
  sqlite,
  src,
  skills,
}:
let
  pname = "spock";
  version = "0.22.0";
in
rustPlatform.buildRustPackage {
  inherit pname version src;

  cargoHash = "sha256-vIewHx8K5/l3HVPgD/2Ld+ctPhQzF/Fdq5B3fbcMjzw=";

  cargoBuildFlags = [
    "-p"
    "spock-cli"
  ];

  env = {
    AWS_LC_SYS_USE_SYSTEM = true;
    LIBSQLITE3_SYS_USE_PKG_CONFIG = true;
    CARGO_PROFILE_RELEASE_DEBUG = "0";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    sqlite
  ];

  passthru = {
    inherit skills;
  };

  # The workspace test suite requires external solvers and GPU hardware.
  doCheck = false;

  meta = {
    description = "Modern, statically typed, natively compiled model checking and proof language";
    homepage = "https://github.com/leostera/spock";
    changelog = "https://github.com/leostera/spock/blob/v${version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "spock";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];
  };
}
