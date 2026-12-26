import 'dart:async';
import 'package:flutter/material.dart';
import '../models/xtream_account.dart';
import '../theme/app_theme.dart';
import 'live_screen.dart';
import 'vod_screen.dart';
import 'search_screen.dart';
import 'accounts_screen.dart';

class MainLayout extends StatefulWidget {
  final bool isLightTheme;
  final VoidCallback onToggleTheme;
  final List<XtreamAccount> accounts;
  final int activeIndex;
  final ValueChanged<int> onSelectAccount;
  final ValueChanged<XtreamAccount> onAddAccount;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;

  const MainLayout({
    super.key,
    required this.isLightTheme,
    required this.onToggleTheme,
    required this.accounts,
    required this.activeIndex,
    required this.onSelectAccount,
    required this.onAddAccount,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int tabIndex = 0; // 0: الرئيسية, 1: البث المباشر, 2: الأفلام, 3: المسلسلات, 4: المفضلة, 5: البحث, 6: الحسابات
  int bannerIdx = 0;
  Timer? timer;

  final banners = const [
    ('مدينة الأبطال', 'أحدث الأفلام'),
    ('رحلة النجوم', 'مسلسل جديد'),
    ('ظلال الليل', 'فيلم أكشن'),
  ];

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) setState(() => bannerIdx = (bannerIdx + 1) % banners.length);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  XtreamAccount? get activeAccount =>
      widget.accounts.isEmpty ? null : widget.accounts[widget.activeIndex.clamp(0, widget.accounts.length - 1)];

  @override
  Widget build(BuildContext context) {
    final isLight = widget.isLightTheme;
    final borderCol = isLight ? AppTheme.borderLight : AppTheme.borderDark;

    return Scaffold(
      body: Column(
        children: [
          _buildTopBar(isLight),
          Expanded(child: _buildBody(isLight, borderCol)),
          _buildAccountsBar(isLight, borderCol),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isLight) {
    final tabs = ['الرئيسية', 'البث المباشر', 'الأفلام', 'المسلسلات', 'المفضلة'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(border: Border.all(color: AppTheme.goldFocus), borderRadius: BorderRadius.circular(8)),
            child: const Text('4K  HDR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < tabs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(tabs[i]),
                        selected: tabIndex == i,
                        selectedColor: AppTheme.goldFocus,
                        onSelected: (_) => setState(() => tabIndex = i),
                      ),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.search, size: 18),
                    label: const Text('بحث في الكل'),
                    onPressed: () => setState(() => tabIndex = 5),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: Icon(isLight ? Icons.dark_mode : Icons.light_mode, size: 18),
                    label: Text(isLight ? 'ثيم داكن' : 'ثيم فاتح'),
                    onPressed: widget.onToggleTheme,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Hesham TV', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppTheme.accentCyan)),
              Text('IPTV · 4K', style: TextStyle(fontSize: 11, color: AppTheme.accentPink)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(bool isLight, Color borderCol) {
    final acc = activeAccount;
    if (tabIndex == 1) return LiveScreen(account: acc, isLight: isLight, borderCol: borderCol);
    if (tabIndex == 2) return VodScreen(account: acc, isSeries: false, favorites: widget.favorites, onToggleFavorite: widget.onToggleFavorite);
    if (tabIndex == 3) return VodScreen(account: acc, isSeries: true, favorites: widget.favorites, onToggleFavorite: widget.onToggleFavorite);
    if (tabIndex == 4) return Center(child: Text('المفضلة (${widget.favorites.length})'));
    if (tabIndex == 5) return SearchScreen(account: acc);
    if (tabIndex == 6) return AccountsScreen(accounts: widget.accounts, activeIndex: widget.activeIndex, onSelect: widget.onSelectAccount, onAdd: widget.onAddAccount);

    // الرئيسية
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderCol),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(banners[bannerIdx].$1, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(banners[bannerIdx].$2, style: const TextStyle(color: AppTheme.goldFocus)),
                  const SizedBox(height: 16),
                  const Text('عرض لأحدث الأفلام والمسلسلات · يتغير تلقائياً كل 6 ثوانٍ'),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 5,
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _TileCard('البث المباشر', Icons.live_tv, AppTheme.goldFocus, () => setState(() => tabIndex = 1), borderCol),
                _TileCard('الأفلام', Icons.movie, AppTheme.accentPink, () => setState(() => tabIndex = 2), borderCol),
                _TileCard('المسلسلات', Icons.tv, AppTheme.accentCyan, () => setState(() => tabIndex = 3), borderCol),
                _TileCard('المفضلة', Icons.favorite, Colors.redAccent, () => setState(() => tabIndex = 4), borderCol),
                _TileCard('إضافة حساب', Icons.add_circle_outline, AppTheme.successGreen, () => setState(() => tabIndex = 6), borderCol),
                _TileCard('الثيم', isLight ? Icons.dark_mode : Icons.light_mode, AppTheme.goldFocus, widget.onToggleTheme, borderCol),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountsBar(bool isLight, Color borderCol) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: widget.accounts.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          if (i == widget.accounts.length) {
            return InkWell(
              onTap: () => setState(() => tabIndex = 6),
              child: Container(
                width: 170,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderCol),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Icon(Icons.add), SizedBox(width: 6), Text('إضافة حساب')],
                ),
              ),
            );
          }
          final acc = widget.accounts[i];
          final active = i == widget.activeIndex;
          return InkWell(
            onTap: () => widget.onSelectAccount(i),
            child: Container(
              width: 240,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: active ? AppTheme.goldFocus : borderCol, width: active ? 2 : 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(radius: 5, backgroundColor: AppTheme.successGreen),
                      const SizedBox(width: 8),
                      Expanded(child: Text(acc.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                  Text('${acc.status} · ينتهي ${acc.expDate}', style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TileCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final Color borderCol;
  const _TileCard(this.title, this.icon, this.color, this.onTap, this.borderCol);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderCol),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
