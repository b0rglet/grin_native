# grin_native

A [Grin](https://grin.mw) wallet for Dart and Flutter. The package contains
the wallet API, its models and exceptions, and a native backend built from
the Grin wallet Rust crates. A Dart build hook uses
[dnix](https://pub.dev/packages/dnix) to download or build the library
and bundle it as a code asset. No plugin registration is needed.

You can also [build directly with Cargo](#build-options).

The Rust crates come from
[cypherstack/grin-wallet](https://github.com/cypherstack/grin-wallet), with
Grin core from [cypherstack/grin](https://github.com/cypherstack/grin), at the
revision pinned in `rust/Cargo.toml`.

## Features

- Create, restore, open and delete wallets; generate and validate recovery
  phrases; change the password.
- Balances, transaction history and chain height, with scanning and
  rescanning that report progress and can be cancelled.
- Slatepack sends (S1, S2, S3) and invoices (I1, I2, I3), with optional
  recipient encryption, and decoding a Slatepack with or without a wallet.
- Direct HTTP sends. Node and HTTP connections can go through a SOCKS5
  proxy such as Tor, which also reaches `.onion` nodes.
- Fee estimates, cancelling and reposting transactions, and exporting and
  verifying payment proofs.
- Slatepack address validation and node connection checks.

Wallet calls are serialized per wallet and run outside the calling isolate.
Native handles are closed deterministically, with a finalizer as a fallback.

## Requirements

The default build downloads the native release on first use. dnix checks
the library's SHA-256 against `dnix.lock` before bundling it and reuses a
verified copy on later builds. This mode needs no local Rust or Nix setup.

The package supports Android API 21+ (arm, arm64, x64), iOS 13+ (14+ on
arm64 simulators), macOS 11+, Linux with glibc 2.28+ and Windows. All three
desktop platforms support x64 and arm64. The web is not supported.

dnix builds the Windows DLL with MSVC on x64 and GNU LLVM on arm64.
On Windows arm64 the `ring` build script requires the GNU-style Clang
driver. Both DLLs expose the same C API.

## Usage

```dart
import 'package:grin_native/grin_native.dart';

Future<void> main() async {
  final wallet = await GrinWalletClient.open(
    config: const GrinWalletConfig(
      walletDir: '/data/grin/main',
      network: GrinNetwork.mainnet,
      nodeUrl: 'https://grinnode.example.com:3413',
    ),
    password: 'password',
  );
  try {
    final balance = await wallet.getBalance();
    print(formatGrin(balance.amountCurrentlySpendable));
  } finally {
    await wallet.close();
  }
}
```

`GrinWalletClient` implements `GrinWalletApi`. Code that should not depend on
the native backend can take a `GrinWalletBackend` and be given a
`GrinNativeBackend`, or a fake in tests. Amounts are exact `BigInt` nanogrin;
`parseGrin` and `formatGrin` convert them to and from text.

The example app in `example/` opens a testnet wallet through the native
library.

## Build options

To build from source, set `build` in the application's root `pubspec.yaml`.
Use this mode when testing a commit before its native release is published.

```yaml
hooks:
  user_defines:
    grin_native:
      build: source
```

- `prebuilt` (default) downloads the release named by `dnix.lock`.
- `source` builds with Nix and checks the result against the same lock.
- `dev` builds with Nix and skips the hash and Xcode version checks while
  you edit Rust code.
- `cargo` runs a local `cargo build --release --locked --lib` using
  [rustup](https://rustup.rs), the version in `rust/rust-toolchain.toml`
  and the platform's native toolchain. It skips dnix downloads, Nix and
  `dnix.lock` verification. Pub still resolves the dnix Dart dependency.

To use a mirror in `prebuilt` mode, set `mirror` under `grin_native` to a
URL such as `https://mirror.example/grin_native/{tag}/{asset}`. dnix still
checks the downloaded file against `dnix.lock`.

Source and development builds need [Nix](https://nixos.org/download/) on
Linux, an Apple Silicon Mac or WSL2 on Windows. Apple targets need macOS
with Xcode (27.0 for verified builds). Android targets need an x64 Linux
host or an Apple Silicon Mac. The optional `wsl_distribution` setting
selects a WSL2 distribution.

Set `enabled: false` under `grin_native` to skip the native build entirely.
Calls into the backend then fail.

This repository's workspace sets `test_utils: true` for its in-process
test chain. This setting takes precedence over `build` and enables Cargo's
`test-utils` feature. Leave it off in applications so the library excludes
the `grin_test_*` functions.

### Maintaining the native release

Run these commands in `packages/grin_native` after `dart pub get` at the
workspace root. Use plain `dart` so the tools run without the build hook.

```sh
dart tool/update_lock.dart
dart tool/verify_release.dart android
```

The first command builds all targets on an Apple Silicon Mac with the
pinned Xcode. Stage new Rust files first so Nix can see them, then commit
`dnix.lock` with the source change. The second command checks one platform
or target triple. The native workflow runs when the Rust sources, native
configuration, package manifest or workflow change. It compares builds
across hosts and publishes the matching release on a push to `main`.
A manual run verifies the builds without publishing.

Before publishing `grin_native` to pub.dev, confirm that the
[GitHub releases](https://github.com/cypherstack/grin_native/releases)
include `native-<release>` for the `release` value in `dnix.lock`. The
default build needs those files.

When upgrading dnix, update the hosted dependency and pin its release
commit in both `flake.nix` and `.github/workflows/native.yml`. Run
`nix flake lock` in this package before rebuilding. The Rust build scripts
use libgit2 and zlib from `rust.hostLibraries` in `dnix.json`, so the
published sources also work without a hidden Cargo configuration file.

## Libraries

- `package:grin_native/grin_native.dart`: the API and the native backend.
  Applications import this one.
- `package:grin_native/grin.dart`: the API without the backend.
- `package:grin_native/testing.dart`: `GrinTestChain`, which creates wallets
  on an in-process chain and mines blocks for them. It needs `test_utils`.
- `package:grin_native/codec.dart`: the JSON decoding the backend uses.
  Applications do not need it.

## License

MIT. See `LICENSE`. The Grin crates compiled into the library are Apache-2.0,
so an application that ships it includes their license as well.
