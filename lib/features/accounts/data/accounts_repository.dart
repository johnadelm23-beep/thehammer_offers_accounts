import 'dart:convert';
import 'package:sqflite_common/sqflite.dart' show ConflictAlgorithm;
import 'package:thehammer_docs/core/database/app_database.dart';
import 'package:thehammer_docs/features/accounts/domain/client_invoice.dart';

/// Persists client invoices (with payment history) in the existing
/// SQLite database, one JSON payload per invoice.
class AccountsRepository {
  AccountsRepository(this._db);
  final AppDatabase _db;
  static const table = 'client_invoices';

  Future<void> _ensure() async {
    final db = await _db.database;
    await db.execute(
      'CREATE TABLE IF NOT EXISTS $table (id TEXT PRIMARY KEY, payload_json TEXT NOT NULL, created_at TEXT NOT NULL)',
    );
  }

  Future<List<ClientInvoice>> loadAll() async {
    await _ensure();
    final db = await _db.database;
    final rows = await db.query(table, orderBy: 'created_at DESC');
    return rows
        .map((r) {
          try {
            return ClientInvoice.fromJson(
              jsonDecode(r['payload_json'] as String) as Map<String, dynamic>,
            );
          } catch (_) {
            return null;
          }
        })
        .whereType<ClientInvoice>()
        .toList();
  }

  Future<void> save(ClientInvoice invoice) async {
    await _ensure();
    final db = await _db.database;
    await db.insert(table, {
      'id': invoice.id,
      'payload_json': jsonEncode(invoice.toJson()),
      'created_at': invoice.createdAt.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String id) async {
    await _ensure();
    final db = await _db.database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}
