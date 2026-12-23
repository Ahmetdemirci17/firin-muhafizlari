import 'dart:ui';

enum EnemyType {
  burntToast,
  panHelmLoaf,
  ovenWisp,
  doughSlime,
  miniCrumb,
  charcoalGolem,
}

class EnemySpec {
  const EnemySpec({
    required this.type,
    required this.id,
    required this.name,
    required this.roleLabel,
    required this.description,
    required this.counterTip,
    required this.maxHp,
    required this.armorHp,
    required this.speedRowsPerSec,
    required this.dps,
    required this.overdriveReward,
    required this.scoreValue,
    required this.scaleFactor,
    required this.accentColor,
    this.canVaultFirstDefender = false,
    this.splitsIntoMiniCrumbs = 0,
    this.isBoss = false,
  });

  final EnemyType type;
  final String id;
  final String name;
  final String roleLabel;
  final String description;
  final String counterTip;
  final double maxHp;
  final double armorHp;
  final double speedRowsPerSec;
  final double dps;
  final double overdriveReward;
  final int scoreValue;
  final double scaleFactor;
  final Color accentColor;
  final bool canVaultFirstDefender;
  final int splitsIntoMiniCrumbs;
  final bool isBoss;

  double get totalEffectiveHp => maxHp + armorHp;
  String get assetPath => 'assets/images/$id.png';
  String get flameImageName => '$id.png';
}

class EnemyCatalog {
  EnemyCatalog._();

  static const List<EnemySpec> all = [
    EnemySpec(
      type: EnemyType.burntToast,
      id: 'burnt_toast',
      name: 'Yanık Tost Akıncısı',
      roleLabel: 'Standart Piyade',
      description:
          'Fırında unutulmuş öfkeli tost dilimi. Sabırla tezgâha doğru yürür.',
      counterTip: 'Tek bir Kurabiye Fırlatıcı tek başına rahatça durdurur.',
      maxHp: 110,
      armorHp: 0,
      speedRowsPerSec: 0.34,
      dps: 18,
      overdriveReward: 12,
      scoreValue: 50,
      scaleFactor: 0.94,
      accentColor: Color(0xFF6B442A),
    ),
    EnemySpec(
      type: EnemyType.panHelmLoaf,
      id: 'pan_helm_loaf',
      name: 'Tava Miğferli Ekmek',
      roleLabel: 'Zırhlı Piyade',
      description:
          'Başındaki döküm tava +150 zırh sağlar. Zırhı kırılana kadar zor durdurulur.',
      counterTip: 'Önüne Waffle Kalkanı koyup Naneli Makaron veya Pretzel ile eritin.',
      maxHp: 110,
      armorHp: 150,
      speedRowsPerSec: 0.28,
      dps: 20,
      overdriveReward: 18,
      scoreValue: 90,
      scaleFactor: 1.04,
      accentColor: Color(0xFF4A4E57),
    ),
    EnemySpec(
      type: EnemyType.ovenWisp,
      id: 'oven_wisp',
      name: 'Fırın Dumanı Hayaleti',
      roleLabel: 'Hızlı Süzülen',
      description:
          'Sinsice hızla süzülür ve karşılaştığı ilk muhafızın üzerinden bir kez atlar!',
      counterTip: 'Çift katmanlı savunma kurun ya da Naneli Makaron ile yavaşlatın.',
      maxHp: 85,
      armorHp: 0,
      speedRowsPerSec: 0.56,
      dps: 22,
      overdriveReward: 16,
      scoreValue: 80,
      scaleFactor: 0.95,
      accentColor: Color(0xFF5A5255),
      canVaultFirstDefender: true,
    ),
    EnemySpec(
      type: EnemyType.doughSlime,
      id: 'dough_slime',
      name: 'Küflü Hamur Balonu',
      roleLabel: 'Bölünen Tank',
      description:
          'Ağır ve yapışkan hamur kütlesi. Patladığında 2 adet hızlı Mini Kırıntı doğurur!',
      counterTip: 'Çifte Pretzel Topçu veya Tarçın Bombası kırıntıları anında temizler.',
      maxHp: 220,
      armorHp: 0,
      speedRowsPerSec: 0.25,
      dps: 24,
      overdriveReward: 20,
      scoreValue: 110,
      scaleFactor: 1.06,
      accentColor: Color(0xFF8C8A64),
      splitsIntoMiniCrumbs: 2,
    ),
    EnemySpec(
      type: EnemyType.miniCrumb,
      id: 'mini_crumb',
      name: 'Mini Yanık Kırıntı',
      roleLabel: 'Hızlı Sürü',
      description:
          'Küflü Hamur Balonu yok edildiğinde etrafa saçılan hızlı, hırçın kırıntılar.',
      counterTip: 'Canları azdır ama çok hızlıdır; geride menzilli muhafız bulundurun.',
      maxHp: 38,
      armorHp: 0,
      speedRowsPerSec: 0.62,
      dps: 14,
      overdriveReward: 6,
      scoreValue: 25,
      scaleFactor: 0.64,
      accentColor: Color(0xFF7B4A27),
    ),
    EnemySpec(
      type: EnemyType.charcoalGolem,
      id: 'charcoal_golem',
      name: 'Kömür Fırın Golemi',
      roleLabel: 'Ağır Boss',
      description:
          'Tuğla fırından çıkma devasa kömür devi. Ağır yumrukları savunmayı sarsar!',
      counterTip: 'Naneli Makaron + Çifte Pretzel + Tarçın Bombası ve Altın Kızartma kullanın!',
      maxHp: 720,
      armorHp: 0,
      speedRowsPerSec: 0.17,
      dps: 65,
      overdriveReward: 40,
      scoreValue: 350,
      scaleFactor: 1.32,
      accentColor: Color(0xFFD95324),
      isBoss: true,
    ),
  ];

  static EnemySpec of(EnemyType type) =>
      all.firstWhere((spec) => spec.type == type);
}
