import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbhelPer {
  static Database? database;

  Future<Database> get db async{
    if (database != null)return database!; 
    database = await initDb();
    return database!;
  }

  initDb() async{
    String sql = 'CREATE TABLE user(id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT, password TEXT  )';
    String path = join(await getDatabasesPath(),'user_DB');
    return await openDatabase(path, version: 1,onCreate: (db,versio) async{
      await db.execute(sql);
    },);
  }

  // fungsi menyimpan data/insert ke database (register)
  Future<int> register (String username, String password) async{
    var dbClient = await db;
    return await dbClient.insert('user', {'username':username, 'password': password});
  }

  // fungsi membaca data/select dari database dan mencocokan (Login)
  Future<bool> checklogin (String username, String password) async{
    String sql = "SELECT * FROM user WHERE username= '$username' AND password= '$password'";
    var dbClient = await db;
    var result = await dbClient.rawQuery(sql);
    return result.isNotEmpty;
  }
}