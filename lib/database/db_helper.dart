import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/kisi.dart';

class DbHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'okul_yonetim.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kisiler(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ad TEXT,
            soyad TEXT,
            unvanVeyaBolum TEXT,
            rol TEXT
          )
        ''');

        await db.insert('kisiler', {
          'ad': 'Erdal',
          'soyad': 'Özdoğan',
          'unvanVeyaBolum': 'Doç. Dr.',
          'rol': 'Ogretmen'
        });
        await db.insert('kisiler', {
          'ad': 'Ahmet',
          'soyad': 'Yılmaz',
          'unvanVeyaBolum': 'YBS - 3. Sınıf',
          'rol': 'Ogrenci'
        });
      },
    );
  }

  Future<List<Kisi>> kisileriGetir(String rol) async {
    final db = await database;
    var maps = await db.query(
      'kisiler',
      where: 'rol = ?',
      whereArgs: [rol],
    );
    return List.generate(maps.length, (i) => Kisi.fromMap(maps[i]));
  }

  Future<int> kisiEkle(Kisi kisi) async {
    final db = await database;
    return await db.insert('kisiler', kisi.toMap());
  }

  Future<int> kisiSil(int id) async {
    final db = await database;
    return await db.delete(
      'kisiler',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}