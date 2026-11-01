{ inputs, ... }:

{
  perSystem =
    { pkgs, ... }:
    {
      checks = {
        lint =
          pkgs.runCommandLocal "lint"
            {
              nativeBuildInputs = [
                pkgs.statix
                pkgs.deadnix
                pkgs.nixfmt
              ];
            }
            ''
              cd ${inputs.self}
              statix check .
              deadnix --fail .
              find . -name '*.nix' -exec nixfmt --check {} +
              touch $out
            '';

        lua =
          pkgs.runCommandLocal "check-lua"
            {
              nativeBuildInputs = [ pkgs.luajit ];
            }
            ''
              cd ${inputs.self}
              find . -name '*.lua' -print0 | while IFS= read -r -d "" file; do
                luajit -b "$file" /dev/null
              done
              touch $out
            '';

        python =
          pkgs.runCommandLocal "check-python"
            {
              nativeBuildInputs = [ pkgs.python3 ];
            }
            ''
              cd ${inputs.self}
              export PYTHONPYCACHEPREFIX="$TMPDIR/pycache"
              find . -name '*.py' -print0 | while IFS= read -r -d "" file; do
                python3 -m py_compile "$file"
              done
              touch $out
            '';

        json =
          pkgs.runCommandLocal "check-json"
            {
              nativeBuildInputs = [ pkgs.jq ];
            }
            ''
              cd ${inputs.self}
              find . \( -name '*.json' -o -name '.watchmanconfig' \) -print0 | while IFS= read -r -d "" file; do
                jq empty "$file"
              done
              touch $out
            '';
      };
    };
}
