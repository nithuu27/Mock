import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/auth_account.dart';

class DatabaseMigrationException implements Exception {
  const DatabaseMigrationException(this.message);
  final String message;
  @override
  String toString() => message;
}

class DatabaseService {
  DatabaseService({
    this.databaseName = 'mealmatrix.db',
    this.inMemory = false,
  });

  final String databaseName;
  final bool inMemory;
  Database? _database;
  Future<Database>? _opening;

  static const schemaVersion = 1;

  Future<Database> get database async {
    if (_database != null) return _database!;
    return _opening ??= _open();
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
    _opening = null;
  }

  Future<Database> _open() async {
    if (inMemory) {
      _database = await openDatabase(
        'file:$databaseName?mode=memory&cache=shared',
        version: schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _createSchema,
      );
      return _database!;
    }

    final directory = await getDatabasesPath();
    final filePath = path.join(directory, databaseName);
    _database = await openDatabase(
      filePath,
      version: schemaVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
    return _database!;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE schema_migrations (
        version INTEGER PRIMARY KEY,
        applied_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE auth_accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL COLLATE NOCASE UNIQUE,
        name TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('admin')),
        verified INTEGER NOT NULL DEFAULT 0 CHECK(verified IN (0, 1)),
        verification_code_hash TEXT,
        verification_expiry TEXT,
        reset_code_hash TEXT,
        reset_expiry TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE auth_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        account_id INTEGER NOT NULL,
        expires_at TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY(account_id) REFERENCES auth_accounts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_auth_sessions_account ON auth_sessions(account_id)',
    );
    await db.execute(
      'CREATE INDEX idx_auth_sessions_expiry ON auth_sessions(expires_at)',
    );
    await db.insert('schema_migrations', {
      'version': version,
      'applied_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    for (var version = oldVersion + 1; version <= newVersion; version++) {
      await db.transaction((txn) async {
        await txn.insert('schema_migrations', {
          'version': version,
          'applied_at': DateTime.now().toUtc().toIso8601String(),
        });
      });
    }
  }

  Future<void> migrateLegacyAccounts(List<AuthAccount> accounts) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final account in accounts) {
        await txn.insert(
          'auth_accounts',
          _accountToRow(account),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  Future<List<AuthAccount>> getAccounts() async {
    final db = await database;
    final rows = await db.query(
      'auth_accounts',
      orderBy: 'id ASC',
    );
    return rows.map(_accountFromRow).toList(growable: true);
  }

  Future<AuthAccount?> getAccountByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'auth_accounts',
      where: 'email = ? COLLATE NOCASE',
      whereArgs: [email],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _accountFromRow(rows.first);
  }

  Future<AuthAccount> createAccount(AuthAccount account) async {
    final db = await database;
    try {
      await db.insert(
        'auth_accounts',
        _accountToRow(account),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const DatabaseMigrationException(
          'An account with this email already exists.',
        );
      }
      rethrow;
    }
    return (await getAccountByEmail(account.email))!;
  }

  Future<void> updateAccount(AuthAccount account) async {
    final db = await database;
    final count = await db.update(
      'auth_accounts',
      _accountToRow(account, updateOnly: true),
      where: 'email = ? COLLATE NOCASE',
      whereArgs: [account.email],
    );
    if (count != 1) {
      throw const DatabaseMigrationException('Account was not found.');
    }
  }

  Future<void> deleteAccount(String email) async {
    final db = await database;
    await db.delete(
      'auth_accounts',
      where: 'email = ? COLLATE NOCASE',
      whereArgs: [email],
    );
  }

  Future<void> createSession({
    required String email,
    required DateTime expiresAt,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'auth_sessions',
        where: 'expires_at <= ?',
        whereArgs: [DateTime.now().toUtc().toIso8601String()],
      );
      final accounts = await txn.query(
        'auth_accounts',
        columns: ['id'],
        where: 'email = ? COLLATE NOCASE',
        whereArgs: [email],
        limit: 1,
      );
      if (accounts.isEmpty) {
        throw const DatabaseMigrationException('Account was not found.');
      }
      await txn.insert('auth_sessions', {
        'account_id': accounts.first['id'],
        'expires_at': expiresAt.toUtc().toIso8601String(),
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    });
  }

  Future<Map<String, dynamic>?> getActiveSession() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT s.expires_at, s.created_at, a.email, a.role, a.verified
      FROM auth_sessions s
      INNER JOIN auth_accounts a ON a.id = s.account_id
      WHERE s.expires_at > ?
        AND a.verified = 1
      ORDER BY s.created_at DESC
      LIMIT 1
    ''', [DateTime.now().toUtc().toIso8601String()]);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<void> deleteSessions() async {
    final db = await database;
    await db.delete('auth_sessions');
  }

  Future<List<Map<String, dynamic>>> getMigrationHistory() async {
    final db = await database;
    return db.query('schema_migrations', orderBy: 'version ASC');
  }

  Map<String, Object?> _accountToRow(
    AuthAccount account, {
    bool updateOnly = false,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return {
      if (!updateOnly) 'email': account.email,
      'name': account.name,
      'password_salt': account.passwordSalt,
      'password_hash': account.passwordHash,
      'role': account.role,
      'verified': account.verified ? 1 : 0,
      'verification_code_hash': account.verificationCodeHash,
      'verification_expiry':
          account.verificationExpiry?.toUtc().toIso8601String(),
      'reset_code_hash': account.resetCodeHash,
      'reset_expiry': account.resetExpiry?.toUtc().toIso8601String(),
      if (!updateOnly) 'created_at': now,
      'updated_at': now,
    };
  }

  AuthAccount _accountFromRow(Map<String, Object?> row) {
    return AuthAccount(
      email: row['email'] as String,
      name: row['name'] as String,
      passwordSalt: row['password_salt'] as String,
      passwordHash: row['password_hash'] as String,
      role: row['role'] as String,
      verified: row['verified'] == 1,
      verificationCodeHash: row['verification_code_hash'] as String?,
      verificationExpiry: _parseDate(row['verification_expiry']),
      resetCodeHash: row['reset_code_hash'] as String?,
      resetExpiry: _parseDate(row['reset_expiry']),
    );
  }

  DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value as String)?.toLocal();
  }
}
