## 0.0.2

- Download the prebuilt Rust library with dnix and verify it against
  `dnix.lock` by default. Set `mirror` to use a different download location.
- Use `build: source` for a verified Nix build, `build: dev` for local
  changes, or `build: cargo` for a Cargo release. Set `test_utils: true`
  for the in-process test chain.

## 0.0.1

Initial release.

- `GrinWalletClient`, a native Grin wallet over the grin-ffi Rust library,
  and `GrinNativeBackend`, which creates, restores, opens and deletes wallets
  behind the `GrinWalletBackend` interface.
- The wallet API with its typed models, a sealed `GrinException` hierarchy,
  wallet events, and `parseGrin` and `formatGrin` for exact nanogrin
  amounts.
- Scanning with progress and cancellation, balances, history and chain
  height.
- Slatepack sends and invoices, recipient encryption, direct HTTP sends,
  SOCKS5 proxy support, fee estimates, cancel and repost, and payment proof
  export and verification.
- A build hook that compiles the Rust library for Android, iOS, macOS, Linux
  and Windows, with the `enabled` and `test_utils` user-defines.
- `package:grin_native/testing.dart`, for tests on an in-process chain.
