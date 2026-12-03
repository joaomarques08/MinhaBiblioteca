import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('minha_biblioteca.db');
    return _database!;
  }

  Future<Database> _initDB(String nomeArquivo) async {
    final caminhoBanco = await getDatabasesPath();
    final caminho = join(caminhoBanco, nomeArquivo);

    return await openDatabase(
      caminho,
      version: 1,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  // liga as chaves estrangeiras (no SQLite vem desligado por padrão)
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // As colunas "pendente" e "excluido" são usadas na sincronização:
  // pendente = 1 -> ainda não foi enviado pro Supabase
  // excluido = 1 -> foi apagado no app, mas só some de vez depois de sincronizar
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE autores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        data_nascimento TEXT,
        cidade_nascimento TEXT,
        pais_nascimento TEXT,
        pendente INTEGER NOT NULL DEFAULT 1,
        excluido INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE categorias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        pendente INTEGER NOT NULL DEFAULT 1,
        excluido INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE editoras (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        pais TEXT,
        pendente INTEGER NOT NULL DEFAULT 1,
        excluido INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE livros (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        ano INTEGER,
        autor_id INTEGER NOT NULL,
        categoria_id INTEGER NOT NULL,
        editora_id INTEGER NOT NULL,
        foto_capa TEXT,
        pendente INTEGER NOT NULL DEFAULT 1,
        excluido INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (autor_id) REFERENCES autores (id),
        FOREIGN KEY (categoria_id) REFERENCES categorias (id),
        FOREIGN KEY (editora_id) REFERENCES editoras (id)
      )
    ''');
  }
}
