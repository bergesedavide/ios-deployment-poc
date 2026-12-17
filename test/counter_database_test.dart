import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../lib/counter_database.dart';

void main() {
  late Directory temporaryDirectory;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    temporaryDirectory =
        await Directory.systemTemp.createTemp('ios_deployment_test_');
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('initializes the counter and preserves it when reopened', () async {
    final path = '${temporaryDirectory.path}/counter.db';
    var counterDatabase =
        CounterDatabase(path: path, factory: databaseFactoryFfi);

    expect(await counterDatabase.readCount(), 0);
    expect(await counterDatabase.increment(), 1);
    expect(await counterDatabase.increment(), 2);
    await counterDatabase.close();

    counterDatabase = CounterDatabase(path: path, factory: databaseFactoryFfi);
    expect(await counterDatabase.readCount(), 2);
    await counterDatabase.close();
  });
}
