# Grin for Dart

Dart and Flutter packages for [Grin](https://grin.mw) wallets.

| Package | Source | |
|---|---|---|
| [grin_native](https://pub.dev/packages/grin_native) | [`packages/grin_native`](packages/grin_native) | A native Grin wallet backend. A Dart build hook uses [dnix](https://github.com/cypherstack/dnix) to bundle the Rust library as a code asset. The package includes the wallet API, models and exceptions. |
| [grin](https://pub.dev/packages/grin) | [`packages/grin`](packages/grin) | The same wallet API as a pure Dart package with no native code, for code and test fakes that should not depend on a backend. |

An application that uses Grin wallets depends on `grin_native` alone.

The Rust crates come from
[cypherstack/grin-wallet](https://github.com/cypherstack/grin-wallet), with
Grin core from [cypherstack/grin](https://github.com/cypherstack/grin).

## Development

The repository is a pub workspace. `dart pub get` at the root resolves both
packages, the example app and the test consumer. `dart run tool/ci.dart`
runs the checks: the Rust tests and lints, the bindings check, and both
packages' analysis and tests.

The workspace sets `test_utils: true` to build the test chain with Cargo.
For the Cargo and dnix build modes and instructions for updating release hashes,
see [the native package](packages/grin_native/README.md#build-options).

To check the exports of existing dnix binaries, put LLVM's `llvm-nm` and
`llvm-readobj` on `PATH` and run from the repository root.

```sh
dart tool/ci.dart --dnix-symbols
```

This checks every library listed in `dnix.lock` under
`packages/grin_native/.dart_tool/dnix/` after `update_lock.dart`. To check
a subset, pass one or more files or directories after `--dnix-symbols`.
The command runs only the export check. Each library must export 37
standard `grin_*` symbols and no `grin_test_*` symbols.

## License

MIT. See `LICENSE`.
