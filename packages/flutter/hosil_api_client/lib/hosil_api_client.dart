library hosil_api_client;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Canonical API Error Envelope matching docs/05_api_contract.md §2.4.
/// Dual-compatible with both canonical nested ($.error.*) and legacy flat ($.*) payloads.
class HosilErrorEnvelope {
  final String code;
  final String message;
  final List<String> details;
  final String? path;
  final DateTime timestamp;

  const HosilErrorEnvelope({
    required this.code,
    required this.message,
    required this.details,
    this.path,
    required this.timestamp,
  });

  factory HosilErrorEnvelope.fromJson(Map<String, dynamic> json, {String? fallbackPath}) {
    // 1. Resolve canonical nested error object if present
    final errorObj = json['error'] is Map<String, dynamic>
        ? json['error'] as Map<String, dynamic>
        : json;

    // 2. Extract fields with graceful dual-compatibility fallback
    final code = (errorObj['code'] ?? json['code']) as String? ?? 'UNKNOWN_ERROR';
    final message = (errorObj['message'] ?? json['message']) as String? ?? 'Kutilmagan xatolik yuz berdi';

    final rawDetails = errorObj['details'] ?? json['details'];
    final List<String> details;
    if (rawDetails is List) {
      details = rawDetails.map((e) => e.toString()).toList();
    } else if (rawDetails != null) {
      details = [rawDetails.toString()];
    } else {
      details = const [];
    }

    final path = (errorObj['path'] ?? json['path']) as String? ?? fallbackPath;

    final rawTs = errorObj['timestamp'] ?? json['timestamp'];
    final timestamp = rawTs != null
        ? DateTime.tryParse(rawTs.toString()) ?? DateTime.now()
        : DateTime.now();

    return HosilErrorEnvelope(
      code: code,
      message: message,
      details: details,
      path: path,
      timestamp: timestamp,
    );
  }

  factory HosilErrorEnvelope.fallback(int statusCode, {String? path, String? rawBody}) {
    return HosilErrorEnvelope(
      code: 'HTTP_ERROR_$statusCode',
      message: 'Serverda xatolik yuz berdi ($statusCode)',
      details: rawBody != null && rawBody.isNotEmpty ? [rawBody] : const [],
      path: path,
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      'details': details,
      'path': path,
      'timestamp': timestamp.toIso8601String(),
      'error': {
        'code': code,
        'message': message,
        'details': details,
        'path': path,
        'timestamp': timestamp.toIso8601String(),
      },
    };
  }

  @override
  String toString() => 'HosilErrorEnvelope(code: $code, message: $message, path: $path)';
}

/// Standard exception thrown on non-2xx HTTP responses.
class HosilApiException implements Exception {
  final int statusCode;
  final HosilErrorEnvelope error;

  const HosilApiException({required this.statusCode, required this.error});

  @override
  String toString() => 'HosilApiException($statusCode): [${error.code}] ${error.message}';
}

/// Specialized exception thrown for 401 Unauthorized or 403 Forbidden responses.
class HosilAuthException extends HosilApiException {
  final bool isForbidden;

  const HosilAuthException({
    required super.statusCode,
    required super.error,
    this.isForbidden = false,
  });

  @override
  String toString() =>
      'HosilAuthException($statusCode, isForbidden: $isForbidden): [${error.code}] ${error.message}';
}

/// Exception thrown on network connectivity failure, DNS lookup failure, or request timeout.
class HosilNetworkException implements Exception {
  final String message;
  final bool isTimeout;
  final Object? originalError;

  const HosilNetworkException({
    required this.message,
    this.isTimeout = false,
    this.originalError,
  });

  @override
  String toString() => 'HosilNetworkException(isTimeout: $isTimeout): $message';
}

/// Abstract contract for session and secure token storage.
/// Implementations must use platform secure storage (e.g. FlutterSecureStorage)
/// rather than unencrypted SharedPreferences for production compliance.
abstract class SessionManagerPort {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<UserSession?> getSession();
  Future<void> saveSession(UserSession session);
  Future<void> clearSession();
}

/// Default in-memory session manager implementing SessionManagerPort.
class InMemorySessionManager implements SessionManagerPort {
  UserSession? _session;

  @override
  Future<String?> getAccessToken() async => _session?.accessToken;

  @override
  Future<String?> getRefreshToken() async => _session?.refreshToken;

  @override
  Future<UserSession?> getSession() async => _session;

  @override
  Future<void> saveSession(UserSession session) async {
    _session = session;
  }

  @override
  Future<void> clearSession() async {
    _session = null;
  }
}

/// Hardened REST API Client for Hosil mobile applications.
/// Supports configurable base URL, timeouts, empty responses, dual error envelope parsing,
/// and prevents token leakage in error reports.
class HosilApiClient {
  /// Base API URL. Can be supplied via environment variable HOSIL_API_BASE_URL.
  static const String defaultBaseUrl = String.fromEnvironment(
    'HOSIL_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/api/v1',
  );

  final String baseUrl;
  final Duration timeout;
  final http.Client _httpClient;
  final SessionManagerPort? sessionManager;
  String? _authToken;

  HosilApiClient({
    String? baseUrl,
    this.timeout = const Duration(seconds: 15),
    http.Client? httpClient,
    this.sessionManager,
  })  : baseUrl = (baseUrl ?? defaultBaseUrl).replaceAll(RegExp(r'/+$'), ''),
        _httpClient = httpClient ?? http.Client();

  /// Sets the JWT Bearer token for subsequent authenticated requests.
  /// Pass null or empty string to clear the token.
  void setAuthToken(String? token) {
    if (token != null && token.trim().isNotEmpty) {
      _authToken = token.trim();
    } else {
      _authToken = null;
    }
  }

  /// Whether an auth token is currently configured on the client.
  bool get isAuthenticated => _authToken != null;

  Map<String, String> _buildHeaders({String? idempotencyKey}) {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    if (idempotencyKey != null && idempotencyKey.trim().isNotEmpty) {
      headers['Idempotency-Key'] = idempotencyKey.trim();
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, dynamic>? queryParameters]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final fullUrl = '$baseUrl$cleanPath';
    final uri = Uri.parse(fullUrl);
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    final queryMap = <String, String>{};
    queryParameters.forEach((key, value) {
      if (value != null) {
        queryMap[key] = value.toString();
      }
    });

    return uri.replace(queryParameters: queryMap);
  }

  /// Pings the platform health endpoint to verify backend connectivity.
  Future<bool> checkHealth() async {
    try {
      final response = await _httpClient
          .get(_buildUri('/health'), headers: _buildHeaders())
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) {
          return decoded['status'] == 'UP';
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Executes a GET request expecting a JSON Map object response.
  Future<Map<String, dynamic>> getJsonMap(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final result = await get(path, queryParameters: queryParameters);
    if (result is Map<String, dynamic>) {
      return result;
    }
    throw HosilApiException(
      statusCode: 200,
      error: HosilErrorEnvelope(
        code: 'UNEXPECTED_RESPONSE_TYPE',
        message: 'Kutilgan Map oʻrniga boshqa turdagi maʼlumot qaytdi',
        details: [result.runtimeType.toString()],
        path: path,
        timestamp: DateTime.now(),
      ),
    );
  }

  /// Executes a GET request expecting a JSON List array response.
  Future<List<dynamic>> getJsonList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final result = await get(path, queryParameters: queryParameters);
    if (result is List<dynamic>) {
      return result;
    }
    throw HosilApiException(
      statusCode: 200,
      error: HosilErrorEnvelope(
        code: 'UNEXPECTED_RESPONSE_TYPE',
        message: 'Kutilgan List oʻrniga boshqa turdagi maʼlumot qaytdi',
        details: [result.runtimeType.toString()],
        path: path,
        timestamp: DateTime.now(),
      ),
    );
  }

  /// Executes a generic GET request returning dynamic (Map, List, or null).
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    final uri = _buildUri(path, queryParameters);
    try {
      final response = await _httpClient
          .get(uri, headers: _buildHeaders())
          .timeout(timeout);
      return _handleResponse(response, path);
    } on TimeoutException catch (e) {
      throw HosilNetworkException(
        message: 'Server javob berish vaqti tugadi (timeout). Iltimos, qaytadan urinib koʻring.',
        isTimeout: true,
        originalError: e,
      );
    } on SocketException catch (e) {
      throw HosilNetworkException(
        message: 'Internet aloqasi mavjud emas yoki server bilan bogʻlanib boʻlmadi.',
        isTimeout: false,
        originalError: e,
      );
    } on http.ClientException catch (e) {
      throw HosilNetworkException(
        message: 'Tarmoq xatosi: serverga ulanish amalga oshmadi.',
        isTimeout: false,
        originalError: e,
      );
    }
  }

  /// Executes a POST request with optional body and idempotency key.
  Future<dynamic> post(
    String path, {
    dynamic body,
    String? idempotencyKey,
  }) async {
    final uri = _buildUri(path);
    try {
      final response = await _httpClient
          .post(
            uri,
            headers: _buildHeaders(idempotencyKey: idempotencyKey),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(timeout);
      return _handleResponse(response, path);
    } on TimeoutException catch (e) {
      throw HosilNetworkException(
        message: 'Server javob berish vaqti tugadi (timeout). Iltimos, qaytadan urinib koʻring.',
        isTimeout: true,
        originalError: e,
      );
    } on SocketException catch (e) {
      throw HosilNetworkException(
        message: 'Internet aloqasi mavjud emas yoki server bilan bogʻlanib boʻlmadi.',
        isTimeout: false,
        originalError: e,
      );
    } on http.ClientException catch (e) {
      throw HosilNetworkException(
        message: 'Tarmoq xatosi: serverga ulanish amalga oshmadi.',
        isTimeout: false,
        originalError: e,
      );
    }
  }

  /// Processes the raw HTTP response, extracting JSON or throwing typed exceptions.
  dynamic _handleResponse(http.Response response, String requestPath) {
    // 1. Handle HTTP 204 No Content or empty bodies on 2xx
    if (response.statusCode == 204 || (response.statusCode >= 200 && response.statusCode < 300 && response.bodyBytes.isEmpty)) {
      return <String, dynamic>{};
    }

    dynamic decoded;
    try {
      final text = utf8.decode(response.bodyBytes).trim();
      if (text.isEmpty) {
        decoded = <String, dynamic>{};
      } else {
        decoded = jsonDecode(text);
      }
    } catch (_) {
      // Body is not valid JSON
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return <String, dynamic>{'raw': utf8.decode(response.bodyBytes)};
      }
      throw HosilApiException(
        statusCode: response.statusCode,
        error: HosilErrorEnvelope.fallback(
          response.statusCode,
          path: requestPath,
          rawBody: utf8.decode(response.bodyBytes),
        ),
      );
    }

    // 2. Handle 2xx success
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    // 3. Handle non-2xx error responses
    HosilErrorEnvelope envelope;
    if (decoded is Map<String, dynamic>) {
      envelope = HosilErrorEnvelope.fromJson(decoded, fallbackPath: requestPath);
    } else {
      envelope = HosilErrorEnvelope.fallback(
        response.statusCode,
        path: requestPath,
        rawBody: decoded.toString(),
      );
    }

    if (response.statusCode == 401) {
      throw HosilAuthException(
        statusCode: 401,
        error: envelope,
        isForbidden: false,
      );
    }
    if (response.statusCode == 403) {
      throw HosilAuthException(
        statusCode: 403,
        error: envelope,
        isForbidden: true,
      );
    }

    throw HosilApiException(
      statusCode: response.statusCode,
      error: envelope,
    );
  }

  /// Requests a phone OTP challenge.
  /// Throws HosilApiException with code 'TELEGRAM_LINK_REQUIRED' if Telegram linking is required.
  Future<OtpChallenge> requestOtp(String phoneNumber) async {
    final response = await post('/auth/otp/request', body: {'phoneNumber': phoneNumber});
    return OtpChallenge.fromJson(response as Map<String, dynamic>);
  }

  /// Initiates a Telegram linking session, returning the token and deep link.
  Future<TelegramLinkSession> createTelegramLinkSession(String phoneNumber) async {
    final response = await post('/auth/telegram/link-session', body: {'phoneNumber': phoneNumber});
    return TelegramLinkSession.fromJson(response as Map<String, dynamic>);
  }

  /// Checks whether a linking session has been completed via Telegram using a cryptographic sessionToken.
  Future<bool> checkTelegramLinkStatus(String sessionToken) async {
    final response = await post('/auth/telegram/status', body: {'sessionToken': sessionToken});
    return (response as Map<String, dynamic>)['isLinked'] == true;
  }

  /// Verifies an OTP code and establishes an authenticated session.
  Future<UserSession> verifyOtp({
    required String challengeId,
    required String otpCode,
    String? deviceFingerprint,
    String? userAgent,
  }) async {
    final response = await post(
      '/auth/otp/verify',
      body: {
        'challengeId': challengeId,
        'otpCode': otpCode,
        'deviceFingerprint': deviceFingerprint ?? 'Hosil-Mobile-Client',
        'userAgent': userAgent ?? 'HosilMobile/1.0',
      },
    );

    final map = response as Map<String, dynamic>;
    final userMap = map['user'] as Map<String, dynamic>? ?? {};

    final session = UserSession(
      userId: userMap['id'] as String? ?? userMap['userId'] as String? ?? '',
      phoneNumber: userMap['phoneNumber'] as String? ?? '',
      accessToken: map['accessToken'] as String? ?? '',
      refreshToken: map['refreshToken'] as String?,
      expiresAt: DateTime.now().add(Duration(seconds: (map['expiresInSeconds'] as num?)?.toInt() ?? (map['expiresIn'] as num?)?.toInt() ?? 900)),
      roles: (userMap['roles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
    );

    setAuthToken(session.accessToken);
    if (sessionManager != null) {
      await sessionManager!.saveSession(session);
    }
    return session;
  }

  /// Restores session on app startup. If expired, attempts refresh token rotation.
  Future<UserSession?> restoreSession() async {
    if (sessionManager == null) return null;
    final session = await sessionManager!.getSession();
    if (session == null) {
      setAuthToken(null);
      return null;
    }

    if (!session.isExpired) {
      setAuthToken(session.accessToken);
      return session;
    }

    if (session.refreshToken != null && session.refreshToken!.isNotEmpty) {
      try {
        return await refreshAccessToken();
      } catch (_) {
        await sessionManager!.clearSession();
        setAuthToken(null);
        return null;
      }
    } else {
      await sessionManager!.clearSession();
      setAuthToken(null);
      return null;
    }
  }

  /// Refreshes the access token using the stored refresh token per docs/05_api_contract.md §3.1.
  /// Rotates tokens in session storage and updates client authorization header.
  Future<UserSession> refreshAccessToken({String? deviceFingerprint}) async {
    final currentSession = await sessionManager?.getSession();
    final refreshToken = await sessionManager?.getRefreshToken() ?? currentSession?.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      throw HosilAuthException(
        statusCode: 401,
        error: HosilErrorEnvelope(
          code: 'AUTHENTICATION_REQUIRED',
          message: 'Refresh token mavjud emas',
          details: const [],
          timestamp: DateTime.now(),
        ),
      );
    }

    try {
      final response = await post(
        '/auth/token/refresh',
        body: {
          'refreshToken': refreshToken,
          'deviceFingerprint': deviceFingerprint ?? 'Hosil-Mobile-Client',
        },
      );

      final map = response as Map<String, dynamic>;
      final newAccessToken = map['accessToken'] as String? ?? '';
      final newRefreshToken = map['refreshToken'] as String? ?? refreshToken;
      final expiresIn = (map['expiresInSeconds'] as num?)?.toInt() ?? 900;

      final updatedSession = currentSession != null
          ? currentSession.copyWith(
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
              expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
            )
          : UserSession(
              userId: '',
              phoneNumber: '',
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
              expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
            );

      setAuthToken(newAccessToken);
      if (sessionManager != null) {
        await sessionManager!.saveSession(updatedSession);
      }
      return updatedSession;
    } on HosilAuthException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        setAuthToken(null);
        if (sessionManager != null) {
          await sessionManager!.clearSession();
        }
      }
      rethrow;
    }
  }

  // =========================================================================
  // Payment Lifecycle Endpoints (PAY-001, PAY-002, PAY-004)
  // =========================================================================

  /// Initiates a payment attempt for a payable order (/api/v1/payments/initiate).
  Future<PaymentModel> initiatePayment({
    required String orderId,
    String providerName = 'MOCK_SANDBOX',
    String? idempotencyKey,
  }) async {
    final response = await post(
      '/payments/initiate',
      body: {
        'orderId': orderId,
        'providerName': providerName,
      },
      idempotencyKey: idempotencyKey,
    );

    return PaymentModel.fromJson(response as Map<String, dynamic>);
  }

  /// Retrieves payment details by payment ID (/api/v1/payments/{paymentId}).
  Future<PaymentModel> getPayment(String paymentId) async {
    final response = await getJsonMap('/payments/$paymentId');
    return PaymentModel.fromJson(response);
  }

  /// Retrieves all payment attempts for a given order (/api/v1/payments/order/{orderId}).
  Future<List<PaymentModel>> getPaymentsByOrder(String orderId) async {
    final list = await getJsonList('/payments/order/$orderId');
    return list.map((item) => PaymentModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// Simulates sandbox payment capture (/api/v1/payments/mock-sandbox/simulate-capture).
  Future<PaymentWebhookResultModel> simulateSandboxCapture({
    String? paymentId,
    String? paymentIntentReference,
    bool success = true,
    String? failureReason,
  }) async {
    final body = <String, dynamic>{
      'success': success,
    };
    if (paymentId != null) body['paymentId'] = paymentId;
    if (paymentIntentReference != null) body['paymentIntentReference'] = paymentIntentReference;
    if (failureReason != null) body['failureReason'] = failureReason;

    final response = await post('/payments/mock-sandbox/simulate-capture', body: body);
    return PaymentWebhookResultModel.fromJson(response as Map<String, dynamic>);
  }

  /// Submits a crop leaf image for diagnostic scanning (/api/v1/farm/crop-health/diagnoses).
  Future<CropDiseaseDiagnosisModel> submitCropDiagnosis({
    required List<int> imageBytes,
    required String filename,
    required String cropType,
    String? farmId,
    String? fieldId,
    String? cropCycleId,
    String? userNotes,
    String? idempotencyKey,
  }) async {
    final queryParams = <String, String>{
      'cropType': cropType,
      if (farmId != null) 'farmId': farmId,
      if (fieldId != null) 'fieldId': fieldId,
      if (cropCycleId != null) 'cropCycleId': cropCycleId,
      if (userNotes != null) 'userNotes': userNotes,
    };

    final uri = _buildUri('/farm/crop-health/diagnoses', queryParams);
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(_buildHeaders(idempotencyKey: idempotencyKey));

    final multipartFile = http.MultipartFile.fromBytes(
      'image',
      imageBytes,
      filename: filename,
    );
    request.files.add(multipartFile);

    try {
      final streamedResponse = await _httpClient.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);
      final result = _handleResponse(response, '/farm/crop-health/diagnoses');
      return CropDiseaseDiagnosisModel.fromJson(result as Map<String, dynamic>);
    } on TimeoutException catch (e) {
      throw HosilNetworkException(
        message: 'Server javob berish vaqti tugadi (timeout). Iltimos, qaytadan urinib koʻring.',
        isTimeout: true,
        originalError: e,
      );
    } on SocketException catch (e) {
      throw HosilNetworkException(
        message: 'Internet aloqasi mavjud emas yoki server bilan bogʻlanib boʻlmadi.',
        isTimeout: false,
        originalError: e,
      );
    } catch (e) {
      if (e is HosilApiException || e is HosilNetworkException) rethrow;
      throw HosilNetworkException(
        message: 'Tarmoq xatosi: serverga ulanish amalga oshmadi.',
        isTimeout: false,
        originalError: e,
      );
    }
  }

  /// Retrieves a specific diagnosis by ID (/api/v1/farm/crop-health/diagnoses/{id}).
  Future<CropDiseaseDiagnosisModel> getCropDiagnosis(String id) async {
    final response = await getJsonMap('/farm/crop-health/diagnoses/$id');
    return CropDiseaseDiagnosisModel.fromJson(response);
  }

  /// Lists previous crop health diagnoses for user or farm (/api/v1/farm/crop-health/diagnoses).
  Future<List<CropDiseaseDiagnosisModel>> listCropDiagnoses({String? farmId}) async {
    final queryParams = <String, dynamic>{
      if (farmId != null) 'farmId': farmId,
    };
    final response = await getJsonMap('/farm/crop-health/diagnoses', queryParameters: queryParams);
    final content = response['content'] as List<dynamic>? ?? [];
    return content.map((e) => CropDiseaseDiagnosisModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Retries a diagnosis inference (/api/v1/farm/crop-health/diagnoses/{id}/retry).
  Future<CropDiseaseDiagnosisModel> retryCropDiagnosis(String id) async {
    final response = await post('/farm/crop-health/diagnoses/$id/retry', body: {});
    return CropDiseaseDiagnosisModel.fromJson(response as Map<String, dynamic>);
  }

  /// Converts a diagnosis into a farm activity (/api/v1/farm/crop-health/diagnoses/{id}/convert-to-activity).
  Future<Map<String, dynamic>> convertDiagnosisToActivity(
    String id, {
    String? activityType,
    String? additionalNotes,
  }) async {
    final body = <String, dynamic>{
      if (activityType != null) 'activityType': activityType,
      if (additionalNotes != null) 'additionalNotes': additionalNotes,
    };
    final response = await post('/farm/crop-health/diagnoses/$id/convert-to-activity', body: body);
    return response as Map<String, dynamic>;
  }

  // =========================================================================
  // Equipment & Leasing Operations (Milestone 9)
  // =========================================================================

  /// Lists equipment listings with optional category, region, and availability filters.
  Future<List<EquipmentListingModel>> listEquipment({
    String? category,
    String? region,
    String? availabilityStatus,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, dynamic>{
      if (category != null && category.isNotEmpty) 'category': category,
      if (region != null && region.isNotEmpty) 'region': region,
      if (availabilityStatus != null && availabilityStatus.isNotEmpty) 'availabilityStatus': availabilityStatus,
      'page': page,
      'size': size,
    };
    final response = await getJsonMap('/logistics/equipment', queryParameters: queryParams);
    final content = response['content'] as List<dynamic>? ?? [];
    return content.map((e) => EquipmentListingModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Retrieves an equipment listing by ID.
  Future<EquipmentListingModel> getEquipment(String id) async {
    final response = await getJsonMap('/logistics/equipment/$id');
    return EquipmentListingModel.fromJson(response);
  }

  /// Submits an active leasing application.
  Future<LeasingApplicationModel> submitLeasingApplication({
    required String equipmentId,
    required String applicantName,
    required String applicantPhone,
    required int desiredTermMonths,
    required double proposedDownPayment,
    String? farmId,
    String? applicantBusinessType,
    String? intendedUseNotes,
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      'equipmentId': equipmentId,
      'applicantName': applicantName,
      'applicantPhone': applicantPhone,
      'desiredTermMonths': desiredTermMonths,
      'proposedDownPayment': proposedDownPayment,
      if (farmId != null) 'farmId': farmId,
      if (applicantBusinessType != null) 'applicantBusinessType': applicantBusinessType,
      if (intendedUseNotes != null) 'intendedUseNotes': intendedUseNotes,
      if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
    };
    final response = await post(
      '/logistics/leasing/applications',
      body: body,
      idempotencyKey: idempotencyKey,
    );
    return LeasingApplicationModel.fromJson(response as Map<String, dynamic>);
  }

  /// Saves a draft leasing application.
  Future<LeasingApplicationModel> saveDraftLeasingApplication({
    required String equipmentId,
    required String applicantName,
    required String applicantPhone,
    required int desiredTermMonths,
    required double proposedDownPayment,
    String? farmId,
    String? applicantBusinessType,
    String? intendedUseNotes,
    String? idempotencyKey,
  }) async {
    final body = <String, dynamic>{
      'equipmentId': equipmentId,
      'applicantName': applicantName,
      'applicantPhone': applicantPhone,
      'desiredTermMonths': desiredTermMonths,
      'proposedDownPayment': proposedDownPayment,
      if (farmId != null) 'farmId': farmId,
      if (applicantBusinessType != null) 'applicantBusinessType': applicantBusinessType,
      if (intendedUseNotes != null) 'intendedUseNotes': intendedUseNotes,
      if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
    };
    final response = await post(
      '/logistics/leasing/applications/draft',
      body: body,
      idempotencyKey: idempotencyKey,
    );
    return LeasingApplicationModel.fromJson(response as Map<String, dynamic>);
  }

  /// Lists the authenticated user's leasing applications.
  Future<List<LeasingApplicationModel>> getMyLeasingApplications({
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, dynamic>{
      if (status != null && status.isNotEmpty) 'status': status,
      'page': page,
      'size': size,
    };
    final response = await getJsonMap('/logistics/leasing/applications', queryParameters: queryParams);
    final content = response['content'] as List<dynamic>? ?? [];
    return content.map((e) => LeasingApplicationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Gets a specific leasing application by ID.
  Future<LeasingApplicationModel> getLeasingApplication(String id) async {
    final response = await getJsonMap('/logistics/leasing/applications/$id');
    return LeasingApplicationModel.fromJson(response);
  }

  /// Withdraws or cancels an application in a permitted state.
  Future<LeasingApplicationModel> withdrawLeasingApplication(String id, {String? reason}) async {
    final body = <String, dynamic>{
      if (reason != null) 'reason': reason,
    };
    final response = await post('/logistics/leasing/applications/$id/withdraw', body: body);
    return LeasingApplicationModel.fromJson(response as Map<String, dynamic>);
  }

  /// Prepares a contract from an approved application.
  Future<LeasingContractModel> prepareLeasingContract(String applicationId) async {
    final response = await post('/logistics/leasing/contracts/prepare/$applicationId', body: {});
    return LeasingContractModel.fromJson(response as Map<String, dynamic>);
  }

  /// Gets a contract by ID.
  Future<LeasingContractModel> getLeasingContract(String contractId) async {
    final response = await getJsonMap('/logistics/leasing/contracts/$contractId');
    return LeasingContractModel.fromJson(response);
  }

  /// Gets a contract by its source application ID.
  Future<LeasingContractModel> getLeasingContractByApplication(String applicationId) async {
    final response = await getJsonMap('/logistics/leasing/contracts/by-application/$applicationId');
    return LeasingContractModel.fromJson(response);
  }

  /// Signs and activates a leasing contract.
  Future<LeasingContractModel> signLeasingContract(String contractId) async {
    final response = await post('/logistics/leasing/contracts/$contractId/sign', body: {});
    return LeasingContractModel.fromJson(response as Map<String, dynamic>);
  }

  /// Retrieves the repayment schedule installments for a contract.
  Future<List<RepaymentScheduleItemModel>> getRepaymentSchedule(String contractId) async {
    final response = await getJsonList('/logistics/leasing/contracts/$contractId/repayment-schedule');
    return response.map((e) => RepaymentScheduleItemModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  // =========================================================================
  // Reputation & Reviews Methods (docs/12_reputation_and_reviews.md, REV-001..REV-010)
  // =========================================================================

  /// Submits a transaction-verified review for an order.
  Future<ReviewModel> submitOrderReview(
    String orderId, {
    required String reviewType,
    String? orderItemId,
    required int overallRating,
    Map<String, int>? dimensionScores,
    String? commentary,
  }) async {
    final body = <String, dynamic>{
      'reviewType': reviewType,
      if (orderItemId != null) 'orderItemId': orderItemId,
      'overallRating': overallRating,
      if (dimensionScores != null) 'dimensionScores': dimensionScores,
      if (commentary != null) 'commentary': commentary,
    };
    final response = await post('/orders/$orderId/reviews', body: body);
    return ReviewModel.fromJson(response as Map<String, dynamic>);
  }

  /// Retrieves order reviews and submission status for an authenticated participant.
  Future<OrderReviewsSummaryModel> getOrderReviews(String orderId) async {
    final response = await getJsonMap('/orders/$orderId/reviews');
    return OrderReviewsSummaryModel.fromJson(response);
  }

  /// Submits a single factual rebuttal to a published review within 7 days.
  Future<ReviewResponseModel> submitReviewRebuttal(
    String reviewId, {
    required String responseText,
  }) async {
    final response = await post('/reputation/reviews/$reviewId/rebuttal', body: {
      'responseText': responseText,
    });
    return ReviewResponseModel.fromJson(response as Map<String, dynamic>);
  }

  /// Reports a review for policy violation inspection.
  Future<Map<String, dynamic>> reportReview(
    String reviewId, {
    required String reasonCode,
    String? details,
  }) async {
    final body = <String, dynamic>{
      'reasonCode': reasonCode,
      if (details != null) 'details': details,
    };
    final response = await post('/reputation/reviews/$reviewId/reports', body: body);
    return response as Map<String, dynamic>;
  }

  /// Retrieves public user reputation summary (rating, reviews count, completed orders).
  Future<UserReputationModel> getUserReputation(String userId, {String role = 'SELLER'}) async {
    final response = await getJsonMap('/reputation/users/$userId', queryParameters: {'role': role});
    return UserReputationModel.fromJson(response);
  }

  /// Retrieves published reviews for a user.
  Future<List<ReviewModel>> getUserReviews(String userId, {String? reviewType}) async {
    final queryParams = <String, dynamic>{
      if (reviewType != null) 'type': reviewType,
    };
    final response = await getJsonList('/reputation/users/$userId/reviews', queryParameters: queryParams);
    return response.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Retrieves product reputation summary for a listing.
  Future<ProductReputationModel> getProductReputation(String listingId) async {
    final response = await getJsonMap('/reputation/listings/$listingId');
    return ProductReputationModel.fromJson(response);
  }

  /// Retrieves published product reviews for a listing.
  Future<List<ReviewModel>> getProductReviews(String listingId) async {
    final response = await getJsonList('/reputation/listings/$listingId/reviews');
    return response.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Logs out by revoking the refresh token and clearing the local session.
  Future<void> logout() async {
    final refreshToken = await sessionManager?.getRefreshToken();
    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await post('/auth/logout', body: {'refreshToken': refreshToken});
      } catch (_) {
        // Best effort logout on server
      }
    }
    setAuthToken(null);
    if (sessionManager != null) {
      await sessionManager!.clearSession();
    }
  }

  void dispose() {
    _httpClient.close();
  }
}
