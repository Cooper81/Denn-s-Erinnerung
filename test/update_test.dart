import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:denns_erinnerung/data/settings.dart';
import 'package:denns_erinnerung/data/update/update_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _base = 'https://example.test/download/';
const _name = 'denns-erinnerung-1.0.0-android-arm64-v8a.apk';

/// Beantwortet Anfragen aus [files], alles andere mit 404.
class _Server implements HttpClientAdapter {
  _Server(this.files);

  final Map<String, String> files;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = files['${options.uri}'];
    return ResponseBody.fromString(body ?? '', body == null ? 404 : 200);
  }

  @override
  void close({bool force = false}) {}
}

String _release(String tag, {String base = _base}) => jsonEncode({
  'tag_name': tag,
  'body': '## Neu\n- **Besser**',
  'assets': [
    for (final name in [_name, 'SHA256SUMS.txt'])
      {'name': name, 'browser_download_url': '$base$name', 'size': 3},
  ],
});

void main() {
  late Directory cache;
  setUp(() => cache = Directory.systemTemp.createTempSync('update'));
  tearDown(() => cache.deleteSync(recursive: true));

  UpdateService service(
    Map<String, String> files, {
    String current = '0.7.0',
  }) => UpdateService(
    fileSuffix: '-android-arm64-v8a.apk',
    dio: Dio()..httpClientAdapter = _Server(files),
    releaseApi: 'https://example.test/latest',
    downloadBase: _base,
    currentVersion: () async => current,
    cacheDirectory: () async => cache,
  );

  Map<String, String> files(String checksum) => {
    'https://example.test/latest': _release('v1.0.0'),
    '${_base}SHA256SUMS.txt': '$checksum  $_name\n',
    '$_base$_name': 'apk',
  };

  test('findet die neuere Version samt Hinweisen', () async {
    final update = await service(files('')).check();
    expect('${update!.version}', '1.0.0');
    expect(update.notes, 'Neu\n• Besser');
    expect(update.fileName, _name);
  });

  test('meldet nichts, wenn die App aktuell ist oder nichts da ist', () async {
    expect(await service(files(''), current: '1.0.0').check(), isNull);
    expect(await service(const {}).check(), isNull);
  });

  test('lädt nur von der eigenen Adresse', () async {
    final update = await service({
      'https://example.test/latest': _release(
        'v1.0.0',
        base: 'https://boese.test/',
      ),
    }).check();
    expect(update!.file, isNull);
  });

  test('prüft die Prüfsumme', () async {
    final good = service(files('${sha256.convert(utf8.encode('apk'))}'));
    final file = await good.download((await good.check())!, onProgress: (_) {});
    expect(file.readAsStringSync(), 'apk');

    final bad = service(files('0' * 64));
    await expectLater(
      bad.download((await bad.check())!, onProgress: (_) {}),
      throwsA(isA<UpdateException>()),
    );
  });

  test('merkt sich die übersprungene Version', () {
    final settings = const AppSettings().copyWith(skippedVersion: '1.0.0');
    expect(AppSettings.fromJson(settings.toJson()).skippedVersion, '1.0.0');
  });
}
