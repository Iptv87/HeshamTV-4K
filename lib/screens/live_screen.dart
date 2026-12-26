import 'package:flutter/material.dart';
import '../models/xtream_account.dart';
import '../services/xtream_api.dart';
import '../theme/app_theme.dart';
import 'player_screen.dart';

class LiveScreen extends StatefulWidget {
  final XtreamAccount? account;
  final bool isLight;
  final Color borderCol;
  const LiveScreen({super.key, this.account, required this.isLight, required this.borderCol});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  List<dynamic> categories = [];
  List<dynamic> streams = [];
  String selectedCat = 'ALL';
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LiveScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.account?.id != widget.account?.id) _load();
  }

  Future<void> _load() async {
    final acc = widget.account;
    if (acc == null) return;
    setState(() => loading = true);
    categories = await XtreamApi.getCategories(acc, 'get_live_categories');
    streams = await XtreamApi.getStreams(acc, 'get_live_streams', categoryId: selectedCat);
    if (mounted) setState(() => loading = false);
  }

  Future<void> _selectCat(String catId) async {
    final acc = widget.account;
    if (acc == null) return;
    setState(() {
      selectedCat = catId;
      loading = true;
    });
    streams = await XtreamApi.getStreams(acc, 'get_live_streams', categoryId: catId);
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.account == null) return const Center(child: Text('أضف حساب Xtream أولاً من الأسفل'));
    return Row(
      children: [
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: streams.length,
                  itemBuilder: (_, i) {
                    final s = streams[i];
                    final name = (s['name'] ?? '').toString();
                    final id = (s['stream_id'] ?? '').toString();
                    final badge = name.contains('4K') ? '4K' : (name.contains('FHD') ? 'FHD' : 'HD');
                    return InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlayerScreen(title: name, url: widget.account!.liveUrl(id)),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: widget.borderCol),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Align(
                              alignment: Alignment.topRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: AppTheme.goldFocus, borderRadius: BorderRadius.circular(6)),
                                child: Text(badge, style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const Icon(Icons.live_tv, size: 28),
                            const SizedBox(height: 6),
                            Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        SizedBox(
          width: 240,
          child: ListView(
            padding: const EdgeInsets.all(8),
            children: [
              ListTile(
                title: const Text('الكل'),
                selected: selectedCat == 'ALL',
                onTap: () => _selectCat('ALL'),
              ),
              for (final c in categories)
                ListTile(
                  title: Text((c['category_name'] ?? '').toString(), overflow: TextOverflow.ellipsis),
                  selected: selectedCat == c['category_id'].toString(),
                  onTap: () => _selectCat(c['category_id'].toString()),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
