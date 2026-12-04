import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color, DateTimeRange;
// Redundant when the data-type schema export already re-exports it.
// ignore: unnecessary_import
import 'package:from_css_color/from_css_color.dart';

import '/flutter_flow/flutter_flow_util.dart';
import 'api_manager.dart';

export 'api_manager.dart' show ApiCallResponse;

const _kPrivateApiFunctionName = 'ffPrivateApiCall';

class ConsultarCEPCall {
  static Future<ApiCallResponse> call({
    String? cep = '',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'ConsultarCEP',
      apiUrl: 'https://viacep.com.br/ws/${cep}/json/',
      callType: ApiCallType.GET,
      headers: {},
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static String? cep(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.cep''',
      ));
  static dynamic erro(dynamic response) => getJsonField(
        response,
        r'''$.erro''',
      );
  static String? logradouro(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.logradouro''',
      ));
  static String? localidade(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.localidade''',
      ));
  static String? uf(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.uf''',
      ));
  static String? bairro(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.bairro''',
      ));
}

class EnviarCodigoCall {
  static Future<ApiCallResponse> call({
    String? email = '',
  }) async {
    final emailNormalizado = (email ?? '').trim().toLowerCase();
    final ffApiRequestBody = json.encode({
      'email': emailNormalizado,
    });
    return ApiManager.instance.makeApiCall(
      callName: 'EnviarCodigo',
      apiUrl:
          'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/sendgrid/validate',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class VerificarCodigoCall {
  static Future<ApiCallResponse> call({
    String? email = '',
    int? codigoOtp,
  }) async {
    final ffApiRequestBody = '''
{
"email": ${email == null ? 'null' : '"${escapeStringForJson(email)}"'},
"codigo_otp": ${codigoOtp}
}''';
    return ApiManager.instance.makeApiCall(
      callName: 'VerificarCodigo',
      apiUrl:
          'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/sendgrid/verify-code',
      callType: ApiCallType.POST,
      headers: {},
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class ValidarcpfCall {
  static Future<ApiCallResponse> call({
    String? cpf = '',
  }) async {
    final ffApiRequestBody = '''
{
  "cpf": ${cpf == null ? 'null' : '"${escapeStringForJson(cpf)}"'}
}''';
    return ApiManager.instance.makeApiCall(
      callName: 'validarcpf',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:7vdONrhv/Validar_CPF',
      callType: ApiCallType.POST,
      headers: {},
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static bool? valido(dynamic response) => castToType<bool>(getJsonField(
        response,
        r'''$.valido''',
      ));
  static String? mensagem(dynamic response) => castToType<String>(getJsonField(
        response,
        r'''$.mensagem''',
      ));
}

class CadastrarUsuarioCall {
  static Future<ApiCallResponse> call({
    String? name = '',
    String? email = '',
    String? cpf = '',
    String? celular = '',
    String? password = '',
    String? cep = '',
    String? rua = '',
    String? numero = '',
    String? complemento = '',
    String? bairro = '',
    String? cidade = '',
    String? estado = '',
    String? verificationCode = '',
  }) async {
    final emailNormalizado = (email ?? '').trim().toLowerCase();
    final ffApiRequestBody = json.encode({
      'name': name,
      'email': emailNormalizado,
      'cpf': cpf,
      'celular': celular,
      'password': password,
      'cep': cep ?? '',
      'rua': rua ?? '',
      'numero': numero ?? '',
      'complemento': complemento ?? '',
      'bairro': bairro ?? '',
      'cidade': cidade ?? '',
      'estado': estado ?? '',
      'verification_code': (verificationCode ?? '').trim(),
    });
    return ApiManager.instance.makeApiCall(
      callName: 'CadastrarUsuario',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/auth/signup',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class ListarProdutosCall {
  static Future<ApiCallResponse> call() async {
    return ApiManager.instance.makeApiCall(
      callName: 'ListarProdutos',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:H0N82CTu/produto',
      callType: ApiCallType.GET,
      headers: {},
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static List? produtos(dynamic response) => getJsonField(
        response,
        r'''$[:]''',
        true,
      ) as List?;
}

class AutenticarUsuarioCall {
  static Future<ApiCallResponse> call({
    String? email = '',
    String? password = '',
  }) async {
    final ffApiRequestBody = '''
{
  "email": ${email == null ? 'null' : '"${escapeStringForJson(email)}"'},
  "password": ${password == null ? 'null' : '"${escapeStringForJson(password)}"'}
}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AutenticarUsuario',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/auth/login',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class ResetPasswordCall {
  static Future<ApiCallResponse> call({
    String? email = '',
    String? newPassword = '',
  }) async {
    final ffApiRequestBody = '''
{
  "email": ${email == null ? 'null' : '"${escapeStringForJson(email)}"'},
  "new_password": ${newPassword == null ? 'null' : '"${escapeStringForJson(newPassword)}"'}
}''';
    return ApiManager.instance.makeApiCall(
      callName: 'ResetPassword',
      apiUrl:
          'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/auth/reset-password',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class BuscarEnderecoAtualCall {
  static Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'BuscarEnderecoAtual',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LhnJd77U/enderecos/atual',
      callType: ApiCallType.GET,
      headers: {
        'Authorization': 'Bearer ${token}',
      },
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class CreateAsaasPixCall {
  static Future<ApiCallResponse> call({
    int? userId,
    String? email = '',
    String? name = '',
    double? value,
    String? description = '',
  }) async {
    final emailLimpo = (email ?? '').trim().toLowerCase();
    final nomeLimpo = (name ?? '').trim();
    final ffApiRequestBody = json.encode({
      'user_id': (userId != null && userId > 0) ? userId : 0,
      if (emailLimpo.isNotEmpty) 'email': emailLimpo,
      if (nomeLimpo.isNotEmpty) 'name': nomeLimpo,
      'value': value,
      'description': description ?? '',
    });
    return ApiManager.instance.makeApiCall(
      callName: 'CreateAsaasPix',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/asaas/pix',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class ConfirmAsaasPixCall {
  static Future<ApiCallResponse> call({
    String? paymentId = '',
  }) async {
    final ffApiRequestBody = json.encode({
      'payment_id': paymentId ?? '',
    });
    return ApiManager.instance.makeApiCall(
      callName: 'ConfirmAsaasPix',
      apiUrl:
          'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/asaas/pix-confirm',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class SaveCardCall {
  static Future<ApiCallResponse> call({
    int? userId,
    String? holderName = '',
    String? number = '',
    String? expiryMonth = '',
    String? expiryYear = '',
    String? ccv = '',
    String? postalCode = '',
    String? addressNumber = '',
  }) async {
    final ffApiRequestBody = json.encode({
      'user_id': userId,
      'holder_name': holderName ?? '',
      'number': number ?? '',
      'expiry_month': expiryMonth ?? '',
      'expiry_year': expiryYear ?? '',
      'ccv': ccv ?? '',
      'postal_code': postalCode ?? '',
      'address_number': addressNumber ?? '',
    });
    return ApiManager.instance.makeApiCall(
      callName: 'SaveCard',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/cards',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetSavedCardsCall {
  static Future<ApiCallResponse> call({
    int? userId,
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'GetSavedCards',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/cards',
      callType: ApiCallType.GET,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {
        if (userId != null) 'user_id': userId,
      },
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class PayWithAsaasCardCall {
  static Future<ApiCallResponse> call({
    int? userId,
    String? creditCardToken = '',
    double? value,
    String? description = '',
  }) async {
    final ffApiRequestBody = json.encode({
      'user_id': userId,
      'credit_card_token': creditCardToken ?? '',
      'value': value,
      'description': description ?? '',
    });
    return ApiManager.instance.makeApiCall(
      callName: 'PayWithAsaasCard',
      apiUrl:
          'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/asaas/card-payment',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class CreateAsaasCashPaymentCall {
  static Future<ApiCallResponse> call({
    int? userId,
    String? email = '',
    String? name = '',
    double? value,
    String? description = '',
  }) async {
    final emailLimpo = (email ?? '').trim().toLowerCase();
    final nomeLimpo = (name ?? '').trim();
    final ffApiRequestBody = json.encode({
      'user_id': (userId != null && userId > 0) ? userId : 0,
      if (emailLimpo.isNotEmpty) 'email': emailLimpo,
      if (nomeLimpo.isNotEmpty) 'name': nomeLimpo,
      'value': value,
      'description': description ?? '',
    });
    return ApiManager.instance.makeApiCall(
      callName: 'CreateAsaasCashPayment',
      apiUrl:
          'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/asaas/cash-payment',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class CreateOrderCall {
  static Future<ApiCallResponse> call({
    int? userId,
    String? itemsJson = '[]',
    double? total,
    String? address = '',
    String? paymentMethod = '',
    String? status = 'Confirmado',
    String? asaasPaymentId = '',
  }) async {
    final ffApiRequestBody = json.encode({
      'user_id': userId,
      'items_json': itemsJson ?? '[]',
      'total': total,
      'address': address ?? '',
      'payment_method': paymentMethod ?? '',
      'status': status ?? 'Confirmado',
      'asaas_payment_id': asaasPaymentId ?? '',
    });
    return ApiManager.instance.makeApiCall(
      callName: 'CreateOrder',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/orders',
      callType: ApiCallType.POST,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetOrdersCall {
  static Future<ApiCallResponse> call({
    int? userId,
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'GetOrders',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LDo6ioPS/orders',
      callType: ApiCallType.GET,
      headers: {
        'Content-Type': 'application/json',
      },
      params: {
        if (userId != null) 'user_id': userId,
      },
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetCurrentUserCall {
  static Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'GetCurrentUser',
      apiUrl: 'https://x8ki-letl-twmt.n7.xano.io/api:LhnJd77U/auth/me',
      callType: ApiCallType.GET,
      headers: {
        'Authorization': 'Bearer ${token ?? ''}',
        'Content-Type': 'application/json',
      },
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class ApiPagingParams {
  int nextPageNumber = 0;
  int numItems = 0;
  dynamic lastResponse;

  ApiPagingParams({
    required this.nextPageNumber,
    required this.numItems,
    required this.lastResponse,
  });

  @override
  String toString() =>
      'PagingParams(nextPageNumber: $nextPageNumber, numItems: $numItems, lastResponse: $lastResponse,)';
}

String _toEncodable(dynamic item) {
  if (item is DateTime) {
    return item.toIso8601String();
  }
  if (item is Color) {
    return item.toCssString();
  }
  if (item is LatLng) {
    return item.serialize();
  }
  if (item is DateTimeRange) {
    String millis(DateTime d) =>
        '${d.isUtc ? 'u' : 'l'}${d.millisecondsSinceEpoch}';
    return '${millis(item.start)}|${millis(item.end)}';
  }
  if (item is FFPlace) {
    return jsonEncode({
      'latLng': item.latLng.serialize(),
      'name': item.name,
      'address': item.address,
      'city': item.city,
      'state': item.state,
      'country': item.country,
      'zipCode': item.zipCode,
    });
  }
  return item;
}

String _serializeList(List? list) {
  list ??= <String>[];
  try {
    return json.encode(list, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("List serialization failed. Returning empty list.");
    }
    return '[]';
  }
}

String _serializeJson(dynamic jsonVar, [bool isList = false]) {
  jsonVar ??= (isList ? [] : {});
  try {
    return json.encode(jsonVar, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("Json serialization failed. Returning empty json.");
    }
    return isList ? '[]' : '{}';
  }
}

String? escapeStringForJson(String? input) {
  if (input == null) {
    return null;
  }
  final encoded = jsonEncode(input);
  return encoded.substring(1, encoded.length - 1);
}
