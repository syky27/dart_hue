import 'dart:async';

import 'package:dart_hue/domain/repos/hue_http_repo.dart';
import 'package:test/test.dart';

void main() {
  tearDown(() {
    HueHttpRepo.localOnly = false;
    HueHttpRepo.localTimeout = const Duration(seconds: 1);
  });

  test('returns local result when local answers in time', () async {
    HueHttpRepo.localTimeout = const Duration(milliseconds: 200);
    var remoteCalls = 0;
    final result = await HueHttpRepo.withFallback<String>(
      local: () async => 'local',
      remote: () async {
        remoteCalls++;
        return 'remote';
      },
    );
    expect(result, 'local');
    expect(remoteCalls, 0);
  });

  test('falls back to remote when local is slow and localOnly is false',
      () async {
    HueHttpRepo.localTimeout = const Duration(milliseconds: 50);
    final result = await HueHttpRepo.withFallback<String>(
      local: () =>
          Future.delayed(const Duration(milliseconds: 200), () => 'local'),
      remote: () async => 'remote',
    );
    expect(result, 'remote');
  });

  test('never calls remote when localOnly is true', () async {
    HueHttpRepo.localOnly = true;
    HueHttpRepo.localTimeout = const Duration(milliseconds: 50);
    var remoteCalls = 0;
    await expectLater(
      HueHttpRepo.withFallback<String>(
        local: () => Completer<String>().future,
        remote: () async {
          remoteCalls++;
          return 'remote';
        },
      ),
      throwsA(isA<TimeoutException>()),
    );
    expect(remoteCalls, 0);
  });
}
