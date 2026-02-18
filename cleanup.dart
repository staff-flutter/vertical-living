import 'dart:io';

void main() async {
  final directory = Directory('lib');
  await removeAllPrintStatements(directory);
  print('All print statements removed!');
}

Future<void> removeAllPrintStatements(Directory dir) async {
  await for (final entity in dir.list(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      await removePrintsFromFile(entity);
    }
  }
}

Future<void> removePrintsFromFile(File file) async {
  try {
    String content = await file.readAsString();
    String originalContent = content;
    
    // Remove print statements with various patterns
    content = content.replaceAll(RegExp(r'print\s*\([^;]*\);\s*'), '');
    content = content.replaceAll(RegExp(r'^\s*print\s*\([^;]*\);\s*$', multiLine: true), '');
    
    // Clean up extra empty lines
    content = content.replaceAll(RegExp(r'\n\s*\n\s*\n'), '\n\n');
    
    if (content != originalContent) {
      await file.writeAsString(content);
      print('Cleaned: ${file.path}');
    }
  } catch (e) {
    print('Error processing ${file.path}: $e');
  }
}