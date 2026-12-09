import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

/// Scans Dart files under [rootDir] using the Dart analyzer AST and returns
/// human-readable violation strings for prohibited `setState()` calls.
List<String> findSetStateViolations(Directory rootDir) {
  final violations = <String>[];
  if (!rootDir.existsSync()) return violations;

  final files =
      rootDir
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where(
            (File f) =>
                f.path.endsWith('.dart') &&
                !f.path.endsWith('.g.dart') &&
                !f.path.contains('/l10n/app_localizations'),
          )
          .toList()
        ..sort((File a, File b) => a.path.compareTo(b.path));

  for (final file in files) {
    final result = parseString(
      content: file.readAsStringSync(),
      path: file.path,
      throwIfDiagnostics: false,
    );
    final visitor = _SetStateVisitor(file.path, result.lineInfo);
    result.unit.visitChildren(visitor);
    violations.addAll(visitor.violations);
  }
  return violations;
}

class _SetStateVisitor extends RecursiveAstVisitor<void> {
  _SetStateVisitor(this.filePath, this.lineInfo);

  final String filePath;
  final LineInfo lineInfo;
  final List<String> violations = <String>[];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'setState') {
      final loc = lineInfo.getLocation(node.offset);
      violations.add(
        '$filePath:${loc.lineNumber}:${loc.columnNumber} • avoid_setstate: '
        'Do not call setState(). Use Cubit/Bloc or ValueNotifier + ValueListenableBuilder.',
      );
    }
    super.visitMethodInvocation(node);
  }
}

void main(List<String> args) {
  final target = Directory(args.isNotEmpty ? args.first : 'lib');
  final violations = findSetStateViolations(target);
  if (violations.isNotEmpty) {
    for (final v in violations) {
      stderr.writeln(v);
    }
    exitCode = 1;
  } else {
    stdout.writeln(
      'architecture_lint: 0 setState() violations in ${target.path}',
    );
  }
}
