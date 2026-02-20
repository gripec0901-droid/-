import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import '../models/checkin_model.dart';

class SecureStorage {
  static Database? _database;
  static Encrypter? _encrypter;
  static Key? _aesKey;

  static String aesEncrypt(String plainText) {
    try {
      if (_encrypter == null) {
        throw Exception('加密器未初始化');
      }
      final iv = IV.fromSecureRandom(16);
      final encrypted = _encrypter!.encrypt(plainText, iv: iv);
      return '${iv.base64}:${encrypted.base64}';
    } catch (e) {
      print('加密失败: $e');
      return plainText;
    }
  }

  static String aesDecrypt(String cipherText) {
    try {
      if (_encrypter == null) {
        throw Exception('加密器未初始化');
      }
      final parts = cipherText.split(':');
      if (parts.length != 2) {
        print('加密数据格式错误，返回原始数据');
        return cipherText;
      }
      final iv = IV.fromBase64(parts[0]);
      final encrypted = Encrypted.fromBase64(parts[1]);
      return _encrypter!.decrypt(encrypted, iv: iv);
    } catch (e) {
      print('解密失败: $e');
      return cipherText;
    }
  }

  static Future<void> initialize() async {
    try {
      await _initKey();
      await _initDatabase();
      _initEncrypter();
      print('安全存储初始化成功');
    } catch (e) {
      print('安全存储初始化失败: $e');
      rethrow;
    }
  }

  static Future<void> _initKey() async {
    try {
      // 临时解决方案：使用内存中的密钥，每次启动生成新密钥
      final random = Random.secure();
      final keyBytes = Uint8List.fromList(List<int>.generate(32, (i) => random.nextInt(256)));
      _aesKey = Key(keyBytes);
      print('密钥初始化成功（临时解决方案）');
    } catch (e) {
      print('密钥初始化失败: $e');
      rethrow;
    }
  }

  static Future<void> _initDatabase() async {
    try {
      // 使用内存数据库或默认路径
      final dbPath = await getDatabasesPath();
      final fullDbPath = path.join(dbPath, 'songkouqi.db');
      
      _database = await openDatabase(
        fullDbPath,
        version: 3,
        onCreate: (db, version) async {
          await db.execute(
            '''
            CREATE TABLE IF NOT EXISTS checkins (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              type TEXT NOT NULL,
              emotions TEXT NOT NULL,
              content TEXT,
              comfort_phrase TEXT,
              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
            '''
          );
          await db.execute(
            '''
            CREATE TABLE IF NOT EXISTS key_value (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            );
            '''
          );
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('DROP TABLE IF EXISTS secure_data');
            await db.execute('DROP TABLE IF EXISTS settings');
          }
          if (oldVersion < 3) {
            await db.execute(
              '''
              CREATE TABLE IF NOT EXISTS key_value (
                key TEXT PRIMARY KEY,
                value TEXT NOT NULL
              );
              '''
            );
          }
        },
      );
      
      print('数据库初始化成功');
    } catch (e) {
      print('数据库初始化失败: $e');
      rethrow;
    }
  }

  static void _initEncrypter() {
    if (_aesKey == null) {
      throw Exception('密钥未初始化');
    }
    _encrypter = Encrypter(AES(_aesKey!, mode: AESMode.cbc));
    print('加密器初始化成功');
  }

  static Future<int> saveCheckIn(CheckIn checkIn) async {
    if (_database == null) {
      await _initDatabase();
    }
    
    try {
      final map = checkIn.toMap();
      
      final emotionsJson = jsonEncode(map['emotions']);
      map['emotions'] = emotionsJson;
      
      final id = await _database!.insert(
        'checkins',
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      
      print('保存签到成功: $id');
      return id;
    } catch (e) {
      print('保存签到失败: $e');
      rethrow;
    }
  }

  static Future<List<CheckIn>> getAllCheckIns() async {
    if (_database == null) {
      await _initDatabase();
    }
    
    try {
      final result = await _database!.query(
        'checkins',
        orderBy: 'created_at DESC',
      );
      
      print('✅ 从数据库查询到 ${result.length} 条记录');
      
      final checkIns = result.map((map) {
        print('📄 原始记录: $map');
        
        final decryptedMap = Map<String, dynamic>.from(map);
        
        final emotionsJson = decryptedMap['emotions'] as String;
        decryptedMap['emotions'] = jsonDecode(emotionsJson);
        
        final checkIn = CheckIn.fromMap(decryptedMap);
        print('✅ 解析后的记录: ${checkIn.emotions}, ${checkIn.content}');
        return checkIn;
      }).toList();
      
      print('✅ 最终返回 ${checkIns.length} 条心情记录');
      return checkIns;
    } catch (e) {
      print('❌ 获取签到记录失败: $e');
      return [];
    }
  }

  static Future<void> deleteCheckIn(int id) async {
    if (_database == null) {
      await _initDatabase();
    }
    
    try {
      await _database!.delete(
        'checkins',
        where: 'id = ?',
        whereArgs: [id],
      );
      print('删除签到成功: $id');
    } catch (e) {
      print('删除签到失败: $e');
      rethrow;
    }
  }

  static Future<void> deleteAllCheckIns() async {
    if (_database == null) {
      await _initDatabase();
    }
    
    try {
      await _database!.delete('checkins');
      print('清空所有签到记录成功');
    } catch (e) {
      print('清空所有签到记录失败: $e');
      rethrow;
    }
  }

  static Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      print('数据库已关闭');
    }
  }

  static Future<void> write(String key, String value) async {
    if (_database == null) {
      await _initDatabase();
    }
    
    try {
      await _database!.insert(
        'key_value',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('保存键值成功: $key');
    } catch (e) {
      print('保存键值失败: $e');
      rethrow;
    }
  }

  static Future<String?> read(String key) async {
    if (_database == null) {
      await _initDatabase();
    }
    
    try {
      final result = await _database!.query(
        'key_value',
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      
      if (result.isNotEmpty) {
        return result.first['value'] as String;
      }
      return null;
    } catch (e) {
      print('读取键值失败: $e');
      return null;
    }
  }
}
