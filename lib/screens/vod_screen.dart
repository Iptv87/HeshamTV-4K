import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/xtream_account.dart';
import '../services/xtream_api.dart';
import 'details_screen.dart';

class VodScreen extends StatefulWidget {
  final XtreamAccount? account;
  final bool isSeries;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;

  const VodScreen({super.key, this.account, required this.isSeries, required this.favorites, required this.onToggleFavorite});

  @override
  State<VodScreen> createState() => _VodScreenState();
}

class _VodScreenState extends State<VodScreen> {
  List<dynamic> items = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final acc = widget.account;
    if (acc == null) return;
    setState(() => loading = true);
    items = await XtreamApi.getStreams(acc, widget.isSeries ? 'get_series' : 'get_vod_streams');
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.account == null) return const Center(child: Text('أضف حساب Xtream أولاً'));
    if (loading) return const Center(child: CircularProgressIndicator());
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        childAspectRatio: 0.72,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final it = items[i];
        final title = (it['name'] ?? '').toString();
        final icon = (it['stream_icon'] ?? it['cover'] ?? '').toString();
        final id = (widget.isSeries ? it['series_id'] : it['stream_id']).toString();
        final ext = (it['container_extension'] ?? 'mp4').toString();
        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailsScreen(
                account: widget.account!,
                id: id,
                title: title,
                poster: icon,
                rating: (it['rating'] ?? '').toString(),
                isSeries: widget.isSeries,
                ext: ext,
                isFav: widget.favorites.contains('${widget.isSeries ? 's' : 'v'}_$id'),
                onToggleFav: () => widget.onToggleFavorite('${widget.isSeries ? 's' : 'v'}_$id'),
              ),
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: icon.isNotEmpty
                      ? CachedNetworkImage(imageUrl: icon, fit: BoxFit.cover, width: double.infinity)
                      : Container(color: Colors.black26, child: const Icon(Icons.movie, size: 40)),
                ),
              ),
              const SizedBox(height: 6),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        );
      },
    );
  }
}
