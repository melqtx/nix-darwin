{ ... }:

{
  perSystem =
    { pkgs, ... }:
    {
      packages.pi-coding-agent = pkgs.callPackage (
        {
          buildNpmPackage,
          fetchurl,
          jq,
          lib,
        }:
        let
          inherit (lib.meta) getExe;
        in
        buildNpmPackage (finalAttrs: {
          pname = "pi-coding-agent";
          version = "1.10.0";

          src = fetchurl {
            url = "https://registry.npmjs.org/@earendil-works/pi-coding-agent/-/pi-coding-agent-${finalAttrs.version}.tgz";
            hash = "sha256-qLbw4FqjDYagEVH66hpVcbiUeD+0wq78GBAFoRnyp/Q=";
          };

          # The npm tarball no longer ships a shrinkwrap; use the upstream release
          # lockfile, promote pi-coding-agent to root, fill sibling integrity
          # hashes, and drop devDependencies.
          postPatch =
            let
              installPackageLock = fetchurl {
                url = "https://github.com/earendil-works/pi/releases/download/v${finalAttrs.version}/pi-coding-agent-install-package-lock.json";
                hash = "sha256-LyUOuznCrq/y6byk9EjvILnxK7Fegj1itzsydmFYTi4=";
              };
            in
            /* bash */ ''
              ${getExe jq} '
                .name = "@earendil-works/pi-coding-agent" |
                .packages[""] = ((.packages["node_modules/@earendil-works/pi-coding-agent"] | del(.resolved, .integrity)) + { name: "@earendil-works/pi-coding-agent" }) |
                del(.packages["node_modules/@earendil-works/pi-coding-agent"]) |
                .packages["node_modules/@earendil-works/pi-agent-core"].integrity = "sha512-dxsOeeJIWmTJyWPFvQkfCZcQCLlmqcmRRNnxjzJ6RbgedqqPqs1XfxyXgKd1zllgk7oXAk54Iw6tFb+1F6GC5g==" |
                .packages["node_modules/@earendil-works/pi-ai"].integrity = "sha512-hLqgzg3X5kNHgNAHo38LX/er0U3nDpsoO/bWRpGu79LcHzXv95oN1kuGx3xJBBIOu4TdEWhbZ0os2Bz7DEon8g==" |
                .packages["node_modules/@earendil-works/pi-codemode"].integrity = "sha512-IRnv8LrzH/6W7Eb84MZpOMZiMazBX6BrOvOeOGOoFVF09Aan7nAvv4RuFJ68PB33Jpt+GeZsdWKLqdA0ymXXBA==" |
                .packages["node_modules/@earendil-works/pi-mcp"].integrity = "sha512-GI0f3pUrA1i2wk3kVlMslHeRwc+euBygW2EiZTWrUxRdRxgVZUSy4Z8sq87YwDpzYnUd0y22Atmm9ZGvzQJyVA==" |
                .packages["node_modules/@earendil-works/pi-schema"].integrity = "sha512-G3moKAoiX9rrv6OXdT4JFyOuzJB7rqbqWE2iYFS+gu0brg+vttdL3iitEoTqztcmPBVMHwtmCSt0fDE1f7WCBQ==" |
                .packages["node_modules/@earendil-works/pi-telemetry"].integrity = "sha512-70R8gy/oSRns1e58w1JJQiQjOtWcUdd7+uw5JJmtwRXkPZRsQGsJsmrZVs2qzlzadUKv8eNS9H7E4odUTXIqHw==" |
                .packages["node_modules/@earendil-works/pi-tui"].integrity = "sha512-EGXnXCExtIJ8Zl0VjSyeFz64rJ7Zu4Myheknr53R2AsfcPOrnoKbC1NlrNFK5H92B8S9SInXbOQVCMOWcsPIdg=="
              ' ${installPackageLock} > package-lock.json

              ${getExe jq} 'del(.devDependencies)' package.json > package.json.tmp
              mv package.json.tmp package.json
            '';

          npmDepsHash = "sha256-irDoJXumqM5UErvNbtlDn9TWz7aGOYyD6Pk94/tsYHg=";
          dontNpmBuild = true;

          meta.mainProgram = "pi";
        })
      ) { };
    };
}
