import 'dart:io';

import 'package:comments/comments.dart';

final _excluded = [
  RegExp(r'\.(g|freezed|mocks|gr|config)\.dart$'),
  RegExp(r'(^|/)lib/l10n/app_localizations.*\.dart$'),
  RegExp(r'(^|/)generated_plugin_registrant\.dart$'),
  RegExp(r'(^|/)firebase_options\.dart$'),
  RegExp(r'(^|/)(build|\.dart_tool)/'),
];

bool _eligible(String path) => path.endsWith('.dart') && !_excluded.any((r) => r.hasMatch(path));

String _git(String root, List<String> args) {
  final result = Process.runSync('git', ['-C', root, ...args]);
  if (result.exitCode != 0) throw StateError('git ${args.join(' ')}: ${result.stderr}');
  return result.stdout as String;
}

List<String> _split(String z) => z.split('\u0000').where((p) => p.isNotEmpty).toList();

List<String> _tracked(String root) => _split(_git(root, ['ls-files', '-z'])).where(_eligible).toList();

int _lineOf(String text, int offset) => '\n'.allMatches(text.substring(0, offset)).length + 1;

int _check(String root) {
  var count = 0;
  for (final path in _tracked(root)) {
    final text = File('$root/$path').readAsStringSync();
    for (final c in findComments(text).where((c) => !c.allowed)) {
      count++;
      final first = c.text.split('\n').first;
      stdout.writeln('  $path:${_lineOf(text, c.start)}  ${first.length > 100 ? first.substring(0, 100) : first}');
    }
  }
  if (count == 0) return 0;
  stdout.writeln(
    '\n$count comentário(s) fora da allowlist.\n'
    'Remova. O "porquê" vai no corpo do PR, no commit ou em docs/. Se uma ferramenta precisa do\n'
    'marcador, ele entra na allowlist em tool/comments/lib/comments.dart, e isso passa por review.',
  );
  return 1;
}

int _fix(String root) {
  var changed = 0;
  for (final path in _tracked(root)) {
    final file = File('$root/$path');
    final text = file.readAsStringSync();
    final next = stripComments(text);
    if (next == text) continue;
    file.writeAsStringSync(next);
    changed++;
  }
  stdout.writeln('$changed arquivo(s) alterado(s).');
  return 0;
}

int _verify(String root, String base) {
  final paths = _split(_git(root, ['diff', '--name-only', '-z', '--diff-filter=M', base])).where(_eligible).toList();
  final divergent = <String>[];
  for (final path in paths) {
    final before = _git(root, ['show', '$base:$path']);
    final after = File('$root/$path').readAsStringSync();
    if (tokensOf(before).join('\u0000') != tokensOf(after).join('\u0000')) divergent.add(path);
  }
  for (final path in divergent) {
    stdout.writeln('  divergente: $path');
  }
  stdout.writeln(
    '${paths.length} arquivo(s), ${paths.length - divergent.length} idêntico(s), ${divergent.length} divergente(s).',
  );
  return divergent.isEmpty ? 0 : 1;
}

int _usage() {
  stderr.writeln('uso: dart run bin/comments.dart --check | --fix | --verify <ref>');
  return 2;
}

void main(List<String> args) {
  final root = _git(Directory.current.path, ['rev-parse', '--show-toplevel']).trim();
  final mode = args.isEmpty ? '' : args.first;
  exitCode = switch (mode) {
    '--check' => _check(root),
    '--fix' => _fix(root),
    '--verify' when args.length > 1 => _verify(root, args[1]),
    _ => _usage(),
  };
}
