/// 推算当前学年与学期参数（正方：3 秋、12 春、16 短学期）。
class ZfTerm {
  const ZfTerm({required this.xnm, required this.xqm});

  final int xnm;
  final int xqm;

  static ZfTerm guess(DateTime now) {
    final int year;
    final int term;
    if (now.month >= 8) {
      year = now.year;
      term = 3;
    } else if (now.month <= 6) {
      year = now.year - 1;
      term = 12;
    } else {
      year = now.year - 1;
      term = 16;
    }
    return ZfTerm(xnm: year, xqm: term);
  }

  String get xnmText => xnm.toString();

  String get xqmText {
    switch (xqm) {
      case 3:
        return '第一学期（秋）';
      case 12:
        return '第二学期（春）';
      case 16:
        return '短学期';
      default:
        return '学期 ' + xqm.toString();
    }
  }

  static List<ZfTerm> options(DateTime now) {
    final current = guess(now);
    final list = <ZfTerm>[current];
    for (var offset = 1; offset <= 2; offset++) {
      final prevYear = current.xnm - offset;
      list.add(ZfTerm(xnm: prevYear, xqm: 3));
      list.add(ZfTerm(xnm: prevYear, xqm: 12));
    }
    return list;
  }
}
