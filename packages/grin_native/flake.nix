{
  description = "Build the Grin wallet library with dnix";

  inputs.dnix.url = "github:cypherstack/dnix";

  outputs = { self, dnix, ... }:
    let
      forHosts = dnix.inputs.nixpkgs.lib.genAttrs dnix.lib.systems;
      builds = forHosts (system:
        let
          pkgs = dnix.inputs.nixpkgs.legacyPackages.${system};
          # grin_p2p's build script uses libgit2 and zlib. Cargo reports
          # dnix's fixed host to their C build scripts, so link the actual
          # host libraries from the pinned nixpkgs instead.
          src = pkgs.runCommand "grin-native-source" {} ''
            mkdir -p "$out"
            cp -R ${./rust} "$out/rust"
            chmod u+w "$out/rust/.cargo/config.toml"
            cat >> "$out/rust/.cargo/config.toml" <<EOF_CONFIG

            [target.x86_64-unknown-linux-musl.git2]
            rustc-link-lib = ["git2"]
            rustc-link-search = ["native=${pkgs.libgit2.lib}/lib"]

            [target.x86_64-unknown-linux-musl.z]
            rustc-link-lib = ["z"]
            rustc-link-search = ["native=${pkgs.zlib}/lib"]
            EOF_CONFIG
          '';
        in dnix.lib.package {
          inherit src;
          config = ./dnix.json;
        });
    in {
      packages = forHosts (system: builds.${system}.packages.${system});
      devShells = forHosts (system: builds.${system}.devShells.${system});
    };
}
