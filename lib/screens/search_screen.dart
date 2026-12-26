import 'package:flutter/material.dart';
import '../models/xtream_account.dart';
import '../services/xtream_api.dart';
import 'player_screen.dart';

class SearchScreen extends StatefulWidget {
  final XtreamAccount? account;
  const SearchScreen({super.key, this.account});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ctrl = TextEditingController();
  List<dynamic> allLive = [];
  List<dynamic> results = [];

  static String norm(String s) => s
      .replaceAll(RegExp(r'[إأآا]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'[\u064B-\u065F]'), '')
      .toLowerCase();

  @override
  void initState() {
    super.initState();
    if (widget.account != null) {
      XtreamApi.getStreams(widget.account!, 'get_live_streams').then((v) {
        if (mounted) setState(() => allLive = v);
      });
    }
  }

  void _search(String q) {
    final nq = norm(q);
    setState(() {
      results = nq.isEmpty ? [] : allLive.where((e) => norm((e['name'] ?? '').toString()).contains(nq)).take(40).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: ctrl,
            onChanged: _search,
            decoration: const InputDecoration(hintText: 'ابحث بالعربية (بدون همزات أو تشكيل)...', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (_, i) {
                final s = results[i];
                return ListTile(
                  title: Text((s['name'] ?? '').toString()),
                  trailing: const Icon(Icons.play_arrow),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlayerScreen(
                        title: (s['name'] ?? '').toString(),
                        url: widget.account!.liveUrl(s['stream_id'].toString()),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
