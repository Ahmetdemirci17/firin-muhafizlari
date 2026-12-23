import 'dart:ui';

enum DefenderType {
  yeastLantern,
  cookieArcher,
  waffleShield,
  mintMacaron,
  doublePretzel,
  cinnamonBomb,
}

class DefenderSpec {
  const DefenderSpec({
    required this.type,
    required this.id,
    required this.name,
    required this.shortName,
    required this.roleLabel,
    required this.description,
    required this.overdriveDesc,
    required this.cost,
    required this.cooldownSeconds,
    required this.maxHp,
    required this.actionInterval,
    required this.damage,
    required this.shotsPerVolley,
    required this.accentColor,
    this.isEconomy = false,
    this.isWall = false,
    this.slowsEnemy = false,
    this.isExplosive = false,
    this.yeastPerDrop = 0,
  });

  final DefenderType type;
  final String id;
  final String name;
  final String shortName;
  final String roleLabel;
  final String description;
  final String overdriveDesc;
  final int cost;
  final double cooldownSeconds;
  final double maxHp;
  final double actionInterval;
  final double damage;
  final int shotsPerVolley;
  final Color accentColor;
  final bool isEconomy;
  final bool isWall;
  final bool slowsEnemy;
  final bool isExplosive;
  final int yeastPerDrop;

  String get assetPath => 'assets/images/$id.png';
  String get flameImageName => '$id.png';
}

class DefenderCatalog {
  DefenderCatalog._();

  static const List<DefenderSpec> all = [
    DefenderSpec(
      type: DefenderType.yeastLantern,
      id: 'yeast_lantern',
      name: 'Mayalı Fener',
      shortName: 'Fener',
      roleLabel: 'Ekonomi',
      description:
          'Sıcak fırın mayasını parlayan Altın Maya kürelerine dönüştürür. Savunmanın belkemiğidir.',
      overdriveDesc: 'Anında 3 adet Altın Maya küresi (75 Maya) saçar.',
      cost: 50,
      cooldownSeconds: 6.0,
      maxHp: 100,
      actionInterval: 9.0,
      damage: 0,
      shotsPerVolley: 0,
      accentColor: Color(0xFFF5A623),
      isEconomy: true,
      yeastPerDrop: 25,
    ),
    DefenderSpec(
      type: DefenderType.cookieArcher,
      id: 'cookie_archer',
      name: 'Kurabiye Fırlatıcı',
      shortName: 'Kurabiye',
      roleLabel: 'Menzilli',
      description:
          'Çırpma teli tüfeğiyle sütun boyunca çıtır damla çikolatalı kurabiyeler fırlatır.',
      overdriveDesc: '5 saniye boyunca seri çifte kurabiye yağmuru açar.',
      cost: 100,
      cooldownSeconds: 5.0,
      maxHp: 120,
      actionInterval: 1.4,
      damage: 22,
      shotsPerVolley: 1,
      accentColor: Color(0xFFC87D4B),
    ),
    DefenderSpec(
      type: DefenderType.waffleShield,
      id: 'waffle_shield',
      name: 'Waffle Kalkanı',
      shortName: 'Waffle',
      roleLabel: 'Ağır Tank',
      description:
          'Kalın Belçika waffle zırhıyla düşmanları uzun süre sütunda oyalar.',
      overdriveDesc: 'Canını tamamen yeniler ve +350 Karamel Zırhı kuşanır.',
      cost: 50,
      cooldownSeconds: 14.0,
      maxHp: 650,
      actionInterval: 0,
      damage: 0,
      shotsPerVolley: 0,
      accentColor: Color(0xFFD9932B),
      isWall: true,
    ),
    DefenderSpec(
      type: DefenderType.mintMacaron,
      id: 'mint_macaron',
      name: 'Naneli Makaron',
      shortName: 'Makaron',
      roleLabel: 'Yavaşlatıcı',
      description:
          'Buzlu nane kreması toplarıyla düşmanları 3.5 sn boyunca %45 yavaşlatır.',
      overdriveDesc: 'Sütundaki tüm düşmanları 2.5 sn dondurup hasar verir.',
      cost: 150,
      cooldownSeconds: 7.0,
      maxHp: 120,
      actionInterval: 1.65,
      damage: 18,
      shotsPerVolley: 1,
      accentColor: Color(0xFF4FB3AE),
      slowsEnemy: true,
    ),
    DefenderSpec(
      type: DefenderType.doublePretzel,
      id: 'double_pretzel',
      name: 'Çifte Pretzel Topçu',
      shortName: 'Pretzel',
      roleLabel: 'Ağır DPS',
      description:
          'Çift namlulu susamlı topuyla her atışta iki güçlü mermi birden savurur.',
      overdriveDesc: '5 sn boyunca yan sütunlara da çapraz yaylım ateşi açar.',
      cost: 200,
      cooldownSeconds: 8.0,
      maxHp: 140,
      actionInterval: 1.45,
      damage: 22,
      shotsPerVolley: 2,
      accentColor: Color(0xFFA4542B),
    ),
    DefenderSpec(
      type: DefenderType.cinnamonBomb,
      id: 'cinnamon_bomb',
      name: 'Tarçın Bombası',
      shortName: 'Tarçın',
      roleLabel: '3×3 Patlayıcı',
      description:
          'Kısa fitil sonrası 3×3 karelik dev bir tarçın patlamasıyla kalabalıkları temizler.',
      overdriveDesc: 'Tek kullanımlık anlık 3×3 süper tarçın patlaması.',
      cost: 150,
      cooldownSeconds: 20.0,
      maxHp: 300,
      actionInterval: 0.8,
      damage: 320,
      shotsPerVolley: 0,
      accentColor: Color(0xFFD94E34),
      isExplosive: true,
    ),
  ];

  static DefenderSpec of(DefenderType type) =>
      all.firstWhere((spec) => spec.type == type);
}
