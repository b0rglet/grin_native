// ignore_for_file: avoid_print
import 'package:grin/grin.dart';

/// Reads a wallet's address and spendable balance through any backend, such
/// as grin_native's `GrinNativeBackend` or a fake in tests.
Future<void> describeWallet(
  GrinWalletBackend backend,
  GrinWalletConfig config,
  String password,
) async {
  final wallet = await backend.open(config: config, password: password);
  try {
    final address = await wallet.getAddress();
    final balance = await wallet.getBalance(refreshFromNode: false);
    print('Address: ${address.slatepackAddress}');
    print('Spendable: ${formatGrin(balance.amountCurrentlySpendable)} GRIN');
  } finally {
    await wallet.close();
  }
}

void main() {
  // Amounts are exact nanogrin.
  final amount = parseGrin('1.5');
  print('$amount nanogrin is ${formatGrin(amount)} GRIN');
}
