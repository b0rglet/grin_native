{
  description = "Build the Grin wallet library with dnix";

  inputs.dnix.url = "github:b0rglet/dnix/175a1c5908818a01d03eab444d3e40da88cbfe76";

  outputs = { self, dnix, ... }: dnix.lib.package {
    src = self;
    config = ./dnix.json;
  };
}
