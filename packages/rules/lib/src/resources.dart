/// Oyundaki sayılabilir her şey.
enum Res {
  water('Su'),
  food('Erzak'),
  scrap('Hurda'),
  fuel('Yakıt'),
  gems('Akik'),
  seals('Çağrı Mührü');

  const Res(this.label);
  final String label;

  /// Ambar kapasitesiyle sınırlanan temel kaynaklar.
  bool get capped => index <= Res.fuel.index;

  static const basics = [Res.water, Res.food, Res.scrap, Res.fuel];
}

/// Değiştirilemez kaynak torbası.
class Bag {
  const Bag([this._m = const {}]);

  Bag.of(Map<Res, int> m) : _m = Map.unmodifiable({
          for (final e in m.entries)
            if (e.value != 0) e.key: e.value,
        });

  final Map<Res, int> _m;

  static const empty = Bag();

  int operator [](Res r) => _m[r] ?? 0;

  Iterable<MapEntry<Res, int>> get entries =>
      Res.values.where((r) => this[r] != 0).map((r) => MapEntry(r, this[r]));

  bool get isEmpty => entries.isEmpty;

  Bag operator +(Bag o) =>
      Bag.of({for (final r in Res.values) r: this[r] + o[r]});

  Bag operator -(Bag o) =>
      Bag.of({for (final r in Res.values) r: this[r] - o[r]});

  Bag scale(num f) =>
      Bag.of({for (final r in Res.values) r: (this[r] * f).round()});

  Bag withValue(Res r, int v) => Bag.of({..._m, r: v});

  /// Bu torba [cost] maliyetini karşılıyor mu?
  bool covers(Bag cost) => Res.values.every((r) => this[r] >= cost[r]);

  /// [cost] için eksik kalan miktarlar.
  Bag shortfall(Bag cost) => Bag.of({
        for (final r in Res.values)
          if (cost[r] > this[r]) r: cost[r] - this[r],
      });

  Map<String, int> toJson() => {for (final e in entries) e.key.name: e.value};

  factory Bag.fromJson(Map<String, dynamic> j) => Bag.of({
        for (final e in j.entries) Res.values.byName(e.key): (e.value as num).toInt(),
      });

  @override
  bool operator ==(Object other) =>
      other is Bag && Res.values.every((r) => this[r] == other[r]);

  @override
  int get hashCode => Object.hashAll(Res.values.map((r) => this[r]));

  @override
  String toString() =>
      entries.map((e) => '${e.key.name}:${e.value}').join(' ');
}

/// Okunabilirlik için yuvarlama: <1000 → 10'a, <100k → 100'e, sonra 1000'e.
int roundNice(num x) {
  if (x < 100) return x.round();
  if (x < 1000) return (x / 10).round() * 10;
  if (x < 100000) return (x / 100).round() * 100;
  return (x / 1000).round() * 1000;
}
