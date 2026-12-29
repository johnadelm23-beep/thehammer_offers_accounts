import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common/sqflite.dart' as sqflite_common;

/// Mobile/desktop: use the sqflite plugin factory (unchanged behavior).
void initDatabaseFactory() {
  sqflite_common.databaseFactory = sqflite.databaseFactorySqflitePlugin;
}
