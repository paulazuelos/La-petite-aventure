/// Les huit classes, de la petite section au CM2.
enum Grade {
  ps('PS'),
  ms('MS'),
  gs('GS'),
  cp('CP'),
  ce1('CE1'),
  ce2('CE2'),
  cm1('CM1'),
  cm2('CM2');

  const Grade(this.code);

  /// Code du catalogue, enregistré dans la base. Il ne change jamais.
  final String code;

  bool get isKindergarten => index <= gs.index;

  /// Limite de temps proposée au parent, qui peut la changer.
  int get suggestedDailyMinutes => switch (this) {
    ps || ms || gs => 10,
    cp || ce1 => 15,
    ce2 || cm1 || cm2 => 20,
  };

  static Grade fromCode(String code) =>
      values.firstWhere((grade) => grade.code == code);
}
