import 'package:flutter/material.dart';

import '../../widgets/ui_helpers.dart';
import '../../main.dart';
import 'add_product_screen.dart';

class AdminProducts extends StatelessWidget {
  const AdminProducts({super.key});

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Admin • Produk', style: TextStyle(fontWeight: FontWeight.w800, color: pink))),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => open(c, const AddProduct()),
      backgroundColor: pink,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Tambah Produk'),
    ),
    body: ListenableBuilder(
      listenable: app,
      builder: (_, __) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          for (final p in List.of(products))
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: card(),
              child: Row(
                children: [
                  ph(p, h: 56, w: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(rp(p.price), style: const TextStyle(color: pink, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: c,
                        builder: (d) => AlertDialog(
                          title: const Text('Hapus produk?'),
                          content: Text(p.name),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Batal')),
                            TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Hapus')),
                          ],
                        ),
                      );
                      if (ok == true) {
                        app.update(() {
                          products.remove(p);
                          app.cart.removeWhere((x) => x.id == p.id);
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          if (products.isEmpty)
            const Center(
              child: Padding(padding: EdgeInsets.all(32), child: Text('Belum ada produk.')),
            ),
        ],
      ),
    ),
  );
}