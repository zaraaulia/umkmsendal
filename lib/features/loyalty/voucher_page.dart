import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../main.dart';
import '../../screens.dart';

class VoucherPage extends StatelessWidget {
  const VoucherPage({super.key});

  static const rewardTiers = [
    (cost: 100, value: 10000),
    (cost: 200, value: 25000),
    (cost: 400, value: 60000),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: subBar('Voucher & Poin'),
      body: ListenableBuilder(
        listenable: app,
        builder: (_, __) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildPointsHeader(),
            const SizedBox(height: 8),
            head('Tukar Poin'),
            ...rewardTiers.map((reward) => _buildRewardItem(context, reward.cost, reward.value)),
            head('Voucher Saya'),
            if (app.myVouchers.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Text(
                  'Belum ada voucher. Tukar poinmu di atas.',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            for (final entry in app.myVouchers.entries)
              _buildVoucherCodeTile(context, entry.key, entry.value),
            head('Kode Promo Umum'),
            for (final entry in promoCodes.entries)
              _buildVoucherCodeTile(context, entry.key, entry.value),
          ],
        ),
      ),
    );
  }

  Widget _buildPointsHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [pink, pink2]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(app.tier, style: const TextStyle(color: Colors.white70)),
          Text(
            '${app.points} Poin',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Dapat 1 poin setiap belanja Rp10.000, masuk setelah kamu menerima pesanan.',
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardItem(BuildContext context, int cost, int value) {
    final canRedeem = app.points >= cost;
    return box(
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: soft,
            child: Icon(Icons.card_giftcard, color: pink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Voucher ${rp(value)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '$cost poin',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          sbtn(
            canRedeem ? 'Tukar' : 'Poin kurang',
                () {
              final code = app.redeem(cost, value);
              toast(
                context,
                code == null
                    ? 'Poin belum cukup'
                    : 'Voucher $code berhasil didapat 🎉',
                secs: 3,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVoucherCodeTile(BuildContext context, String code, int discountValue) {
    final isUsed = app.usedCodes.contains(code);
    return box(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isUsed ? Colors.black12 : soft,
            child: Icon(
              Icons.confirmation_number,
              color: isUsed ? Colors.black38 : pink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(
                  isUsed ? 'Sudah dipakai' : 'Diskon ${rp(discountValue)} sekali pakai',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          if (!isUsed)
            sbtn('Salin', () {
              Clipboard.setData(ClipboardData(text: code));
              toast(context, 'Kode $code disalin. Tempel di keranjang.');
            }),
        ],
      ),
    );
  }
}