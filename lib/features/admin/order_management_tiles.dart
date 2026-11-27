import 'dart:io';
import 'package:flutter/material.dart';

// 1. Import state 'app' utama
import '../../main.dart';

// 2. Import model 'Order' (Ganti dari app_user.dart ke order_model.dart)
import '../../models/order_model.dart';

// 3. Import helper UI (card, rp, PButton, pill, field, toast)
import '../../widgets/ui_helpers.dart';

class VerifyPaymentTile extends StatelessWidget {
  final Order order;
  const VerifyPaymentTile(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verifikasi bayar #${order.id}\n${rp(order.total)} • ${order.method}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            order.items.map((p) => p.name).join(', '),
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          if (order.payProof != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(order.payProof!),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: PButton(
                  'Verifikasi',
                      () async {
                    app.update(() {
                      app.escrow += order.total;
                      order.status = 'Dikemas';
                    });
                    return true;
                  },
                  icon: Icons.check_circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PButton(
                  'Tolak',
                      () async {
                    app.update(() {
                      order.payProof = null;
                      order.status = 'Menunggu Pembayaran';
                    });
                    return true;
                  },
                  icon: Icons.close,
                  outline: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ShipOrderTile extends StatefulWidget {
  final Order order;
  const ShipOrderTile(this.order, {super.key});

  @override
  State<ShipOrderTile> createState() => _ShipOrderTileState();
}

class _ShipOrderTileState extends State<ShipOrderTile> {
  static const availableCouriers = ['JNE', 'J&T', 'SiCepat', 'AnterAja', 'Pos Indonesia'];

  String _selectedCourier = availableCouriers.first;
  final _resiController = TextEditingController();

  @override
  void dispose() {
    _resiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kirim pesanan #${order.id}\n${rp(order.total)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            order.items.map((p) => p.name).join(', '),
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final courier in availableCouriers)
                pill(
                  courier,
                  sel: _selectedCourier == courier,
                  onTap: () => setState(() => _selectedCourier = courier),
                ),
            ],
          ),
          const SizedBox(height: 10),
          field(_resiController, hint: 'Nomor resi'),
          const SizedBox(height: 10),
          PButton(
            'Tandai Dikirim',
                () async {
              final resiText = _resiController.text.trim();
              if (resiText.length < 6) {
                toast(context, 'Isi nomor resi yang valid');
                return false;
              }
              app.update(() {
                order.courier = _selectedCourier;
                order.resi = resiText;
                order.status = 'Dikirim';
              });
              return true;
            },
            icon: Icons.local_shipping,
          ),
        ],
      ),
    );
  }
}