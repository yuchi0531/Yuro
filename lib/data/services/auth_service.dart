import 'package:asmrapp/data/models/auth/auth_resp/auth_resp.dart';
import 'package:dio/dio.dart';
import '../../utils/logger.dart';

class AuthService {
  final Dio _dio;

  AuthService() 
    : _dio = Dio(BaseOptions(
        baseUrl: 'https://api.asmr.one/api',
      ));

  Future<AuthResp> login(String name, String password) async {
    try {
      AppLogger.debug('开始登录请求');
      final response = await _dio.post('/auth/me', 
        data: {
          'name': name,
          'password': password,
        },
      );

      AppLogger.debug('收到登录响应: statusCode=${response.statusCode}');

      if (response.statusCode == 200) {
        final authResp = AuthResp.fromJson(response.data);
        AppLogger.debug('登录成功');
        return authResp;
      }

      throw Exception('ログインに失敗しました: ${response.statusCode}');
    } on DioException catch (e) {
      AppLogger.error('登录请求失败', e);
      rethrow;
    } catch (e) {
      AppLogger.error('登录失败', e);
      rethrow;
    }
  }
} 