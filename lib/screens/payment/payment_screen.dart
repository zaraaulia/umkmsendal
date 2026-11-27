import 'package:flutter/material.dart';

import '../../widgets/ui_helpers.dart';
import '../../main.dart';
import '../cart/checkout_screen.dart'; // Tempat 'wallets' tersimpan

const payIcons = {
  'GoPay': Icons.account_balance_wallet,
  'OVO': Icons.account_balance_wallet_outlined,
  'DANA': Icons.payments,
  'QRIS': Icons.qr_code_2,
  'Transfer ke Admin': Icons.account_balance,
};

const payColors = {
  'GoPay': Color(0xFF00AA13),
  'OVO': Color(0xFF4C2A86),
  'DANA': Color(0xFF118EEA),
  'QRIS': Color(0xFFEE4D2D),
  'Transfer ke Admin': Color(0xFF6366F1),
};

class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: subBar('Metode Pembayaran'),
    body: ListenableBuilder(
      listenable: app,
      builder: (_, __) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Ketuk metode untuk menjadikannya utama. Metode utama otomatis terpilih saat checkout.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          for (final k in payIcons.keys)
            Builder(builder: (_) {
              final wallet = wallets.containsKey(k);
              final on = app.linked.contains(k);
              final main = app.payPref == k;

              return Bouncy(
                onTap: () {
                  if (wallet && !on) {
                    toast(c, 'Aktifkan $k dulu');
                  } else {
                    app.update(() => app.payPref = k);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: main ? soft : Colors.white,
                    border: Border.all(color: main ? pink : Colors.black12, width: 1.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: payColors[k]!.withOpacity(.12), borderRadius: BorderRadius.circular(10)),
                        child: Icon(payIcons[k], color: payColors[k]),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(k == 'Transfer ke Admin' ? 'Transfer Bank' : k, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(
                              wallet
                                  ? (on ? 'Aktif • Bayar lewat aplikasi $k' : 'Tidak aktif')
                                  : (k == 'QRIS' ? 'Pindai QR langsung' : 'Transfer ke rekening Admin'),
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      if (wallet)
                        sbtn(on ? 'Nonaktifkan' : 'Aktifkan', () {
                          app.update(() {
                            if (on) {
                              app.linked.remove(k);
                              if (app.payPref == k) app.payPref = 'QRIS';
                            } else {
                              app.linked.add(k);
                            }
                          });
                        }),
                      const SizedBox(width: 6),
                      Icon(main ? Icons.check_circle : Icons.circle_outlined, color: main ? pink : Colors.black26),
                    ],
                  ),
                ),
              );
            }),
          const Text(
            'Pembayaran dilakukan lewat aplikasi e-wallet / transfer, lalu unggah bukti bayar untuk diverifikasi Admin.',
            style: TextStyle(fontSize: 11, color: Colors.black45),
          ),
        ],
      ),
    ),
  );
}