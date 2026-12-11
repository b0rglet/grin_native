# grin

A backend-neutral Dart API for a [Grin](https://grin.mw) wallet.

It includes:

- `GrinWalletBackend` for creating, restoring, opening, deleting and
  validating wallets
- `GrinWalletApi` for balances, scans, transactions, Slatepack exchanges,
  invoices, direct HTTP sends, cancellation, reposting and payment proofs
- typed models, wallet events, and a sealed `GrinException` hierarchy
- `parseGrin` and `formatGrin` for exact `BigInt` nanogrin amounts

The package is pure Dart with no runtime dependencies, so it runs anywhere
Dart does, including the web. Use it for code that works with any wallet
backend, and for backends and test fakes that implement one.

```dart
import 'package:grin/grin.dart';

Future<String> addressFor(
  GrinWalletBackend backend,
  GrinWalletConfig config,
) async {
  final wallet = await backend.open(config: config, password: 'password');
  try {
    return (await wallet.getAddress()).slatepackAddress;
  } finally {
    await wallet.close();
  }
}
```

## Native backend

[grin_native](https://pub.dev/packages/grin_native) implements this API over
the Grin wallet Rust crates. It carries the same API in its own library and
does not depend on this package, so an app that uses grin_native imports
`package:grin_native/grin_native.dart` alone.

## License

MIT. See `LICENSE`.
