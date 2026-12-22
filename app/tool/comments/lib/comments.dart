import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/token.dart';

final _allowed = RegExp(
  r'^//\s*(ignore:|ignore_for_file:|coverage:ignore-(line|start|end|file)|dart format (off|on|width=)|@dart\s*=)',
);

class Found {
  Found(this.start, this.end, this.text) : allowed = _allowed.hasMatch(text);

  final int start;
  final int end;
  final String text;
  final bool allowed;
}

Iterable<Token> _tokens(String text) sync* {
  final unit = parseString(content: text, throwIfDiagnostics: false).unit;
  Token? token = unit.beginToken;
  while (token != null) {
    yield token;
    if (token.type == TokenType.EOF) break;
    token = token.next;
  }
}

List<Found> findComments(String text) {
  final found = <Found>[];
  for (final token in _tokens(text)) {
    Token? comment = token.precedingComments;
    while (comment != null) {
      found.add(Found(comment.offset, comment.end, comment.lexeme));
      comment = comment.next;
    }
  }
  found.sort((a, b) => a.start.compareTo(b.start));
  return found;
}

List<String> tokensOf(String text) => [for (final token in _tokens(text)) '${token.type.name}:${token.lexeme}'];

class _Row {
  _Row(this.kept, this.eol, this.deleted) : removedHere = deleted;

  final String kept;
  final String eol;
  bool deleted;
  final bool removedHere;

  bool get blank => !deleted && kept.trim().isEmpty;
}

final _opens = RegExp(r'[{[(]$');
final _closes = RegExp(r'^[}\])]');
final _space = RegExp(r'[ \t]');
final _nonSpace = RegExp(r'\S');
final _trailing = RegExp(r'[ \t]+$');

_Row _rebuild(String text, List<bool> removed, int start, int contentEnd, int end) {
  final kept = StringBuffer();
  var touched = false;
  var i = start;
  while (i < contentEnd) {
    if (!removed[i]) {
      kept.write(text[i++]);
      continue;
    }
    touched = true;
    var j = i;
    while (j < contentEnd && removed[j]) {
      j++;
    }
    final soFar = kept.toString();
    final before = soFar.isEmpty ? '' : soFar[soFar.length - 1];
    final after = j < contentEnd ? text[j] : '';
    if (j == contentEnd) {
      final trimmed = kept.toString().replaceFirst(_trailing, '');
      kept
        ..clear()
        ..write(trimmed);
    } else if (_nonSpace.hasMatch(before) && _nonSpace.hasMatch(after)) {
      kept.write(' ');
    } else if (_space.hasMatch(before) && _space.hasMatch(after)) {
      j++;
    }
    i = j;
  }
  final line = kept.toString();
  return _Row(line, text.substring(contentEnd, end), touched && line.trim().isEmpty);
}

void _tidy(List<_Row> rows) {
  var i = 0;
  while (i < rows.length) {
    if (!rows[i].removedHere) {
      i++;
      continue;
    }
    var j = i;
    while (j < rows.length && rows[j].deleted) {
      j++;
    }
    final p = i > 0 ? rows[i - 1] : null;
    final pp = i > 1 ? rows[i - 2] : null;
    final n = j < rows.length ? rows[j] : null;
    if (p == null && n != null && n.blank) {
      n.deleted = true;
    } else if (p != null && p.blank && n != null && n.blank) {
      n.deleted = true;
    } else if (p != null && n != null && n.blank && _opens.hasMatch(p.kept.trimRight())) {
      n.deleted = true;
    } else if (p != null && p.blank && pp != null && _opens.hasMatch(pp.kept.trimRight())) {
      p.deleted = true;
    } else if (p != null && p.blank && n != null && _closes.hasMatch(n.kept.trimLeft())) {
      p.deleted = true;
    } else if (p != null && p.blank && n == null) {
      p.deleted = true;
    }
    i = j;
  }
}

String applyRemovals(String text, List<Found> ranges) {
  if (ranges.isEmpty) return text;
  final removed = List<bool>.filled(text.length, false);
  for (final r in ranges) {
    for (var k = r.start; k < r.end; k++) {
      if (text[k] != '\n' && text[k] != '\r') removed[k] = true;
    }
  }
  final rows = <_Row>[];
  var start = 0;
  while (start < text.length) {
    final nl = text.indexOf('\n', start);
    final end = nl == -1 ? text.length : nl + 1;
    var contentEnd = nl == -1 ? text.length : nl;
    if (contentEnd > start && text[contentEnd - 1] == '\r') contentEnd--;
    rows.add(_rebuild(text, removed, start, contentEnd, end));
    start = end;
  }
  _tidy(rows);
  return rows.where((r) => !r.deleted).map((r) => '${r.kept}${r.eol}').join();
}

String stripComments(String text) => applyRemovals(text, findComments(text).where((c) => !c.allowed).toList());
