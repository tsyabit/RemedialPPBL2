import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/models.dart';
import 'local_store.dart';

class ApiError implements Exception {
  const ApiError(this.code, this.message);
  final int code;
  final String message;
  @override
  String toString() => message;
}

class ApiService {
  ApiService(this.local);
  final LocalStore local;

  Future<dynamic> _request(
    String method,
    String path, {
    Json? body,
    bool auth = false,
    PlatformFile? cv,
    bool multipart = false,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: query);
    final client = http.Client();
    try {
      final headers = {'Accept': 'application/json'};
      if (auth) {
        final session = await local.getSession();
        if (session == null) throw const ApiError(401, 'Sesi telah berakhir.');
        headers['Authorization'] = 'Bearer ${session['token']}';
      }
      final request = multipart
          ? (http.MultipartRequest(method, uri)
              ..fields.addAll(body!.map((k, v) => MapEntry(k, v.toString())))
              ..files.addAll(
                cv == null
                    ? []
                    : [
                        http.MultipartFile.fromBytes(
                          'cv',
                          cv.bytes!,
                          filename: cv.name,
                        ),
                      ],
              ))
          : (http.Request(method, uri)
              ..headers['Content-Type'] = 'application/json'
              ..body = body == null ? '' : jsonEncode(body));
      request.headers.addAll(headers);
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(ApiConfig.timeout);
      final status = response.statusCode;
      dynamic payload;
      try {
        if (response.bodyBytes.isNotEmpty)
          payload = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        if (status >= 200 && status < 300) {
          throw const ApiError(502, 'Respons server tidak berformat JSON.');
        }
      }
      if (status >= 200 && status < 300) return payload;
      final errors = payload is Json ? payload['errors'] : null;
      final detail = errors is Json
          ? errors.values.expand((v) => v is List ? v : [v]).join(' ')
          : '';
      final message = switch (status) {
        401 =>
          auth
              ? 'Sesi telah berakhir. Silakan login kembali.'
              : 'Email atau kata sandi salah.',
        403 => payload is Json && payload['message'] is String
            ? 'Akses ditolak (403). ${payload['message']}'
            : 'Akses ditolak (403).',
        404 => 'Data tidak ditemukan (404).',
        409 => 'Email sudah terdaftar (409).',
        422 => 'Validasi gagal (422). $detail',
        _ => 'Server mengembalikan status $status.',
      };
      throw ApiError(status, message);
    } on TimeoutException {
      throw const ApiError(
        0,
        'Gagal terhubung ke server. Waktu tunggu 10 detik terlampaui.',
      );
    } on http.ClientException {
      throw const ApiError(0, 'Gagal terhubung ke server.');
    } finally {
      client.close();
    }
  }

  Json _object(dynamic value) =>
      (value is Json && value['data'] is Json ? value['data'] : value) as Json;

  Future<List<Json>> _list(
    String path, {
    bool auth = false,
    Map<String, String>? query,
  }) async {
    final items = <Json>[];
    String? page;
    do {
      final payload = await _request(
        'GET',
        path,
        auth: auth,
        query: {...?query, if (page != null) 'page': page},
      );
      final data = payload is Json ? payload['data'] : payload;
      final rows = data is Json ? data['data'] : data;
      items.addAll((rows as List).cast<Json>());
      final pagination = data is Json ? data : payload;
      final next = pagination is Json ? pagination['next_page_url'] : null;
      page = next is String
          ? Uri.tryParse(next)?.queryParameters['page']
          : null;
    } while (page != null);
    return items;
  }

  Future<void> register(Json body) async =>
      await _request('POST', '/register', body: body);
  Future<Json> login(Json body) async =>
      _object(await _request('POST', '/login', body: body));
  Future<Json> me() async => _object(await _request('GET', '/me', auth: true));
  Future<void> logout() async => await _request('POST', '/logout', auth: true);

  Future<List<Lowongan>> lowongan({String? search}) async => (await _list(
    '/lowongan',
    query: search == null ? null : {'search': search},
  )).map(Lowongan.fromJson).toList();
  Future<Lowongan> detail(int id) async =>
      Lowongan.fromJson(_object(await _request('GET', '/lowongan/$id')));
  Future<void> saveLowongan(Json body, int? id) async => await _request(
    id == null ? 'POST' : 'PATCH',
    id == null ? '/lowongan' : '/lowongan/$id',
    auth: true,
    body: body,
  );
  Future<void> deleteLowongan(int id) async =>
      await _request('DELETE', '/lowongan/$id', auth: true);

  Future<List<Lamaran>> lamaran() async =>
      (await _list('/lamaran', auth: true)).map(Lamaran.fromJson).toList();
  Future<void> saveLamaran(
    int? id,
    int jobId,
    String description,
    PlatformFile? cv,
  ) async => await _request(
    'POST',
    id == null ? '/lamaran' : '/lamaran/$id',
    auth: true,
    multipart: true,
    cv: cv,
    body: {
      'lowongan_id': jobId,
      'deskripsi_lamaran': description,
      if (id != null) '_method': 'PATCH',
    },
  );
  Future<void> deleteLamaran(int id) async =>
      await _request('DELETE', '/lamaran/$id', auth: true);
}
