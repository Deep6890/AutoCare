import 'package:sqflite/sqflite.dart';

/// Base contract for a feature-owned SQLite table schema.
///
/// Each feature defines its own concrete [TableSchema] without assuming shared
/// domain fields in core.
abstract class TableSchema {
  const TableSchema();

  /// Unique SQLite table name.
  String get tableName;

  /// DDL statement executed during initial database creation.
  String get createTableSql;

  /// Optional index DDL statements executed after table creation.
  List<String> get indexSql => const <String>[];

  /// Optional migration hook executed during [Database] version upgrades.
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {}
}
