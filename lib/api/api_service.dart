import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../modals/all.models.dart';
import '../modals/dtcDataset.model.dart';
import '../modals/listNumber.model.dart';
import '../modals/pidDataset.model.dart';
import 'app_urls.dart';

/// JWT token for the data APIs (memory only).
class ApiSession {
  ApiSession._();
  static String? accessToken;
  static bool get hasToken => (accessToken ?? '').isNotEmpty;
}

/// The same API calls Simpson's AuthService makes (lib/services/apiServices.dart):
/// same URLs, same "Authorization: JWT <token>" header, same models.
class ApiService {
  ApiService({Dio? dio})
      : _dio = dio ??
            (Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 15),
              headers: {'Accept': 'application/json'},
            ))
              ..httpClientAdapter = IOHttpClientAdapter(
                createHttpClient: () {
                  // Same temporary certificate bypass as Simpson, until the
                  // server's TLS certificate is renewed.
                  final client = HttpClient();
                  client.badCertificateCallback = (cert, host, port) => true;
                  return client;
                },
              ));

  final Dio _dio;

  Options get _auth => Options(
        headers: ApiSession.hasToken ? {'Authorization': 'JWT ${ApiSession.accessToken}'} : null,
      );

  /// Server login, only to get the JWT token. Returns the access token.
  Future<String> loginForToken({
    required String username,
    required String password,
    required String macId,
    required String deviceType,
  }) async {
    try {
      debugPrint('🔵 [ApiService] POST ${ApiUrls.login}');
      final response = await _dio.post(
        ApiUrls.login,
        data: FormData.fromMap({
          'username': username,
          'password': password,
          'mac_id': macId,
          'device_type': deviceType,
        }),
      );
      final map = _asMap(response.data);
      final token = map['token'];
      final access = token is Map ? token['access']?.toString() : null;
      if (access == null || access.isEmpty) {
        throw Exception('Login worked but no access token was returned');
      }
      return access;
    } on DioException catch (e) {
      throw Exception(_serverMessage(e) ?? _friendlyMessage(e));
    }
  }

    /// List No lookup. One call returns the ECU (protocol, TX/RX, DTC/PID
  /// datasets, seed-key) and its flash config (sequence file + flash file).
  Future<Map<String, dynamic>> getVariantByCode(String variantCode) =>
      _get(ApiUrls.variantList, 'VariantService', query: {'variant_code': variantCode});

  Future<AllModel> getModels() async =>
      AllModel.fromJson(await _get(ApiUrls.models, 'ModelsService'));

  Future<ListNumber> getVariantsList() async =>
      ListNumber.fromJson(await _get(ApiUrls.listNumber, 'VariantsService'));

  Future<PidDataset> getPidDataset({required int id}) async =>
      PidDataset.fromJson(await _get(ApiUrls.pidDataset, 'DatasetsService', query: {'id': id}));

  Future<DtcDataset> getDtcDataset({required int id}) async =>
      DtcDataset.fromJson(await _get(ApiUrls.dtcDataset, 'DatasetsService', query: {'id': id}));

  // ---------------- helpers (same behaviour as Simpson) ----------------
  Future<Map<String, dynamic>> _get(String url, String tag, {Map<String, dynamic>? query}) async {
    try {
      debugPrint('🔵 [$tag] GET $url${query == null ? '' : ' $query'}');
      final response = await _dio.get(url, queryParameters: query, options: _auth);
      debugPrint('🔵 [$tag] statusCode=${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        return _asMap(response.data);
      }
      throw Exception('$tag failed with status ${response.statusCode}');
    } on DioException catch (e) {
      debugPrint('🔴 [$tag] DioException: ${e.type} statusCode=${e.response?.statusCode}');
      throw Exception(_serverMessage(e) ?? _friendlyMessage(e));
    }
  }

  String? _serverMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      return (data['detail'] ?? data['message'] ?? data['error'])?.toString();
    }
    if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) {
          return (decoded['detail'] ?? decoded['message'] ?? decoded['error'])?.toString();
        }
      } catch (_) {}
    }
    return null;
  }

  String _friendlyMessage(DioException e) {
    final statusCode = e.response?.statusCode;
    if (statusCode != null) {
      switch (statusCode) {
        case 401:
        case 403:
          return 'Not authorised ($statusCode). Check the server user in app_constants.dart.';
        case 404:
          return 'Service not found (404).';
        case 500:
        case 502:
        case 503:
          return 'Server error. Please try again later.';
        default:
          return 'Request failed (error $statusCode).';
      }
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The server took too long to respond. Please try again.';
      case DioExceptionType.connectionError:
        return 'Could not connect to the server. Check your network.';
      case DioExceptionType.badCertificate:
        return 'Certificate error while connecting to the server.';
      default:
        return 'Could not connect to the server. Please check your network connection.';
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {}
    }
    throw Exception('Unexpected response format: ${data.runtimeType}');
  }
}
