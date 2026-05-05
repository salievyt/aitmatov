import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../dto/user_dto.dart';
import '../local/local_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;
  final LocalStorage _localStorage;
  final NetworkInfo _networkInfo;

  AuthRepositoryImpl(this._dio, this._localStorage, this._networkInfo);

  @override
  Future<Either<Failure, User>> login(String email, String password) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final response = await _dio.post('/auth/login/', data: {
        'username': email,
        'password': password,
      });
      final token = response.data['access'] as String?;
      if (token != null) {
        await _localStorage.setToken(token);
        _dio.options.headers['Authorization'] = 'Bearer $token';
      }
      final user = UserDto.fromJson(response.data['user'] as Map<String, dynamic>).toEntity();
      await _localStorage.cacheUser(response.data['user'] as Map<String, dynamic>);
      return Right(user);
    } on NeedAuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Ошибка сети'));
    } catch (e) {
      log('Login error: $e');
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, User>> signup(Map<String, dynamic> data) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final response = await _dio.post('/auth/signup/', data: data);
      final token = response.data['access'] as String?;
      if (token != null) {
        await _localStorage.setToken(token);
        _dio.options.headers['Authorization'] = 'Bearer $token';
      }
      final user = UserDto.fromJson(response.data['user'] as Map<String, dynamic>).toEntity();
      await _localStorage.cacheUser(response.data['user'] as Map<String, dynamic>);
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Ошибка сети'));
    } catch (e) {
      log('Signup error: $e');
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _localStorage.clearToken();
      _dio.options.headers.remove('Authorization');
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final cached = _localStorage.getCachedUser();
      if (cached != null) {
        return Right(UserDto.fromJson(cached).toEntity());
      }
      if (!await _networkInfo.isConnected) {
        return const Left(NetworkFailure());
      }
      final response = await _dio.get('/users/me/');
      final user = UserDto.fromJson(response.data['data'] as Map<String, dynamic>).toEntity();
      await _localStorage.cacheUser(response.data['data'] as Map<String, dynamic>);
      return Right(user);
    } on NeedAuthException {
      return const Left(AuthFailure());
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Ошибка сети'));
    } catch (e) {
      log('GetCurrentUser error: $e');
      return const Left(ServerFailure());
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = _localStorage.getToken();
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
      return true;
    }
    return false;
  }
}
