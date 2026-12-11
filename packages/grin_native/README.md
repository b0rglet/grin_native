# grin_native

A [Grin](https://grin.mw) wallet for Dart and Flutter. The package contains
the wallet API, its models and exceptions, and a native backend built from
the Grin wallet Rust crates. A Dart build hook compiles the Rust library from
source and bundles it as a code asset, so there is no plugin registration and
no prebuilt binary to download.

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

- [rustup](https://rustup.rs). The build uses the toolchain pinned in
  `rust/rust-toolchain.toml` (Rust 1.99.1), which rustup installs with its
  targets.
- `git`, which cargo uses to fetch the Grin crates over HTTPS.
- The platform's native toolchain: the Android NDK, Xcode for iOS and macOS,
  Visual Studio's C++ tools on Windows, or a C compiler on Linux.

The first build compiles the Grin crates and takes several minutes. Later
builds reuse cargo's output.

Supported targets: Android (arm, arm64, x64), iOS (device and simulator),
macOS, Linux and Windows (x64 and arm64). The web is not supported.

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

The build hook reads two booleans under `hooks.user_defines.grin_native` in
the application's root `pubspec.yaml`:

```yaml
hooks:
  user_defines:
    grin_native:
      # Build and bundle nothing, for an app that depends on this package
      # but has no Grin wallets. Calls into the backend then fail.
      enabled: false
```

- `enabled` (default `true`): set it to `false` to skip the native build.
- `test_utils` (default `false`): exports the functions that
  `package:grin_native/testing.dart` uses to mine blocks on an in-process
  test chain. Use it only for tests, never in an application.

## Libraries

- `package:grin_native/grin_native.dart`: the API and the native backend.
  Applications import this one.
- `package:grin_native/grin.dart`: the API without the backend.
- `package:grin_native/testing.dart`: `GrinTestChain`, which creates wallets
  on an in-process chain and mines blocks for them. It needs `test_utils`.
- `package:grin_native/codec.dart`: the JSON decoding the backend uses.
  Applications do not need it.

## License

MIT. See `LICENSE`. The Grin crates that the build hook compiles into the
library are Apache-2.0, so an application that ships it includes their
license as well.
