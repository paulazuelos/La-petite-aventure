/// Calcule une expression simple des problèmes à trous : `(a+b)*c-d`.
/// Opérateurs `+ - * / %`, parenthèses et variables d'une lettre.
double evaluate(String source, Map<String, num> variables) {
  final parser = _Parser(source.replaceAll(' ', ''), variables);
  final value = parser.sum();
  if (parser.position != parser.source.length) {
    throw FormatException('Expression mal formée', source, parser.position);
  }
  return value;
}

class _Parser {
  _Parser(this.source, this.variables);
  final String source;
  final Map<String, num> variables;
  int position = 0;

  String? get _next => position < source.length ? source[position] : null;

  double sum() {
    var value = _product();
    while (_next == '+' || _next == '-') {
      final plus = source[position++] == '+';
      final right = _product();
      value = plus ? value + right : value - right;
    }
    return value;
  }

  double _product() {
    var value = _factor();
    while (_next == '*' || _next == '/' || _next == '%') {
      final operator = source[position++];
      final right = _factor();
      value = switch (operator) {
        '*' => value * right,
        '/' => value / right,
        _ => value % right,
      };
    }
    return value;
  }

  double _factor() {
    if (_next == '(') {
      position++;
      final value = sum();
      if (_next != ')') throw FormatException('« ) » attendu', source);
      position++;
      return value;
    }
    final match = RegExp(r'\d+(\.\d+)?|[a-z]').matchAsPrefix(source, position);
    if (match == null) {
      throw FormatException('Nombre attendu', source, position);
    }
    position = match.end;
    final text = match[0]!;
    return (variables[text] ?? double.parse(text)).toDouble();
  }
}
