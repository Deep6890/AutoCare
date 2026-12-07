import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_config.dart';
import 'database_schema.dart';

/// Manages the SQLite [Database] connection and lifecycle.
///
/// Strictly separated from UI layers; consumed only by feature repositories
/// and data services.
final class DatabaseConnection {
  DatabaseConnection._();

  /// Shared singleton connection manager.
  static final DatabaseConnection instance = DatabaseConnection._();

  Database? _database;
  Future<Database>? _opening;
  String? _pathOverride;
  bool _ffiInitialized = false;

  /// Overrides the database path (for example `inMemoryDatabasePath` in tests).
  Future<void> configurePathForTesting(String? path) async {
    await close();
    _pathOverride = path;
  }

  /// Returns the open [Database] instance, initializing it if needed.
  Future<Database> get database async {
    final Database? existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    final Future<Database> opening = _opening ??= _open();
    try {
      final Database opened = await opening;
      _database = opened;
      return opened;
    } finally {
      if (identical(_opening, opening)) {
        _opening = null;
      }
    }
  }

  void _ensurePlatformInitialized() {
    if (_ffiInitialized || kIsWeb) {
      return;
    }
    final bool isDesktop =
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS;
    if (isDesktop) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _ffiInitialized = true;
    }
  }

  Future<Database> _open() async {
    _ensurePlatformInitialized();
    final String dbPath;
    if (_pathOverride != null) {
      dbPath = _pathOverride!;
    } else {
      final String databasesPath = await getDatabasesPath();
      dbPath = join(databasesPath, DatabaseConfig.databaseName);
    }

    return openDatabase(
      dbPath,
      version: DatabaseConfig.databaseVersion,
      singleInstance: _pathOverride == null ? DatabaseConfig.singleInstance : false,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await DatabaseSchema.createAll(db);
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    await DatabaseSchema.upgradeAll(db, oldVersion, newVersion);
  }

  /// Closes the active database connection if open.
  Future<void> close() async {
    _opening = null;
    final Database? existing = _database;
    if (existing != null && existing.isOpen) {
      await existing.close();
    }
    _database = null;
  }
}
