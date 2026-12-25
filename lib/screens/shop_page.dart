import 'package:flutter/material.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});
  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  Future<void> _selectOrBuy(String kind, String id, int price) async {
    final s = AppStore.instance;
    final owned = s.owned.contains(id);

    void equip() {
      if (kind == 'theme') s.selectedTheme = id;
      if (kind == 'avatar') s.selectedAvatar = id;
      if (kind == 'wear') s.equippedWear = id;
    }

    if (owned) {
      equip();
      triggerHaptic();
      await s.save(syncNotice: false);
      setState(() {});
      return;
    }

    if (s.coins < price) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('رصيدك مش كفاية! محتاج ${price - s.coins} Coins كمان.')),
      );
      return;
    }

    s.coins -= price;
    s.owned.add(id);
    equip();
    triggerHaptic(strong: true);
    final unlocked = await s.reward(0, 0);
    if (mounted) {
      showRewardFeedback(context, 'مبروك عليك العنصر الجديد! ✨', unlocked: unlocked);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('المتجر • ${s.coins} 🪙', style: const TextStyle(fontWeight: FontWeight.w800)),
          bottom: TabBar(
            indicatorColor: p.accent,
            labelColor: p.accent,
            tabs: const [
              Tab(text: 'الثيمات (25)'),
              Tab(text: 'الأفاتار (25)'),
              Tab(text: 'الإكسسوارات (30)'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Live Preview Banner
            Container(
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.panelAlt, p.panel]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.border),
              ),
              child: Row(
                children: [
                  AvatarWithWear(
                    avatarId: s.selectedAvatar,
                    wearId: s.equippedWear,
                    size: 56,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الستايل الحالي: ${p.name}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'المملوك: ${s.owned.length} عنصر • رصيدك: ${s.coins} D7 Coins',
                          style: TextStyle(color: p.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _themesGrid(),
                  _avatarsGrid(),
                  _wearsGrid(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _themesGrid() {
    final s = AppStore.instance;
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.96,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: appThemes.length,
      itemBuilder: (ctx, i) {
        final t = appThemes[i];
        final price = i == 0 ? 0 : 80 + i * 8;
        final owned = s.owned.contains(t.id);
        final selected = s.selectedTheme == t.id;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.panel,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? t.accent : Colors.white12,
              width: selected ? 2.2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _swatch(t.bg),
                  const SizedBox(width: 6),
                  _swatch(t.accent, size: 24),
                  const SizedBox(width: 6),
                  _swatch(t.panelAlt),
                ],
              ),
              const SizedBox(height: 10),
              Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              const SizedBox(height: 4),
              BadgePill(label: t.rarity, color: rarityColor(t.rarity)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: selected ? t.accent : (owned ? t.panelAlt : t.accent),
                    foregroundColor: owned && !selected ? Colors.white : Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  onPressed: () => _selectOrBuy('theme', t.id, price),
                  child: Text(selected ? 'مفعّل ✓' : owned ? 'استخدم' : '$price 🪙'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _swatch(Color c, {double size = 18}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: c,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
      );

  Widget _avatarsGrid() {
    final s = AppStore.instance;
    final p = context.palette;
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.9,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: 25,
      itemBuilder: (ctx, i) {
        final id = 'avatar_$i';
        final price = i == 0 ? 0 : 60 + i * 10;
        final owned = s.owned.contains(id);
        final selected = s.selectedAvatar == id;
        final rarity = rarityForIndex(i);
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.panel,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? p.accent : Colors.white10,
              width: selected ? 2.2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AvatarArt(id: id, size: 70),
              const SizedBox(height: 6),
              Text(
                avatarNames[i % avatarNames.length],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
              const SizedBox(height: 3),
              BadgePill(label: rarity, color: rarityColor(rarity)),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 6)),
                  onPressed: () => _selectOrBuy('avatar', id, price),
                  child: Text(selected ? 'مفعّل ✓' : owned ? 'استخدم' : '$price 🪙'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _wearsGrid() {
    final s = AppStore.instance;
    final p = context.palette;
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.96,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: wearEmojis.length,
      itemBuilder: (ctx, i) {
        final id = 'wear_$i';
        final price = i == 0 ? 0 : 40 + i * 6;
        final owned = s.owned.contains(id);
        final selected = s.equippedWear == id;
        final rarity = rarityForIndex((i * 25 ~/ wearEmojis.length));
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.panel,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? p.accent : Colors.white10,
              width: selected ? 2.2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(wearEmojis[i], style: const TextStyle(fontSize: 38)),
              const SizedBox(height: 6),
              Text(
                wearNames[i % wearNames.length],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
              const SizedBox(height: 3),
              BadgePill(label: rarity, color: rarityColor(rarity)),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 6)),
                  onPressed: () => _selectOrBuy('wear', id, price),
                  child: Text(selected ? 'مفعّل ✓' : owned ? 'استخدم' : '$price 🪙'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
