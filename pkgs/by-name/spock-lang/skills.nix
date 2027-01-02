{
  lib,
  stdenvNoCC,
  src,
}:
stdenvNoCC.mkDerivation {
  pname = "spock-lang-skills";
  version = "0.22.0";

  inherit src;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -R "${src}/skills" "$out/skills"
    runHook postInstall
  '';

  meta = {
    description = "Agent skills for the Spock language";
    homepage = "https://github.com/leostera/spock";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
