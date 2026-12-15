import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'home_shell.dart';
import 'theme.dart';

/// Kahraman çağrısı: oranlar ve merhamet sayacı her zaman görünür.
class SummonScreen extends ConsumerWidget {
  const SummonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final day = dayKey(c.now());
    final free = g.freeSummonAvailable(day);
    final seals = g.state.resources[Res.seals];

    Future<void> pull(int n) async {
      List<SummonResult>? res;
      final err = c.run((g, _) => res = g.summon(n, day: day));
      if (err != null) {
        toast(context, err);
        return;
      }
      await showDialog<void>(context: context, builder: (_) => _ResultDialog(res!));
    }

    String payLabel(int n) {
      if (n == 1 && free) return 'Ücretsiz';
      if (seals >= n) return '$n mühür';
      return '${Game.summonGemCost * n} Akik';
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Chunky(
          color: Palette.shadow,
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            const Icon(Icons.auto_awesome, color: Palette.brass, size: 48),
            const SizedBox(height: 6),
            const Text('Telsiz Çağrısı',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
            const Text('Bozkırdaki hayatta kalanlara sinyal gönder.',
                style: TextStyle(color: Palette.sand)),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              ResAmount(Res.seals, seals, color: Colors.white, size: 16),
              const SizedBox(width: 16),
              ResAmount(Res.gems, g.state.resources[Res.gems], color: Colors.white, size: 16),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: ChunkyButton(
              label: 'Çağır x1',
              color: free ? Palette.good : Palette.tile,
              sub: Text(payLabel(1),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              onPressed: () => pull(1),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ChunkyButton(
              label: 'Çağır x10',
              color: Palette.brass,
              sub: Text(payLabel(10),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
              onPressed: () => pull(10),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        Chunky(
          color: Palette.surface,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Oranlar', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 6),
            for (final r in Rarity.values.reversed)
              Row(children: [
                Icon(Icons.circle, size: 12, color: rarityColor(r)),
                const SizedBox(width: 6),
                Text(r.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('%${(Game.summonRates[r]! / 10).toStringAsFixed(1).replaceAll('.', ',')}',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
              ]),
            const Divider(),
            Text('Merhamet sayacı: ${g.state.pity}/${Game.legendaryPity}',
                style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Bar(value: g.state.pity / Game.legendaryPity, color: rarityColor(Rarity.legendary)),
            const SizedBox(height: 4),
            const Text(
              '${Game.legendaryPity}. çağrıda Efsanevi garanti. 10\'lu çağrıda en az bir Destansı. '
              'Kopya kahraman yıldız parçasına dönüşür. Her gün 1 ücretsiz çağrı.',
              style: TextStyle(color: Palette.textSoft, fontSize: 12),
            ),
          ]),
        ),
      ],
    );
  }
}

class _ResultDialog extends StatelessWidget {
  const _ResultDialog(this.results);
  final List<SummonResult> results;

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Palette.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Palette.ink, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Sinyale cevap verenler',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              for (final r in results) _tile(r),
            ]),
            const SizedBox(height: 14),
            ChunkyButton(label: 'Tamam', expand: true, onPressed: () => Navigator.pop(context)),
          ]),
        ),
      );

  Widget _tile(SummonResult r) {
    final d = heroDef(r.heroId);
    return Container(
      width: 92,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: rarityColor(d.rarity),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Palette.ink, width: 2),
      ),
      child: Column(children: [
        Icon(classIcon(d.cls), color: Colors.white),
        Text(d.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
        Text(r.isNew ? 'YENİ!' : '+${r.shards} parça',
            style: TextStyle(
              color: r.isNew ? Palette.brass : Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              backgroundColor: r.isNew ? Palette.ink : null,
            )),
      ]),
    );
  }
}
