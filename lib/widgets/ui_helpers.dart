import 'dart:async';
import 'package:flutter/material.dart';

import '../main.dart';
import '../screens/auth/login_screen.dart';
import '../services/auth_service.dart';

// ───────────── WARNA GLOBAL ─────────────
const pink = Color(0xFFEC4899);
const pink2 = Color(0xFFF472B6);
const soft = Color(0xFFFCE7F3);

// ───────────── HELPER STRUKTUR & UTILITY ─────────────
BoxDecoration card() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  boxShadow: const [
    BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
  ],
);

String rp(int n) =>
    'Rp ${n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

// ───────────── HELPER WIDGET & NAVIGATION ─────────────
PreferredSizeWidget subBar(String t) => AppBar(
  backgroundColor: Colors.transparent,
  title: Text(t, style: const TextStyle(fontWeight: FontWeight.w800, color: pink)),
);

Widget secTitle(String t) => Padding(
  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
  child: Text(t, style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
);

Widget navRow(IconData i, String t, String s, VoidCallback f) => Bouncy(
  onTap: f,
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(12)),
          child: Icon(i, color: pink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(s, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: pink2),
      ],
    ),
  ),
);

Widget PButton(
    String title,
    FutureOr<bool> Function() onTap, {
      IconData? icon,
      bool outline = false,
    }) {
  return Bouncy(
    onTap: () async {
      await onTap();
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: outline ? Colors.transparent : pink,
        borderRadius: BorderRadius.circular(16),
        border: outline ? Border.all(color: pink, width: 1.5) : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: outline ? pink : Colors.white, size: 20),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: TextStyle(
              color: outline ? pink : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    ),
  );
}

void open(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));

Future<void> doLogout(BuildContext c) async {
  await AuthService.logout();
  app.resetPersonal();
  if (c.mounted) {
    Navigator.pushAndRemoveUntil(c, MaterialPageRoute(builder: (_) => const Login()), (r) => false);
  }
}