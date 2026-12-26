import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/xtream_account.dart';
import '../services/xtream_api.dart';
import '../theme/app_theme.dart';
import 'player_screen.dart';

class DetailsScreen extends StatefulWidget {
  final XtreamAccount account;
  final String id, title, poster, rating, ext;
  final bool isSeries, isFav;
  final VoidCallback onToggleFav;

  const DetailsScreen({
    super.key,
    required this.account,
    required this.id,
    required this.title,
    required this.poster,
    required this.rating,
    required this.isSeries,
    required this.ext,
    required this.isFav,
    required this.onToggleFav,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  String plot = 'جاري تحميل القصة...';

  @override
  void initState() {
    super.initState();
    if (!widget.isSeries) {
      XtreamApi.getVodInfo(widget.account, widget.id).then((info) {
        final p = info['info']?['plot']?.toString();
        if (mounted && p != null && p.isNotEmpty) setState(() => plot = p);
      });
    } else {
      plot = 'اختر الحلقة للتشغيل.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل العمل')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            if (widget.poster.isNotEmpty)
              ClipRRect(borderRadius: BorderRadius.circular(14), child: CachedNetworkImage(imageUrl: widget.poster, width: 220)),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('التقييم: ${widget.rating.isEmpty ? "-" : widget.rating}'),
                  const SizedBox(height: 16),
                  Text(plot, style: const TextStyle(height: 1.5)),
                  const Spacer(),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.goldFocus, foregroundColor: Colors.black),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('شاهد الآن'),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlayerScreen(title: widget.title, url: widget.account.vodUrl(widget.id, widget.ext)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        icon: Icon(widget.isFav ? Icons.favorite : Icons.favorite_border),
                        label: Text(widget.isFav ? 'في المفضلة' : 'أضف للمفضلة'),
                        onPressed: widget.onToggleFav,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
