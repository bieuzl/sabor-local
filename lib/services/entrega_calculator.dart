import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import '/app_state.dart';
import '/custom_code/widgets/mapa_rastreio_pedido.dart' show kGoogleMapsApiKey;

/// Serviço centralizado de cálculo real de distância, tempo (com trânsito real)
/// e taxa de entrega saindo da cozinha Sabor Mineiro (Rua Cubatão, 726 — Paraíso, São Paulo - SP).
class EntregaCalculator {
  static const String origemEnderecoApi =
      'Rua Cubatão, 726, Paraíso, São Paulo - SP, Brasil';
  static const double origemLat = -23.5756;
  static const double origemLng = -46.6423;
  static const int segundosConfirmacaoLoja = 20;
  static const int minutosPreparoBaseCozinha = 6;
  static const int minutosPorPratoAdicional = 2;
  static const double metaFreteGratisReais = 59.90;
  static const double raioMaximoKm = 25.0;

  static Future<void>? _calculoEmAndamento;
  static String _assinaturaEmAndamento = '';

  static bool get _temChaveGoogleValida {
    final k = kGoogleMapsApiKey.trim();
    return k.isNotEmpty &&
        k != 'COLE_SUA_GOOGLE_MAPS_API_KEY_AQUI' &&
        !k.contains('COLE_SUA');
  }

  /// Tempo de preparo proporcional à quantidade de itens:
  /// 6 min base + 2 min por prato adicional.
  static int calcularSegundosPreparo(int qtdItens) {
    final qtd = math.max(1, qtdItens);
    return (minutosPreparoBaseCozinha +
            (qtd - 1) * minutosPorPratoAdicional) *
        60;
  }

  /// Tabela real de frete por distância (saindo da Rua Cubatão, 726 — Paraíso, SP)
  static double calcularTaxaBasePorDistancia(double distanciaKm) {
    if (distanciaKm <= 3.0) return 5.90;
    if (distanciaKm <= 6.0) return 8.90;
    if (distanciaKm <= 10.0) return 11.90;
    if (distanciaKm <= raioMaximoKm) {
      final valor = 14.90 + ((distanciaKm - 10.0) * 1.20);
      return double.parse(valor.toStringAsFixed(2));
    }
    return 0.0;
  }

  static String formatarDistanciaKm(double km) {
    if (km < 1.0) {
      final m = (km * 1000).round().clamp(100, 999);
      return '$m m';
    }
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  static String formatarFaixaTempo(int tempoTotalMinutos) {
    final base = tempoTotalMinutos.clamp(12, 120);
    final minFaixa = math.max(12, base - 3);
    final maxFaixa = minFaixa + 10;
    return '$minFaixa–$maxFaixa min';
  }

  /// Fator realista de trânsito urbano em São Paulo quando usado fallback offline/OSRM.
  static double _fatorTransitoUrbanoSpAgora() {
    final agora = DateTime.now();
    final minDia = agora.hour * 60 + agora.minute;
    // Horários de pico em SP (almoço 11:30–14:00 e fim de tarde 17:30–20:30)
    final picoAlmoco = minDia >= 690 && minDia <= 840;
    final picoTarde = minDia >= 1050 && minDia <= 1230;
    if (picoAlmoco || picoTarde) return 1.20;
    return 1.04;
  }

  static Map<String, dynamic>? _enderecoAtivo(FFAppState estado) {
    final lista = estado.enderecosSalvos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (lista.isEmpty) return null;
    final padrao = lista.where((e) => e['padrao'] == true).toList();
    return padrao.isNotEmpty ? padrao.first : lista.first;
  }

  static String montarQueryEndereco(Map<String, dynamic>? end) {
    if (end == null) return '';
    final rua = (end['rua'] ?? end['logradouro'] ?? '').toString().trim();
    final numero = (end['numero'] ?? '').toString().trim();
    final bairro = (end['bairro'] ?? '').toString().trim();
    final cidade = (end['cidade'] ?? '').toString().trim();
    final uf = (end['uf'] ?? '').toString().trim().toUpperCase();
    final cep = (end['cep'] ?? '').toString().trim();
    if (rua.isEmpty && cep.isEmpty) return '';

    final partes = <String>[
      if (rua.isNotEmpty) (numero.isNotEmpty ? '$rua, $numero' : rua),
      if (bairro.isNotEmpty) bairro,
      if (cidade.isNotEmpty) (uf.isNotEmpty ? '$cidade - $uf' : cidade),
      if (cep.isNotEmpty) cep,
      'Brasil',
    ];
    return partes.join(', ');
  }

  static String _assinaturaEndereco(Map<String, dynamic> end) {
    final rua = (end['rua'] ?? end['logradouro'] ?? '').toString().trim().toLowerCase();
    final numero = (end['numero'] ?? '').toString().trim().toLowerCase();
    final bairro = (end['bairro'] ?? '').toString().trim().toLowerCase();
    final cidade = (end['cidade'] ?? '').toString().trim().toLowerCase();
    final cep = (end['cep'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
    return '$rua|$numero|$bairro|$cidade|$cep';
  }

  static double _haversineKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLng = (lng2 - lng1) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  /// Calcula distância, tempo com trânsito real e taxa para o endereço ativo em [FFAppState].
  static Future<void> calcularParaEnderecoAtivo({bool forcar = false}) async {
    final estado = FFAppState();
    final end = _enderecoAtivo(estado);
    if (end == null) return;

    final assinatura = _assinaturaEndereco(end);
    if (assinatura.replaceAll('|', '').isEmpty) return;

    if (!forcar &&
        estado.entregaEnderecoCalculado == assinatura &&
        estado.entregaDistanciaKm > 0) {
      return;
    }

    if (_calculoEmAndamento != null &&
        _assinaturaEmAndamento == assinatura &&
        !forcar) {
      return _calculoEmAndamento!;
    }

    final future = _executarCalculo(estado, end, assinatura);
    _calculoEmAndamento = future;
    _assinaturaEmAndamento = assinatura;
    try {
      await future;
    } finally {
      if (identical(_calculoEmAndamento, future)) {
        _calculoEmAndamento = null;
        _assinaturaEmAndamento = '';
      }
    }
  }

  static Future<void> _executarCalculo(
    FFAppState estado,
    Map<String, dynamic> end,
    String assinatura,
  ) async {
    final queryCompleta = montarQueryEndereco(end);
    if (queryCompleta.isEmpty) return;

    estado.definirCalculandoEntrega(true);

    try {
      _ResultadoCalculoEntrega? resultado;

      // 1. Tenta Google Directions API com trânsito real (departure_time=now & traffic_model=best_guess)
      if (_temChaveGoogleValida) {
        resultado = await _consultarGoogleDirections(queryCompleta);
        if (resultado == null) {
          final coord = await _geocodificarGoogle(queryCompleta);
          if (coord != null) {
            resultado = await _consultarGoogleDirections(
              '${coord.$1},${coord.$2}',
              destinoLat: coord.$1,
              destinoLng: coord.$2,
            );
          }
        }
      }

      // 2. Fallback real via Nominatim + OSRM (caso chave placeholder ou indisponibilidade)
      resultado ??= await _consultarFallbackReal(end, queryCompleta);

      if (resultado != null) {
        final distKm = double.parse(resultado.distanciaKm.toStringAsFixed(1));
        final fora = distKm > raioMaximoKm;
        final taxaBase = calcularTaxaBasePorDistancia(distKm);
        final durBaseSeg = math.max(180, resultado.duracaoBaseSegundos);
        final durTransSeg = math.max(durBaseSeg, resultado.duracaoTransitoSegundos);
        final intenso = durTransSeg > (durBaseSeg * 1.15);

        // Estimativa base para Home/Checkout (preparo 1-2 itens ~8 min + trajeto com trânsito)
        final minTrajeto = math.max(3, (durTransSeg / 60.0).ceil());
        final tempoTotal = 8 + minTrajeto;
        final faixa = formatarFaixaTempo(tempoTotal);
        final distTxt = (resultado.distanciaTexto ?? '').trim().isNotEmpty
            ? resultado.distanciaTexto!.trim()
            : formatarDistanciaKm(distKm);

        estado.atualizarCalculoEntrega(
          distanciaKm: distKm,
          distanciaTexto: distTxt,
          tempoMinutos: tempoTotal,
          faixaTempo: faixa,
          taxaBase: taxaBase,
          foraDeArea: fora,
          enderecoCalculado: assinatura,
          destinoLat: resultado.destinoLat,
          destinoLng: resultado.destinoLng,
          duracaoTrajetoBaseSegundos: durBaseSeg,
          duracaoTrajetoTransitoSegundos: durTransSeg,
          transitoIntenso: intenso,
        );
        return;
      }
    } catch (_) {}

    // Fallback seguro sem travar UI se a rede falhar momentaneamente
    final fallbackKm =
        estado.entregaDistanciaKm > 0 ? estado.entregaDistanciaKm : 2.5;
    final fora = fallbackKm > raioMaximoKm;
    final taxa = calcularTaxaBasePorDistancia(fallbackKm);
    final baseSeg = math.max(300, ((fallbackKm / 22.0) * 3600).round());
    final transSeg = (baseSeg * _fatorTransitoUrbanoSpAgora()).round();
    final tempo = 8 + (transSeg / 60.0).ceil();
    estado.atualizarCalculoEntrega(
      distanciaKm: fallbackKm,
      distanciaTexto: formatarDistanciaKm(fallbackKm),
      tempoMinutos: tempo,
      faixaTempo: formatarFaixaTempo(tempo),
      taxaBase: taxa,
      foraDeArea: fora,
      enderecoCalculado: assinatura,
      duracaoTrajetoBaseSegundos: baseSeg,
      duracaoTrajetoTransitoSegundos: transSeg,
      transitoIntenso: transSeg > (baseSeg * 1.15),
    );
  }

  static Future<_ResultadoCalculoEntrega?> _consultarGoogleDirections(
    String destinoQuery, {
    double? destinoLat,
    double? destinoLng,
  }) async {
    try {
      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/directions/json',
        {
          'origin': origemEnderecoApi,
          'destination': destinoQuery,
          'mode': 'driving',
          'departure_time': 'now',
          'traffic_model': 'best_guess',
          'language': 'pt-BR',
          'region': 'br',
          'key': kGoogleMapsApiKey,
        },
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 9));
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body);
      if (data is Map &&
          data['status'] == 'OK' &&
          data['routes'] is List &&
          (data['routes'] as List).isNotEmpty) {
        final route = (data['routes'] as List).first;
        if (route is! Map ||
            route['legs'] is! List ||
            (route['legs'] as List).isEmpty) {
          return null;
        }
        final leg = (route['legs'] as List).first;
        if (leg is! Map) return null;

        final distMap = leg['distance'];
        final durMap = leg['duration'];
        final durTrafficMap = leg['duration_in_traffic'];
        final distM = distMap is Map && distMap['value'] is num
            ? (distMap['value'] as num).toDouble()
            : 0.0;
        final durBaseS = durMap is Map && durMap['value'] is num
            ? (durMap['value'] as num).round()
            : 0;
        final durTrafficS =
            durTrafficMap is Map && durTrafficMap['value'] is num
                ? (durTrafficMap['value'] as num).round()
                : durBaseS;
        if (distM <= 0) return null;

        double? endLat = destinoLat;
        double? endLng = destinoLng;
        final endLoc = leg['end_location'];
        if (endLoc is Map && endLoc['lat'] is num && endLoc['lng'] is num) {
          endLat = (endLoc['lat'] as num).toDouble();
          endLng = (endLoc['lng'] as num).toDouble();
        }

        final km = distM / 1000.0;
        final segBase = durBaseS > 0
            ? durBaseS
            : math.max(240, ((km / 22.0) * 3600).round());
        final segTrans = durTrafficS > 0 ? durTrafficS : segBase;
        final distTextoApi = distMap is Map
            ? (distMap['text']?.toString().trim() ?? '')
            : '';

        return _ResultadoCalculoEntrega(
          distanciaKm: km,
          duracaoBaseSegundos: segBase,
          duracaoTransitoSegundos: segTrans,
          distanciaTexto:
              distTextoApi.isNotEmpty ? distTextoApi : formatarDistanciaKm(km),
          destinoLat: endLat,
          destinoLng: endLng,
        );
      }
    } catch (_) {}
    return null;
  }

  static Future<(double, double)?> _geocodificarGoogle(String endereco) async {
    try {
      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/geocode/json',
        {
          'address': endereco,
          'region': 'br',
          'language': 'pt-BR',
          'key': kGoogleMapsApiKey,
        },
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body);
      if (data is Map &&
          data['status'] == 'OK' &&
          data['results'] is List &&
          (data['results'] as List).isNotEmpty) {
        final first = (data['results'] as List).first;
        final loc = first is Map && first['geometry'] is Map
            ? (first['geometry'] as Map)['location']
            : null;
        if (loc is Map && loc['lat'] is num && loc['lng'] is num) {
          return (
            (loc['lat'] as num).toDouble(),
            (loc['lng'] as num).toDouble(),
          );
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<(double, double)?> _geocodificarNominatim(String q) async {
    try {
      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/search',
        {
          'q': q,
          'format': 'json',
          'limit': '1',
          'countrycodes': 'br',
        },
      );
      final resp = await http
          .get(
            uri,
            headers: const {
              'User-Agent': 'SaborLocalApp/1.0 (contato@saborlocal.app)',
              'Accept-Language': 'pt-BR',
            },
          )
          .timeout(const Duration(seconds: 7));
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body);
      if (data is List && data.isNotEmpty && data.first is Map) {
        final first = data.first as Map;
        final lat = double.tryParse(first['lat']?.toString() ?? '');
        final lon = double.tryParse(first['lon']?.toString() ?? '');
        if (lat != null && lon != null) return (lat, lon);
      }
    } catch (_) {}
    return null;
  }

  static Future<_ResultadoCalculoEntrega?> _consultarFallbackReal(
    Map<String, dynamic> end,
    String queryCompleta,
  ) async {
    (double, double)? coord = await _geocodificarNominatim(queryCompleta);

    if (coord == null) {
      final rua = (end['rua'] ?? end['logradouro'] ?? '').toString().trim();
      final cidade = (end['cidade'] ?? '').toString().trim();
      final uf = (end['uf'] ?? '').toString().trim();
      final cep = (end['cep'] ?? '').toString().trim();
      if (rua.isNotEmpty && cidade.isNotEmpty) {
        coord = await _geocodificarNominatim(
          '$rua, $cidade${uf.isNotEmpty ? ' - $uf' : ''}, Brasil',
        );
      }
      if (coord == null && cep.isNotEmpty) {
        coord = await _geocodificarNominatim('$cep, Brasil');
      }
    }

    if (coord == null) return null;

    final fatorSp = _fatorTransitoUrbanoSpAgora();

    // Tenta OSRM para distância e tempo reais pelas ruas
    try {
      final path =
          '/route/v1/driving/$origemLng,$origemLat;${coord.$2},${coord.$1}';
      final uri = Uri.https(
        'router.project-osrm.org',
        path,
        {'overview': 'false'},
      );
      final resp = await http
          .get(uri, headers: const {'User-Agent': 'SaborLocalApp/1.0'})
          .timeout(const Duration(seconds: 7));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if (data is Map &&
            data['code'] == 'Ok' &&
            data['routes'] is List &&
            (data['routes'] as List).isNotEmpty) {
          final route = (data['routes'] as List).first;
          if (route is Map) {
            final distM = route['distance'] is num
                ? (route['distance'] as num).toDouble()
                : 0.0;
            final durS = route['duration'] is num
                ? (route['duration'] as num).round()
                : 0;
            if (distM > 0) {
              final km = distM / 1000.0;
              final segBase = durS > 0
                  ? durS
                  : math.max(240, ((km / 22.0) * 3600).round());
              final segTrans = (segBase * fatorSp).round();
              return _ResultadoCalculoEntrega(
                distanciaKm: km,
                duracaoBaseSegundos: segBase,
                duracaoTransitoSegundos: segTrans,
                distanciaTexto: formatarDistanciaKm(km),
                destinoLat: coord.$1,
                destinoLng: coord.$2,
              );
            }
          }
        }
      }
    } catch (_) {}

    // Fallback matemático (Haversine * fator viário urbano 1.28)
    final retaKm = _haversineKm(origemLat, origemLng, coord.$1, coord.$2);
    final viarioKm = math.max(0.4, retaKm * 1.28);
    final segBase = math.max(240, ((viarioKm / 22.0) * 3600).round());
    final segTrans = (segBase * fatorSp).round();
    return _ResultadoCalculoEntrega(
      distanciaKm: viarioKm,
      duracaoBaseSegundos: segBase,
      duracaoTransitoSegundos: segTrans,
      distanciaTexto: formatarDistanciaKm(viarioKm),
      destinoLat: coord.$1,
      destinoLng: coord.$2,
    );
  }
}

class _ResultadoCalculoEntrega {
  const _ResultadoCalculoEntrega({
    required this.distanciaKm,
    required this.duracaoBaseSegundos,
    required this.duracaoTransitoSegundos,
    this.distanciaTexto,
    this.destinoLat,
    this.destinoLng,
  });

  final double distanciaKm;
  final int duracaoBaseSegundos;
  final int duracaoTransitoSegundos;
  final String? distanciaTexto;
  final double? destinoLat;
  final double? destinoLng;
}
