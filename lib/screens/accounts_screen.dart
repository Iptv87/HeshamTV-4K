import 'package:flutter/material.dart';
import '../models/xtream_account.dart';
import '../theme/app_theme.dart';

class AccountsScreen extends StatefulWidget {
  final List<XtreamAccount> accounts;
  final int activeIndex;
  final ValueChanged<int> onSelect;
  final ValueChanged<XtreamAccount> onAdd;

  const AccountsScreen({super.key, required this.accounts, required this.activeIndex, required this.onSelect, required this.onAdd});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final nameCtrl = TextEditingController();
  final hostCtrl = TextEditingController(text: 'http://');
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('إضافة حساب Xtream', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الحساب', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: hostCtrl, decoration: const InputDecoration(labelText: 'Host (http://...:port)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: userCtrl, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.goldFocus, foregroundColor: Colors.black),
                  onPressed: () {
                    if (hostCtrl.text.isEmpty || userCtrl.text.isEmpty || passCtrl.text.isEmpty) return;
                    widget.onAdd(XtreamAccount(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: nameCtrl.text.isEmpty ? 'حسابي' : nameCtrl.text,
                      host: hostCtrl.text,
                      username: userCtrl.text,
                      password: passCtrl.text,
                    ));
                    nameCtrl.clear();
                    userCtrl.clear();
                    passCtrl.clear();
                  },
                  child: const Text('حفظ وتسجيل الدخول'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: ListView.builder(
              itemCount: widget.accounts.length,
              itemBuilder: (_, i) {
                final a = widget.accounts[i];
                return ListTile(
                  title: Text(a.name),
                  subtitle: Text('${a.status} · ينتهي ${a.expDate}'),
                  trailing: i == widget.activeIndex ? const Chip(label: Text('نشط الآن')) : null,
                  onTap: () => widget.onSelect(i),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
