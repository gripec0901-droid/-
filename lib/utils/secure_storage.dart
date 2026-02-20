import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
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
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final keyFile = File(path.join(documentsDirectory.path, '.skq_key'));
      
      if (await keyFile.exists()) {
        final keyBase64 = await keyFile.readAsString();
        _aesKey = Key.fromBase64(keyBase64);
      } else {
        final random = Random.secure();
        final keyBytes = Uint8List.fromList(List<int>.generate(32, (i) => random.nextInt(256)));
        _aesKey = Key(keyBytes);
        await keyFile.writeAsString(_aesKey!.base64);
      }
    } catch (e) {
      print('密钥初始化失败: $e');
      rethrow;
    }
  }

  static Future<void> _initDatabase() async {
    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      final dbPath = path.join(documentsDirectory.path, 'songkouqi.db');
      
      _database = await openDatabase(
        dbPath,
        version: 2,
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
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('DROP TABLE IF EXISTS secure_data');
            await db.execute('DROP TABLE IF EXISTS settings');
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
      map['emotions'] = aesEncrypt(emotionsJson);
      
      if (map['content'] != null) {
        map['content'] = aesEncrypt(map['content'] as String);
      }
      if (map['comfortPhrase'] != null) {
        map['comfortPhrase'] = aesEncrypt(map['comfortPhrase'] as String);
      }
      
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
      
      final checkIns = result.map((map) {
        final decryptedMap = Map<String, dynamic>.from(map);
        
        final emotionsJson = aesDecrypt(decryptedMap['emotions'] as String);
        decryptedMap['emotions'] = jsonDecode(emotionsJson);
        
        if (decryptedMap['content'] != null) {
          decryptedMap['content'] = aesDecrypt(decryptedMap['content'] as String);
        }
        if (decryptedMap['comfortPhrase'] != null) {
          decryptedMap['comfortPhrase'] = aesDecrypt(decryptedMap['comfortPhrase'] as String);
        }
        
        return CheckIn.fromMap(decryptedMap);
      }).toList();
      
      return checkIns;
    } catch (e) {
      print('获取签到记录失败: $e');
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
}
