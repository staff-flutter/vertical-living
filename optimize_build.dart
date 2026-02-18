import 'dart:io';

void main() async {
  print('Optimizing Flutter build configuration...');
  
  // 1. Update gradle.properties for faster builds
  await updateGradleProperties();
  
  // 2. Update build.gradle.kts for optimization
  await updateBuildGradle();
  
  // 3. Clean build cache
  await cleanBuildCache();
  
  print('Build optimization complete!');
  print('\nTo build APK faster, use:');
  print('flutter build apk --split-per-abi');
  print('or');
  print('flutter build apk --target-platform android-arm64');
}

Future<void> updateGradleProperties() async {
  final file = File('android/gradle.properties');
  if (!await file.exists()) return;
  
  String content = await file.readAsString();
  
  // Add optimization properties if not present
  final optimizations = [
    'org.gradle.jvmargs=-Xmx4g -XX:MaxMetaspaceSize=1g -XX:+HeapDumpOnOutOfMemoryError',
    'org.gradle.parallel=true',
    'org.gradle.caching=true',
    'org.gradle.daemon=true',
    'org.gradle.configureondemand=true',
    'android.useAndroidX=true',
    'android.enableJetifier=true',
    'android.enableR8=true',
    'android.enableD8=true',
  ];
  
  for (String opt in optimizations) {
    String key = opt.split('=')[0];
    if (!content.contains(key)) {
      content += '\n$opt';
    }
  }
  
  await file.writeAsString(content);
  print('✓ Updated gradle.properties');
}

Future<void> updateBuildGradle() async {
  final file = File('android/app/build.gradle.kts');
  if (!await file.exists()) return;
  
  String content = await file.readAsString();
  
  // Add splits configuration if not present
  if (!content.contains('splits {')) {
    String splitsConfig = '''
    splits {
        abi {
            isEnable = true
            reset()
            include("arm64-v8a", "armeabi-v7a", "x86_64")
            isUniversalApk = false
        }
    }
''';
    
    // Insert before buildTypes
    content = content.replaceFirst(
      'buildTypes {',
      '$splitsConfig\n    buildTypes {'
    );
    
    await file.writeAsString(content);
    print('✓ Added ABI splits configuration');
  }
}

Future<void> cleanBuildCache() async {
  final commands = [
    'flutter clean',
    'flutter pub get',
  ];
  
  for (String cmd in commands) {
    print('Running: $cmd');
    final result = await Process.run(
      cmd.split(' ')[0], 
      cmd.split(' ').skip(1).toList(),
      workingDirectory: Directory.current.path,
    );
    
    if (result.exitCode == 0) {
      print('✓ $cmd completed');
    } else {
      print('✗ $cmd failed: ${result.stderr}');
    }
  }
}