part of '../app.dart';

class AssetConfig {
  final bool allInOne;
  final List<String> includePaths;
  final Directory outputDirectory;

  AssetConfig({
    required this.allInOne,
    required this.includePaths,
    required this.outputDirectory,
  });

  factory AssetConfig.fromArgs(List<String> args) {
    bool allInOne = false; // default
    List<String> includePaths = [];
    String outputPath = "lib/generated/assets";

    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      switch (arg) {
        case '--all-in-one':
          allInOne = true;
          break;
        case '--separate':
          allInOne = false;
          break;
        case '--include':
          if (i + 1 < args.length) {
            // collect until next flag
            final paths = <String>[];
            for (var j = i + 1; j < args.length; j++) {
              if (args[j].startsWith('--')) break;
              paths.add(args[j]);
              i = j; // move forward
            }
            includePaths.addAll(paths);
          }
          break;
        case '--output':
          if (i + 1 < args.length) {
            outputPath = args[i + 1];
            i++;
          }
          break;
        case '--help':
        case '-h':
          printHelp();
          exit(0);
      }
    }

    final outputDir = Directory(outputPath);
    if (!outputDir.existsSync()) {
      outputDir.createSync(recursive: true);
    }

    return AssetConfig(
      allInOne: allInOne,
      includePaths: includePaths,
      outputDirectory: outputDir,
    );
  }

  static void printHelp() {
    print('''
Asset Generator CLI Usage:

Options:
  --all-in-one           Generate a single Dart file with all assets.
  --separate             Generate one Dart file per asset folder.
  --include <paths...>   Only include specific paths (space separated).
  --output <dir>         Output directory (default: lib/generated/assets).
  --help, -h             Show this help message.

Examples:
  dart run asset_gen --all-in-one
  dart run asset_gen --separate --include assets/images assets/icons
  dart run asset_gen --output lib/gen --verbose
''');
  }
}
