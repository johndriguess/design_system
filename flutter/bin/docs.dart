// Copia as regras do design system para dentro do app, para a IA conseguir ler.
//
//   dart run design_system:docs            → docs/design_system/
//   dart run design_system:docs outra/pasta
//
// Rode de novo a cada troca de versão. A cópia é gerada: não edite.
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) {
    stderr.writeln('Rode na raiz do app, depois de "flutter pub get".');
    exitCode = 1;
    return;
  }
  final packages =
      (jsonDecode(config.readAsStringSync()) as Map)['packages'] as List;
  final entry = packages.cast<Map<dynamic, dynamic>>().firstWhere(
    (p) => p['name'] == 'design_system',
    orElse: () => const {},
  );
  if (entry.isEmpty) {
    stderr.writeln('O pacote design_system não está no pubspec.yaml.');
    exitCode = 1;
    return;
  }

  var root = entry['rootUri'] as String;
  if (!root.endsWith('/')) root = '$root/';
  final source = Directory.fromUri(config.absolute.uri.resolve(root));
  final target = Directory(args.isEmpty ? 'docs/design_system' : args.first);

  var count = 0;
  void copy(File file, String relative) {
    final out = File('${target.path}/$relative');
    out.parent.createSync(recursive: true);
    file.copySync(out.path);
    count++;
  }

  for (final name in ['DESIGN_SYSTEM.md', 'CHANGELOG.md']) {
    copy(File('${source.path}/$name'), name);
  }
  final docs = Directory('${source.path}/docs');
  for (final f in docs.listSync(recursive: true).whereType<File>()) {
    final relative = f.absolute.path
        .substring(docs.absolute.path.length)
        .replaceAll(r'\', '/');
    copy(f, 'docs$relative');
  }
  stdout.writeln('$count arquivos copiados para ${target.path}');
}
