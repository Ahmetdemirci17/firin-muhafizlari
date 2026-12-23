import 'package:material_ui/material_ui.dart';

import '../models/defender_spec.dart';
import '../models/enemy_spec.dart';
import '../theme/bakery_theme.dart';
import 'main_menu_screen.dart';

class AlmanacScreen extends StatelessWidget {
  const AlmanacScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PortraitMobileShell(
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: BakeryColors.parchment,
          appBar: AppBar(
            backgroundColor: BakeryColors.espresso,
            foregroundColor: BakeryColors.creamBg,
            title: const Text(
              'Usta Fırıncı Tarif Kitabı',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            bottom: const TabBar(
              indicatorColor: BakeryColors.goldenGlow,
              indicatorWeight: 3.5,
              labelColor: BakeryColors.goldenGlow,
              unselectedLabelColor: BakeryColors.parchment,
              labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              tabs: [
                Tab(text: 'Muhafızlar (6)'),
                Tab(text: 'Düşmanlar (6)'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: DefenderCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _DefenderAlmanacCard(
                  spec: DefenderCatalog.all[i],
                ),
              ),
              ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: EnemyCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _EnemyAlmanacCard(
                  spec: EnemyCatalog.all[i],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DefenderAlmanacCard extends StatelessWidget {
  const _DefenderAlmanacCard({required this.spec});

  final DefenderSpec spec;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BakeryColors.creamBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BakeryColors.espresso, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: spec.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: BakeryColors.warmOak, width: 1.5),
            ),
            child: Image.asset(spec.assetPath, fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        spec.name,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: BakeryColors.espresso,
                        ),
                      ),
                    ),
                    _StatPill(
                      label: '${spec.cost} Maya',
                      color: BakeryColors.goldenYeast,
                      darkText: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _StatPill(label: spec.roleLabel, color: spec.accentColor),
                    _StatPill(
                      label: 'Can ${spec.maxHp.toInt()}',
                      color: BakeryColors.espressoMuted,
                    ),
                    if (spec.damage > 0)
                      _StatPill(
                        label: spec.shotsPerVolley > 1
                            ? 'Hasar ${spec.shotsPerVolley}×${spec.damage.toInt()}'
                            : 'Hasar ${spec.damage.toInt()}',
                        color: BakeryColors.strawberry,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  spec.description,
                  style: const TextStyle(
                    fontSize: 12.2,
                    color: BakeryColors.espresso,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Altın Kızartma: ${spec.overdriveDesc}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: BakeryColors.cinnamon,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EnemyAlmanacCard extends StatelessWidget {
  const _EnemyAlmanacCard({required this.spec});

  final EnemySpec spec;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BakeryColors.creamBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BakeryColors.espresso, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: spec.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: BakeryColors.warmOak, width: 1.5),
            ),
            child: Image.asset(spec.assetPath, fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spec.name,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: BakeryColors.espresso,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _StatPill(label: spec.roleLabel, color: spec.accentColor),
                    _StatPill(
                      label: spec.armorHp > 0
                          ? 'Can ${spec.maxHp.toInt()}+${spec.armorHp.toInt()} Zırh'
                          : 'Can ${spec.maxHp.toInt()}',
                      color: BakeryColors.strawberry,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  spec.description,
                  style: const TextStyle(
                    fontSize: 12.2,
                    color: BakeryColors.espresso,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'İpucu: ${spec.counterTip}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2F6F6B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.color,
    this.darkText = false,
  });

  final String label;
  final Color color;
  final bool darkText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: darkText ? BakeryColors.espresso : BakeryColors.creamBg,
        ),
      ),
    );
  }
}
