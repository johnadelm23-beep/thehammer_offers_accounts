import 'package:sqflite_common/sqflite.dart' as sqflite_common;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Web: SQLite compiled to wasm, persisted in the browser's IndexedDB
/// (assets: web/sqlite3.wasm + web/sqflite_sw.js). Data stays on the
/// visitor's device and survives reloads.
void initDatabaseFactory() {
  sqflite_common.databaseFactory = databaseFactoryFfiWeb;
}
