import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:code_assets/code_assets.dart';
import 'package:dnix/dnix.dart';
import 'package:hooks/hooks.dart';
import 'package:test/test.dart';

import '../hook/build.dart' as hook;

void main() {
  PackageUserDefines defines(Map<String, Object?> values) => PackageUserDefines(
    workspacePubspec: PackageUserDefinesSource(
      defines: values,
      basePath: Uri.directory('/'),
    ),
  );

  test('the default hook bundles the library from the dnix release', () async {
    // Serve a tiny release locally so this exercises the full hook without
    // requiring Nix, an actual release or a particular host architecture.
    final root = await Directory.systemTemp.createTemp('grin_hook_');
    addTearDown(() => root.delete(recursive: true));
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final library = await Isolate.resolvePackageUri(
      Uri.parse('package:grin_native/grin_native.dart'),
    );
    final configFile = File.fromUri(library!.resolve('../dnix.json'));
    final config =
        jsonDecode(configFile.readAsStringSync()) as Map<String, Object?>;
    config['repository'] = 'http://127.0.0.1:${server.port}/grin_native';
    File.fromUri(root.uri.resolve('dnix.json'))
        .writeAsStringSync(jsonEncode(config));
    final lock = DnixLock.write(root.uri, {
      // SHA-256 of "abc".
      'x86_64-unknown-linux-gnu/libgrin_ffi.so':
          'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    });
    final request = server.first.then((request) async {
      request.response.write('abc');
      await request.response.close();
      return request.uri.path;
    });

    final input = BuildInputBuilder()
      ..setupShared(
        packageRoot: root.uri,
        packageName: 'grin_native',
        outputFile: root.uri.resolve('output.json'),
        outputDirectoryShared: root.uri.resolve('shared/'),
      )
      ..config.setupBuild(linkingEnabled: false)
      ..addExtension(
        CodeAssetExtension(
          targetOS: OS.linux,
          targetArchitecture: Architecture.x64,
          linkModePreference: LinkModePreference.dynamic,
        ),
      );
    final file = File.fromUri(root.uri.resolve('input.json'));
    file.writeAsStringSync(jsonEncode(input.json));
    await hook.main(['--config', file.path]);

    expect(
      await request,
      '/grin_native/releases/download/${lock.tag}/'
      'x86_64-unknown-linux-gnu-libgrin_ffi.so',
    );
    final json = File.fromUri(input.build().outputFile).readAsStringSync();
    final output = BuildOutput(jsonDecode(json) as Map<String, Object?>);
    final asset = output.assets.code.single;
    expect(asset.id, 'package:grin_native/src/ffi/bindings.g.dart');
    expect(asset.linkMode, isA<DynamicLoadingBundled>());
    expect(File.fromUri(asset.file!).readAsStringSync(), 'abc');
  });

  test('no code assets requested skips the build', () async {
    await testBuildHook(
      mainMethod: hook.main,
      extensions: const [],
      check: (_, output) {
        expect(output.assets.encodedAssets, isEmpty);
        expect(output.dependencies, isEmpty);
      },
    );
  });

  test('enabled: false skips both the release and test builds', () async {
    for (final value in [false, 'false']) {
      await testCodeBuildHook(
        mainMethod: hook.main,
        userDefines: defines({
          'enabled': value,
          if (value == 'false') 'test_utils': true,
        }),
        check: (input, output) {
          expect(output.assets.code, isEmpty);
          expect(output.dependencies, isEmpty);
        },
      );
    }
  });

  for (final key in ['enabled', 'test_utils']) {
    test('$key must be a bool', () async {
      await expectLater(
        testCodeBuildHook(
          mainMethod: hook.main,
          userDefines: defines({key: 'no'}),
          check: (_, _) {},
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  }
}
