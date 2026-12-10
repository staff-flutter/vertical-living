import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/bloc/loading/loading_manager.dart';
import 'package:vertical_living/bloc/loading/loading_bloc.dart';

class FakeHttpClientAdapter implements HttpClientAdapter {
  final List<dynamic> responses;
  int callCount = 0;

  FakeHttpClientAdapter(this.responses);

  @override
  Future<ResponseBody> fetch(
      RequestOptions options, Stream<List<int>>? requestStream, Future<dynamic>? cancelFuture) async {
    final response = responses[callCount % responses.length];
    callCount++;
    if (response is DioException) {
      // Need to attach requestOptions to the exception
      throw response.copyWith(requestOptions: options);
    } else if (response is ResponseBody) {
      return response;
    }
    throw Exception('Invalid response type in FakeHttpClientAdapter');
  }

  @override
  void close({bool force = false}) {}
}



class MockLoadingBloc extends LoadingBloc {
  int showCount = 0;
  int hideCount = 0;

  @override
  void showLoading({String? message}) {
    showCount++;
    super.showLoading(message: message);
  }

  @override
  void hideLoading() {
    hideCount++;
    super.hideLoading();
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      return '.';
    });
  });
  
  late MockLoadingBloc mockLoadingBloc;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ApiService.initialize();
    mockLoadingBloc = MockLoadingBloc();
    LoadingManager.initialize(mockLoadingBloc);
    LoadingManager.resetLoading();
  });

  test('GET failing twice then succeeding makes 3 attempts and counter ends at 0', () async {
    final adapter = FakeHttpClientAdapter([
      DioException(
        requestOptions: RequestOptions(path: '/test', extra: {'showLoading': true}),
        type: DioExceptionType.receiveTimeout,
      ),
      DioException(
        requestOptions: RequestOptions(path: '/test', extra: {'showLoading': true}),
        type: DioExceptionType.receiveTimeout,
      ),
      ResponseBody.fromString('{"ok": true}', 200),
    ]);
    ApiService.dio.httpClientAdapter = adapter;

    final response = await ApiService.dio.get('/test', options: Options(extra: {'showLoading': true}));
    
    expect(adapter.callCount, 3);
    expect(response.statusCode, 200);
    expect(LoadingManager.activeRequests, 0);
    expect(mockLoadingBloc.showCount, 1);
    expect(mockLoadingBloc.hideCount, 1);
  });

  test('GET failing 3 times makes 3 attempts, one mapped error and counter at 0', () async {
    final adapter = FakeHttpClientAdapter([
      DioException(
        requestOptions: RequestOptions(path: '/test', extra: {'showLoading': true}),
        type: DioExceptionType.receiveTimeout,
      ),
    ]);
    ApiService.dio.httpClientAdapter = adapter;

    try {
      await ApiService.dio.get('/test', options: Options(extra: {'showLoading': true}));
      fail('Should throw');
    } on DioException catch (e) {
      expect(adapter.callCount, 3);
      expect(e.error.toString(), contains('Request timeout'));
      expect(LoadingManager.activeRequests, 0);
      expect(mockLoadingBloc.showCount, 1);
      expect(mockLoadingBloc.hideCount, 1);
    }
  });

  test('POST failing makes 1 attempt', () async {
    final adapter = FakeHttpClientAdapter([
      DioException(
        requestOptions: RequestOptions(path: '/test', extra: {'showLoading': true}),
        type: DioExceptionType.receiveTimeout,
      ),
    ]);
    ApiService.dio.httpClientAdapter = adapter;

    try {
      await ApiService.dio.post('/test', options: Options(extra: {'showLoading': true}));
      fail('Should throw');
    } on DioException catch (e) {
      expect(adapter.callCount, 1);
      expect(LoadingManager.activeRequests, 0);
      expect(mockLoadingBloc.showCount, 1);
      expect(mockLoadingBloc.hideCount, 1);
    }
  });

  test('401 makes 1 attempt', () async {
    final adapter = FakeHttpClientAdapter([
      DioException(
        requestOptions: RequestOptions(path: '/test', extra: {'showLoading': true}),
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: RequestOptions(path: '/test'), statusCode: 401),
      ),
    ]);
    ApiService.dio.httpClientAdapter = adapter;

    try {
      await ApiService.dio.get('/test', options: Options(extra: {'showLoading': true}));
      fail('Should throw');
    } on DioException catch (e) {
      expect(adapter.callCount, 1);
      expect(e.error.toString(), contains('Session expired'));
      expect(LoadingManager.activeRequests, 0);
      expect(mockLoadingBloc.showCount, 1);
      expect(mockLoadingBloc.hideCount, 1);
    }
  });

  test('4xx other than 401 makes 1 attempt', () async {
    final adapter = FakeHttpClientAdapter([
      DioException(
        requestOptions: RequestOptions(path: '/test', extra: {'showLoading': true}),
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: RequestOptions(path: '/test'), statusCode: 403),
      ),
    ]);
    ApiService.dio.httpClientAdapter = adapter;

    try {
      await ApiService.dio.get('/test', options: Options(extra: {'showLoading': true}));
      fail('Should throw');
    } on DioException catch (e) {
      expect(adapter.callCount, 1);
      expect(LoadingManager.activeRequests, 0);
      expect(mockLoadingBloc.showCount, 1);
      expect(mockLoadingBloc.hideCount, 1);
    }
  });
}
