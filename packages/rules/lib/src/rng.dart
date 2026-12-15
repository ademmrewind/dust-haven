/// Deterministik 32 bit xorshift üreteci.
///
/// Aynı tohum her platformda (VM ve web) aynı diziyi verir; savaş ve çağrı
/// sonuçları bu sayede tekrar oynatılabilir ve ileride sunucuda doğrulanabilir.
class Rng {
  Rng(int seed) : _s = _norm(seed);

  int _s;

  static int _norm(int seed) {
    final s = seed & 0xFFFFFFFF;
    return s == 0 ? 0x9E3779B9 : s;
  }

  /// Üretecin şu anki durumu; kaydedip [Rng] ile kaldığı yerden sürdürülebilir.
  int get state => _s;

  int nextU32() {
    var x = _s;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _s = x & 0xFFFFFFFF;
    return _s;
  }

  /// 0 ile [max] − 1 arasında bir tam sayı.
  int nextInt(int max) {
    assert(max > 0);
    return nextU32() % max;
  }

  /// Binde [permille] olasılıkla `true`.
  bool chance(int permille) => nextInt(1000) < permille;
}
