import 'package:sqflite_common/sqflite.dart';
import 'package:thehammer_docs/core/database/app_database.dart';
import 'package:thehammer_docs/features/documents_history/data/models/document_record_model.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';

class DocumentHistoryLocalDataSource {
  DocumentHistoryLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<void> insertOrReplace(DocumentRecordModel record) async {
    final db = await _appDatabase.database;
    await db.insert(
      AppDatabase.documentsTable,
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DocumentRecordModel>> queryDocuments({
    String query = '',
    DocumentDateFilter dateFilter = DocumentDateFilter.all,
  }) async {
    final db = await _appDatabase.database;

    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      whereClauses.add(
        '(project_name LIKE ? OR owner_name LIKE ? OR requesting_entity LIKE ?)',
      );
      whereArgs.add('%$trimmed%');
      whereArgs.add('%$trimmed%');
      whereArgs.add('%$trimmed%');
    }

    final now = DateTime.now();
    if (dateFilter == DocumentDateFilter.thisMonth) {
      final startOfMonth = DateTime(now.year, now.month, 1);
      whereClauses.add('created_at >= ?');
      whereArgs.add(startOfMonth.toIso8601String());
    } else if (dateFilter == DocumentDateFilter.last30Days) {
      final start = now.subtract(const Duration(days: 30));
      whereClauses.add('created_at >= ?');
      whereArgs.add(start.toIso8601String());
    }

    final rows = await db.query(
      AppDatabase.documentsTable,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'created_at DESC',
    );
    return rows.map(DocumentRecordModel.fromMap).toList();
  }

  Future<List<DocumentRecordModel>> queryRecent({int limit = 5}) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.documentsTable,
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(DocumentRecordModel.fromMap).toList();
  }

  Future<DocumentsStats> queryStats() async {
    final db = await _appDatabase.database;
    final totalRes = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM ${AppDatabase.documentsTable}',
    );
    final total = (totalRes.first['cnt'] as num?)?.toInt() ?? 0;

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1).toIso8601String();
    final monthRes = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM ${AppDatabase.documentsTable} WHERE created_at >= ?',
      [startOfMonth],
    );
    final thisMonth = (monthRes.first['cnt'] as num?)?.toInt() ?? 0;

    return DocumentsStats(totalCount: total, thisMonthCount: thisMonth);
  }

  Future<DocumentRecordModel?> queryById(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.documentsTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DocumentRecordModel.fromMap(rows.first);
  }

  Future<void> deleteById(String id) async {
    final db = await _appDatabase.database;
    await db.delete(
      AppDatabase.documentsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
