## 0.0.1

Initial release.

- `GrinWalletBackend` and `GrinWalletApi`, the interfaces of a Grin wallet
  backend: wallets, balances, scanning, history, Slatepack sends and
  invoices, direct HTTP sends, cancel and repost, and payment proofs.
- Typed models, wallet events and a sealed `GrinException` hierarchy.
- `parseGrin` and `formatGrin` for exact `BigInt` nanogrin amounts.
- Pure Dart with no runtime dependencies, so it also compiles for the web.
