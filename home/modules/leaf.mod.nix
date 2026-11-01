{ self, ... }:

{
  perSystem =
    { pkgs, ... }:
    {
      # Use the upstream Apple Silicon release without rebuilding MuPDF.
      packages.leaf = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
        pname = "leaf";
        version = "0.21.2";

        src = pkgs.fetchurl {
          url = "https://github.com/DeepanshuMishraa/leaf/releases/download/v${finalAttrs.version}/leaf-aarch64-apple-darwin.tar.gz";
          hash = "sha256-E7BI/epu/fNNsanDGEFUTTL5Djb/oGIlJcaWybtP9Tg=";
        };

        sourceRoot = ".";
        dontConfigure = true;
        dontBuild = true;
        # Preserve the upstream Mach-O executable and its signature.
        dontFixup = true;

        installPhase = ''
          runHook preInstall
          install -Dm755 leaf "$out/bin/leaf"
          install -Dm644 LICENSE "$out/share/licenses/leaf/LICENSE"
          runHook postInstall
        '';

        doInstallCheck = true;
        installCheckPhase = ''
          runHook preInstallCheck
          test "$("$out/bin/leaf" version)" = "leaf ${finalAttrs.version}"
          "$out/bin/leaf" --help > /dev/null
          runHook postInstallCheck
        '';

        meta = {
          description = "Terminal document reader and diff reviewer with a Rex plugin";
          homepage = "https://github.com/DeepanshuMishraa/leaf";
          license = pkgs.lib.licenses.mit;
          platforms = [ "aarch64-darwin" ];
          mainProgram = "leaf";
        };
      });
    };

  flake.homeModules.leaf =
    { lib, pkgs, ... }:
    let
      leaf = self.packages.${pkgs.stdenv.hostPlatform.system}.leaf;
      rex = self.packages.${pkgs.stdenv.hostPlatform.system}.rex-cli;
      rexNoAutostart = pkgs.writeShellScript "rex-no-autostart" ''
        exec ${lib.meta.getExe rex} --autostart=false "$@"
      '';
    in
    {
      imports = [ self.homeModules.rex ];
      home.packages = [ leaf ];

      # Leaf manages its Lua plugin and its marked block in the writable init.lua.
      home.activation.installLeafRexPlugin = lib.hm.dag.entryAfter [ "initRexConfig" ] ''
        $DRY_RUN_CMD env LEAF_REX=${rexNoAutostart} ${lib.meta.getExe leaf} rex install
      '';
    };
}
