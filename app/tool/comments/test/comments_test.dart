import 'package:comments/comments.dart';
import 'package:test/test.dart';

void main() {
  group('stripComments', () {
    test('remove linha inteira', () {
      expect(stripComments('var a = 1;\n// fala\nvar b = 2;\n'), 'var a = 1;\nvar b = 2;\n');
    });

    test('remove doc comment de várias linhas', () {
      expect(stripComments('/// Doc.\n/// Mais.\nvoid f() {}\n'), 'void f() {}\n');
    });

    test('remove fim de linha e o espaço antes', () {
      expect(stripComments('var a = 1; // fala\n'), 'var a = 1;\n');
    });

    test('não cola tokens vizinhos', () {
      expect(tokensOf(stripComments('var/**/x = 1;\n')), tokensOf('var x = 1;\n'));
    });

    test('mantém marcadores de ferramenta', () {
      const src = '// ignore_for_file: x\n// ignore: y\nvar a = 1;\n// coverage:ignore-line\n';
      expect(stripComments(src), src);
    });

    test('não toca texto que parece comentário', () {
      const src = "var u = 'http://x//y';\nvar s = '''\n// dentro\n''';\n";
      expect(stripComments(src), src);
    });

    test('remove comentário dentro de interpolação', () {
      expect(tokensOf(stripComments(r"var i = '${a /* b */}';" '\n')), tokensOf(r"var i = '${a}';" '\n'));
    });

    test('não deixa linha em branco após abrir bloco', () {
      expect(stripComments('void f() {\n  // fala\n\n  g();\n}\n'), 'void f() {\n  g();\n}\n');
    });

    test('colapsa duas linhas em branco', () {
      expect(stripComments('a();\n\n// fala\n\nb();\n'), 'a();\n\nb();\n');
    });

    test('não deixa linha em branco no fim do arquivo', () {
      expect(stripComments('a();\n\n/// sobra\n/// solta\n'), 'a();\n');
    });

    test('não apara espaço final de string de várias linhas', () {
      expect(stripComments("var s = /* x */ '''hello   \nworld''';\n"), "var s = '''hello   \nworld''';\n");
    });

    test('é idempotente', () {
      final once = stripComments('/// a\nvar a = 1; // b\n');
      expect(stripComments(once), once);
    });
  });

  group('tokensOf', () {
    test('ignora comentário, enxerga código', () {
      expect(tokensOf('var a = 1; // x\n'), tokensOf('var a=1;\n'));
      expect(tokensOf('var a = 1;'), isNot(tokensOf('var a = 2;')));
    });
  });
}
