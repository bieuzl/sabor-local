// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' as ll;
import 'package:url_launcher/url_launcher.dart';
import '/custom_code/order_tracking_timeline.dart';
import '/services/order_notification_service.dart';

/// Chave da Google Maps Platform (ative Map Tiles API, Directions API e Geocoding API).
const String kGoogleMapsApiKey = 'COLE_SUA_GOOGLE_MAPS_API_KEY_AQUI';

class MapaRastreioPedido extends StatefulWidget {
  const MapaRastreioPedido({
    super.key,
    this.width,
    this.height,
    this.restauranteLatLng,
    this.clienteLatLng,
    this.pedidoCriadoEm,
    this.tempoEstimadoMinutos,
    this.pedidoId,
    this.status,
    this.dataHora,
    this.valorTotal,
    this.resumoItens,
    this.isEntregue,
    this.isPedidoAtivo,
  });

  final double? width;
  final double? height;
  final LatLng? restauranteLatLng;
  final LatLng? clienteLatLng;
  final DateTime? pedidoCriadoEm;
  final int? tempoEstimadoMinutos;
  final String? pedidoId;
  final String? status;
  final String? dataHora;
  final double? valorTotal;
  final String? resumoItens;
  final bool? isEntregue;
  final bool? isPedidoAtivo;

  @override
  State<MapaRastreioPedido> createState() => _MapaRastreioPedidoState();
}

class _MapaRastreioPedidoState extends State<MapaRastreioPedido>
    with TickerProviderStateMixin {
  // Paleta moderna Sabor Local
  static const Color _creme = Color(0xFFF6F7F9);
  static const Color _cartaoCreme = Color(0xFFFFFFFF);
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  // Origem fixa da loja Sabor Local: Rua Cubatão, 726 — Paraíso, São Paulo - SP
  static const ll.LatLng _origemLojaSaborMineiro =
      ll.LatLng(-23.5756, -46.6423);
  static const String _enderecoLoja =
      'Rua Cubatão, 726 — Paraíso, São Paulo - SP';

  // Destino padrão em São Paulo caso o usuário ainda não tenha endereço em SP
  static const ll.LatLng _destinoPadraoSp = ll.LatLng(-23.5614, -46.6559);
  static const String _enderecoDestinoPadrao =
      'Av. Paulista, 1578 • Bela Vista, São Paulo - SP';

  // Cache em memória da sessão Google Map Tiles API
  static String? _sessaoCacheToken;
  static String? _sessaoCacheChave;
  static DateTime? _sessaoCacheExpiraEm;

  // Traçado offline seguindo as ruas reais de São Paulo:
  // Rua Cubatão, 726 -> Rua Tomás Carvalhal -> Praça Oswaldo Cruz -> Av. Paulista, 1578
  static const List<ll.LatLng> _waypointsRuasSp = [
    ll.LatLng(-23.5756, -46.6423), // Rua Cubatão, 726 (Sabor Local)
    ll.LatLng(-23.5746, -46.6426), // Rua Cubatão
    ll.LatLng(-23.5734, -46.6429), // Rua Cubatão x R. Abílio Soares
    ll.LatLng(-23.5721, -46.6433), // Rua Cubatão x R. Tomás Carvalhal
    ll.LatLng(-23.5712, -46.6436), // Rua Cubatão x R. Dr. Rafael de Barros
    ll.LatLng(-23.5711, -46.6445), // Acesso Praça Oswaldo Cruz
    ll.LatLng(-23.5707, -46.6458), // Praça Oswaldo Cruz / Início Av. Paulista
    ll.LatLng(-23.5698, -46.6468), // Av. Paulista (alt. Brigadeiro)
    ll.LatLng(-23.5687, -46.6480), // Av. Paulista (alt. Carlos Comenale)
    ll.LatLng(-23.5675, -46.6493), // Av. Paulista (alt. Al. Campinas)
    ll.LatLng(-23.5663, -46.6506), // Av. Paulista (alt. R. Pamplona)
    ll.LatLng(-23.5651, -46.6519), // Av. Paulista (alt. Al. Casa Branca)
    ll.LatLng(-23.5638, -46.6533), // Av. Paulista (alt. R. Peixoto Gomide)
    ll.LatLng(-23.5626, -46.6546), // Av. Paulista (alt. R. Plínio Figueiredo)
    ll.LatLng(-23.5614, -46.6559), // Av. Paulista, 1578 (MASP)
  ];

  final MapController _mapController = MapController();
  final MapController _fullMapController = MapController();
  AnimationController? _cameraAnimController;
  Timer? _relogioTimer;

  bool _mapaPronto = false;
  bool _fullMapaPronto = false;
  bool _carregandoRota = true;
  bool _mostrarBannerAviso = true;
  bool _mapaTelaCheia = false;
  bool _lembreteEnviado = false;
  int _ultimaEtapaNotificacaoLimpa = -1;
  int _requisicaoSeq = 0;
  String? _googleSessionToken;

  late ll.LatLng _restaurante;
  late ll.LatLng _cliente;
  late String _enderecoDestinoExibicao;
  late List<ll.LatLng> _pontosRota;
  late List<double> _distanciasAcumuladas;
  late double _distanciaTotalRota;
  List<double> _temposAcumuladosRota = const [0.0];
  double _tempoPesoTotalRota = 1.0;

  late DateTime _inicioEntrega;
  late int _tempoTotalMinutos;
  int _minutosTrajeto = 12;
  int _duracaoBaseTrajetoSeg = 720;
  int _duracaoTransitoTrajetoSeg = 720;
  int _distanciaTotalMetros = 2200;
  String _distanciaTexto = '2,2 km';

  bool get _temChaveGoogleValida {
    final k = kGoogleMapsApiKey.trim();
    return k.isNotEmpty &&
        k != 'COLE_SUA_GOOGLE_MAPS_API_KEY_AQUI' &&
        !k.contains('COLE_SUA');
  }

  bool get _pedidoJaEntregue {
    final emAndamento = FFAppState().isPedidoEmAndamento(
      pedidoId: _numeroPedidoResolvido(),
      createdAtMs: widget.pedidoCriadoEm?.millisecondsSinceEpoch,
      dataHora: widget.dataHora,
      status: widget.status,
      isEntregueParam: widget.isEntregue,
      isPedidoAtivoParam: widget.isPedidoAtivo,
    );
    return !emAndamento;
  }

  String _numeroPedidoResolvido() {
    final p = (widget.pedidoId ?? '').trim();
    if (p.isNotEmpty) {
      return p.startsWith('#') ? p : '#$p';
    }
    final ativos = FFAppState().pedidosAtivos;
    if (ativos.isNotEmpty) {
      final idAtivo = (ativos.first['id'] ?? ativos.first['pedidoId'] ?? '')
          .toString()
          .trim();
      if (idAtivo.isNotEmpty) {
        return idAtivo.startsWith('#') ? idAtivo : '#$idAtivo';
      }
    }
    return '';
  }

  Map<String, dynamic>? _encontrarPedidoLocalCorrespondente() {
    final alvo = FFAppState.normalizarNumeroPedido(_numeroPedidoResolvido());
    if (alvo.isEmpty) return null;

    final ativo = FFAppState().buscarPedidoAtivoPorId(alvo);
    final pedidos = FFAppState().pedidosUsuario.whereType<Map>().toList();
    for (final p in pedidos) {
      final n = FFAppState.normalizarNumeroPedido((p['numero'] ?? '').toString());
      final id = FFAppState.normalizarNumeroPedido((p['id'] ?? '').toString());
      if (n == alvo || id == alvo) {
        final mapa = Map<String, dynamic>.from(p);
        if (ativo != null) {
          mapa['codigo_entrega'] ??= ativo['codigoEntrega'];
          mapa['endereco'] ??= ativo['enderecoEntrega'];
          mapa['resumo_itens'] ??= ativo['itensResumo'];
          mapa['total'] ??= ativo['valorTotal'];
        }
        return mapa;
      }
    }
    return ativo;
  }

  String _horarioEntregaFormatado() {
    final raw = (widget.dataHora ?? '').trim();
    if (raw.isNotEmpty) {
      return 'Entregue em $raw';
    }
    final base = widget.pedidoCriadoEm ?? _inicioEntrega;
    final entregueEm = base.add(Duration(minutes: _tempoTotalMinutos));
    return 'Entregue em ${dateTimeFormat('dd/MM/yyyy', entregueEm)} às ${dateTimeFormat('HH:mm', entregueEm)}';
  }

  String _valorFormatado(double? v) {
    if (v == null || v <= 0) return '';
    return 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  void _pedirNovamente(BuildContext context) {
    HapticFeedback.lightImpact();
    final estado = FFAppState();
    final pedidoRef = _encontrarPedidoLocalCorrespondente();
    final rawItens = pedidoRef?['itens'];
    final atuais = estado.carrinhoItens
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    if (rawItens is List && rawItens.isNotEmpty) {
      for (final raw in rawItens.whereType<Map>()) {
        atuais.add(Map<String, dynamic>.from(raw));
      }
      estado.update(() => estado.carrinhoItens = atuais);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: _verde,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: const Text(
              'Itens adicionados à sacola!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      context.pushNamed('carrinho');
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: _verde,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: const Text(
            'Escolha seus pratos no cardápio para um novo pedido.',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    context.goNamed('cardapio');
  }

  @override
  void initState() {
    super.initState();
    _inicializarDadosBase();
    _iniciarRelogioReal();
    _carregarMapaERotaReais();
  }

  void _iniciarRelogioReal() {
    _relogioTimer?.cancel();
    _relogioTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      if (!_pedidoJaEntregue) {
        setState(() {});
      }
    });
  }

  void _sincronizarMetricasNoPedidoAtivo() {
    if (_pedidoJaEntregue) return;
    final estado = FFAppState();
    final numAtual = _numeroPedidoResolvido();
    if (numAtual.isEmpty) return;
    if (estado.buscarPedidoAtivoPorId(numAtual) != null) {
      estado.atualizarMetricasTransitoPedidoAtivo(
        distanciaKm: _distanciaTotalMetros / 1000.0,
        duracaoBaseSegundos: _duracaoBaseTrajetoSeg,
        duracaoTransitoSegundos: _duracaoTransitoTrajetoSeg,
        pedidoIdAlvo: numAtual,
      );
    }
  }

  @override
  void didUpdateWidget(covariant MapaRastreioPedido oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clienteLatLng != widget.clienteLatLng ||
        oldWidget.tempoEstimadoMinutos != widget.tempoEstimadoMinutos ||
        oldWidget.status != widget.status ||
        oldWidget.pedidoId != widget.pedidoId) {
      _inicializarDadosBase();
      _iniciarRelogioReal();
      _carregarMapaERotaReais();
    }
  }

  @override
  void dispose() {
    _relogioTimer?.cancel();
    _cameraAnimController?.dispose();
    _mapController.dispose();
    _fullMapController.dispose();
    super.dispose();
  }

  bool _estaEmSaoPaulo(ll.LatLng ponto) {
    final dentroBbox = ponto.latitude >= -24.05 &&
        ponto.latitude <= -23.18 &&
        ponto.longitude >= -47.15 &&
        ponto.longitude <= -46.15;
    if (!dentroBbox) return false;
    final dist = ll.Distance().as(
      ll.LengthUnit.Meter,
      _origemLojaSaborMineiro,
      ponto,
    );
    return dist >= 80 && dist <= 80000;
  }

  String _formatarDistanciaMetros(double metros) {
    if (metros <= 0) return '0,1 km';
    if (metros < 1000) {
      return '${metros.round()} m';
    }
    final km = metros / 1000.0;
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  void _atualizarMetricasEstimativa({
    int? duracaoTrajetoSegundos,
    int? duracaoTransitoSegundos,
    int? distanciaMetros,
    String? distanciaTextoApi,
  }) {
    final metros = (distanciaMetros != null && distanciaMetros > 0)
        ? distanciaMetros
        : _distanciaTotalRota.round().clamp(250, 80000);
    _distanciaTotalMetros = metros;

    final textoApiLimpo = (distanciaTextoApi ?? '').trim();
    _distanciaTexto = textoApiLimpo.isNotEmpty
        ? textoApiLimpo
        : _formatarDistanciaMetros(metros.toDouble());

    final int baseSeg = (duracaoTrajetoSegundos != null && duracaoTrajetoSegundos > 0)
        ? duracaoTrajetoSegundos
        : math.max(300, ((metros / 1000.0) / 20.0 * 3600.0).round());
    final int transSeg =
        (duracaoTransitoSegundos != null && duracaoTransitoSegundos > 0)
            ? duracaoTransitoSegundos
            : baseSeg;

    _duracaoBaseTrajetoSeg = baseSeg;
    _duracaoTransitoTrajetoSeg = transSeg;
    _minutosTrajeto = math.max(3, (transSeg / 60.0).ceil());
    final ativoAlvo = FFAppState().buscarPedidoAtivoPorId(_numeroPedidoResolvido());
    final prepSegAlvo = (ativoAlvo?['preparoSegundos'] is num &&
            (ativoAlvo?['preparoSegundos'] as num) > 0)
        ? (ativoAlvo!['preparoSegundos'] as num).toInt()
        : FFAppState().pedidoAtivoPreparoSegundos;
    final prepMin = (prepSegAlvo / 60.0).ceil();
    _tempoTotalMinutos = prepMin + _minutosTrajeto;
  }

  Map<String, dynamic>? _enderecoAtivoAppState() {
    try {
      final lista = FFAppState()
          .enderecosSalvos
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      if (lista.isEmpty) return null;
      final padrao = lista.where((e) => e['padrao'] == true).toList();
      return padrao.isNotEmpty ? padrao.first : lista.first;
    } catch (_) {
      return null;
    }
  }

  String _montarQueryEndereco(Map<String, dynamic>? end) {
    if (end == null) return '';
    final rua = (end['rua'] ?? end['logradouro'] ?? '').toString().trim();
    final numero = (end['numero'] ?? '').toString().trim();
    final bairro = (end['bairro'] ?? '').toString().trim();
    final cidade = (end['cidade'] ?? '').toString().trim();
    final uf = (end['uf'] ?? '').toString().trim();
    final cep = (end['cep'] ?? '').toString().trim();
    if (rua.isEmpty) return '';

    final partes = <String>[
      numero.isNotEmpty ? '$rua, $numero' : rua,
      if (bairro.isNotEmpty) bairro,
      if (cidade.isNotEmpty) (uf.isNotEmpty ? '$cidade - $uf' : cidade),
      if (cep.isNotEmpty) cep,
      'Brasil',
    ];
    return partes.join(', ');
  }

  String _montarResumoEndereco(Map<String, dynamic>? end) {
    if (end == null) return '';
    final rua = (end['rua'] ?? end['logradouro'] ?? '').toString().trim();
    final numero = (end['numero'] ?? '').toString().trim();
    final bairro = (end['bairro'] ?? '').toString().trim();
    final cidade = (end['cidade'] ?? '').toString().trim();
    final uf = (end['uf'] ?? '').toString().trim();
    if (rua.isEmpty) return '';
    final parteNum = numero.isNotEmpty ? ', $numero' : '';
    final local = bairro.isNotEmpty
        ? ' • $bairro'
        : (cidade.isNotEmpty
            ? ' • $cidade${uf.isNotEmpty ? '/$uf' : ''}'
            : '');
    return '$rua$parteNum$local';
  }

  void _inicializarDadosBase() {
    _restaurante = _origemLojaSaborMineiro;
    _cliente = _origemLojaSaborMineiro;
    _carregandoRota = true;

    final endAtivo = _enderecoAtivoAppState();
    final resumoUsuario = _montarResumoEndereco(endAtivo);
    final pedidoMatch = _encontrarPedidoLocalCorrespondente();
    final pedidoEnd = (pedidoMatch?['enderecoEntrega'] ??
            pedidoMatch?['endereco'] ??
            '')
        .toString()
        .trim();
    _enderecoDestinoExibicao = pedidoEnd.isNotEmpty
        ? pedidoEnd
        : (resumoUsuario.isNotEmpty ? resumoUsuario : 'Carregando endereço...');

    // Nunca desenha rota provisória para a Av. Paulista antes da busca real terminar
    _pontosRota = const [];
    _distanciasAcumuladas = const [0.0];
    _distanciaTotalRota = 1.0;
    _tempoTotalMinutos =
        (OrderTrackingTimeline.arrivalCompleteSeconds / 60.0).ceil();
    _inicioEntrega = DateTime.now();
  }

  Future<void> _carregarMapaERotaReais() async {
    if (!mounted) return;
    final seq = ++_requisicaoSeq;

    if (FFAppState().enderecosSalvos.isEmpty) {
      try {
        await sincronizarEnderecoUsuario();
      } catch (_) {}
    }
    if (!mounted || seq != _requisicaoSeq) return;

    String? sessaoGoogle;
    ll.LatLng? destinoResolvido;
    String labelDestino = '';

    final endAtivo = _enderecoAtivoAppState();
    final queryEnd = _montarQueryEndereco(endAtivo);
    final pedidoMatch = _encontrarPedidoLocalCorrespondente();
    final pedidoEnd = (pedidoMatch?['enderecoEntrega'] ??
            pedidoMatch?['endereco'] ??
            '')
        .toString()
        .trim();
    final enderecoParaBuscar = pedidoEnd.isNotEmpty ? pedidoEnd : queryEnd;

    if (_temChaveGoogleValida) {
      final results = await Future.wait<dynamic>([
        _obterSessaoGoogleTiles(),
        if (enderecoParaBuscar.isNotEmpty)
          _geocodificarEnderecoGoogle(enderecoParaBuscar)
        else
          Future<ll.LatLng?>.value(null),
      ]);
      sessaoGoogle = results[0] as String?;
      final geo = results[1] as ll.LatLng?;
      if (geo != null && _estaEmSaoPaulo(geo)) {
        destinoResolvido = geo;
        labelDestino = _montarResumoEndereco(endAtivo).isNotEmpty
            ? _montarResumoEndereco(endAtivo)
            : enderecoParaBuscar;
      }
    } else if (enderecoParaBuscar.isNotEmpty) {
      // Fallback de geocodificação via Nominatim quando a chave Google ainda é placeholder
      final geoOsm = await _geocodificarEnderecoNominatim(enderecoParaBuscar);
      if (geoOsm != null && _estaEmSaoPaulo(geoOsm)) {
        destinoResolvido = geoOsm;
        labelDestino = _montarResumoEndereco(endAtivo).isNotEmpty
            ? _montarResumoEndereco(endAtivo)
            : enderecoParaBuscar;
      }
    }

    if (destinoResolvido == null) {
      final paramCliente = widget.clienteLatLng;
      if (paramCliente != null &&
          !(paramCliente.latitude == 0.0 && paramCliente.longitude == 0.0)) {
        final candidato =
            ll.LatLng(paramCliente.latitude, paramCliente.longitude);
        if (_estaEmSaoPaulo(candidato)) {
          destinoResolvido = candidato;
          labelDestino = _montarResumoEndereco(endAtivo).isNotEmpty
              ? _montarResumoEndereco(endAtivo)
              : (pedidoEnd.isNotEmpty ? pedidoEnd : _enderecoDestinoPadrao);
        }
      }
    }

    destinoResolvido ??= _destinoPadraoSp;
    if (labelDestino.isEmpty) {
      labelDestino = _montarResumoEndereco(endAtivo).isNotEmpty
          ? _montarResumoEndereco(endAtivo)
          : (pedidoEnd.isNotEmpty ? pedidoEnd : _enderecoDestinoPadrao);
    }

    // Busca rota real pelas ruas: Google Directions API (com chave) ou OSRM (sem chave)
    _ResultadoRota? rotaReal;
    if (_temChaveGoogleValida) {
      rotaReal = await _buscarRotaGoogleDirections(
        _origemLojaSaborMineiro,
        destinoResolvido,
      );
    }
    rotaReal ??= await _buscarRotaOsrmRuas(
      _origemLojaSaborMineiro,
      destinoResolvido,
    );

    if (!mounted || seq != _requisicaoSeq) return;

    setState(() {
      _googleSessionToken = sessaoGoogle;
      _cliente = destinoResolvido!;
      _enderecoDestinoExibicao = labelDestino;

      if (rotaReal != null && rotaReal.pontos.length >= 2) {
        _pontosRota = _densificarRota(rotaReal.pontos);
        _calcularDistanciasRota();
        _atualizarMetricasEstimativa(
          duracaoTrajetoSegundos: rotaReal.duracaoSegundos,
          duracaoTransitoSegundos: rotaReal.duracaoTransitoSegundos,
          distanciaMetros: rotaReal.distanciaMetros,
          distanciaTextoApi: rotaReal.distanciaTexto,
        );
      } else {
        _pontosRota = _gerarRotaFallback(_restaurante, _cliente);
        _calcularDistanciasRota();
        _atualizarMetricasEstimativa();
      }
      _carregandoRota = false;
    });

    if (!_pedidoJaEntregue) {
      _sincronizarMetricasNoPedidoAtivo();
    }

    // Enquadra 100% da rota real com margem generosa após layout consolidado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _mapaPronto) _centralizarRota(animado: false);
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted && _mapaPronto && !_carregandoRota) {
        _centralizarRota(animado: false);
      }
    });
  }

  /// Cria (ou reutiliza em cache) sessão da Google Map Tiles API em pt-BR
  /// com estilo visual limpo minimalista inspirado no mapa da 99.
  Future<String?> _obterSessaoGoogleTiles() async {
    final agora = DateTime.now();
    final chaveEstilo = '$kGoogleMapsApiKey|style_sm_clean_v2';
    if (_sessaoCacheToken != null &&
        _sessaoCacheChave == chaveEstilo &&
        _sessaoCacheExpiraEm != null &&
        _sessaoCacheExpiraEm!.isAfter(agora.add(const Duration(minutes: 5)))) {
      return _sessaoCacheToken;
    }

    try {
      final uri = Uri.https(
        'tile.googleapis.com',
        '/v1/createSession',
        {'key': kGoogleMapsApiKey},
      );
      final resp = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'mapType': 'roadmap',
              'language': 'pt-BR',
              'region': 'BR',
              'scale': 'scaleFactor2x',
              'highDpi': true,
              'styles': [
                {
                  'featureType': 'poi.business',
                  'stylers': [
                    {'visibility': 'off'}
                  ],
                },
                {
                  'featureType': 'poi.medical',
                  'stylers': [
                    {'visibility': 'off'}
                  ],
                },
                {
                  'featureType': 'poi.attraction',
                  'stylers': [
                    {'visibility': 'off'}
                  ],
                },
                {
                  'featureType': 'poi.place_of_worship',
                  'stylers': [
                    {'visibility': 'off'}
                  ],
                },
                {
                  'featureType': 'poi.government',
                  'stylers': [
                    {'visibility': 'off'}
                  ],
                },
                {
                  'featureType': 'poi.school',
                  'stylers': [
                    {'visibility': 'off'}
                  ],
                },
                {
                  'featureType': 'transit',
                  'elementType': 'labels.icon',
                  'stylers': [
                    {'visibility': 'off'}
                  ],
                },
                {
                  'featureType': 'landscape',
                  'elementType': 'geometry',
                  'stylers': [
                    {'color': '#f6f7f9'}
                  ],
                },
                {
                  'featureType': 'landscape.man_made',
                  'elementType': 'geometry.fill',
                  'stylers': [
                    {'color': '#eceef2'}
                  ],
                },
                {
                  'featureType': 'poi.park',
                  'elementType': 'geometry.fill',
                  'stylers': [
                    {'color': '#e5efe4'}
                  ],
                },
                {
                  'featureType': 'road',
                  'elementType': 'geometry',
                  'stylers': [
                    {'color': '#ffffff'}
                  ],
                },
                {
                  'featureType': 'road.arterial',
                  'elementType': 'geometry',
                  'stylers': [
                    {'color': '#ffffff'}
                  ],
                },
                {
                  'featureType': 'road.highway',
                  'elementType': 'geometry.fill',
                  'stylers': [
                    {'color': '#f3f4f6'}
                  ],
                },
                {
                  'featureType': 'road.highway',
                  'elementType': 'geometry.stroke',
                  'stylers': [
                    {'color': '#e5e7eb'}
                  ],
                },
                {
                  'featureType': 'road',
                  'elementType': 'labels.text.fill',
                  'stylers': [
                    {'color': '#6b655d'}
                  ],
                },
                {
                  'featureType': 'water',
                  'elementType': 'geometry.fill',
                  'stylers': [
                    {'color': '#d7e6f2'}
                  ],
                },
              ],
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if (data is Map && data['session'] is String) {
          final token = (data['session'] as String).trim();
          if (token.isNotEmpty) {
            DateTime expira = agora.add(const Duration(hours: 12));
            final rawExpiry = data['expiry'];
            if (rawExpiry is String) {
              final unixSec = int.tryParse(rawExpiry);
              if (unixSec != null) {
                expira = DateTime.fromMillisecondsSinceEpoch(unixSec * 1000);
              } else {
                expira = DateTime.tryParse(rawExpiry) ?? expira;
              }
            }
            _sessaoCacheToken = token;
            _sessaoCacheChave = chaveEstilo;
            _sessaoCacheExpiraEm = expira;
            return token;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<ll.LatLng?> _geocodificarEnderecoGoogle(String endereco) async {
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
      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) return null;

      final data = jsonDecode(resp.body);
      if (data is Map &&
          data['status'] == 'OK' &&
          data['results'] is List &&
          (data['results'] as List).isNotEmpty) {
        final first = (data['results'] as List).first;
        final geom = first is Map ? first['geometry'] : null;
        final loc = geom is Map ? geom['location'] : null;
        if (loc is Map && loc['lat'] is num && loc['lng'] is num) {
          return ll.LatLng(
            (loc['lat'] as num).toDouble(),
            (loc['lng'] as num).toDouble(),
          );
        }
      }
    } catch (_) {}
    return null;
  }

  /// Fallback gratuito de geocodificação via Nominatim quando a chave Google ainda é placeholder.
  Future<ll.LatLng?> _geocodificarEnderecoNominatim(String endereco) async {
    try {
      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/search',
        {
          'q': endereco,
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
      if (data is List && data.isNotEmpty) {
        final first = data.first;
        if (first is Map) {
          final lat = double.tryParse(first['lat']?.toString() ?? '');
          final lon = double.tryParse(first['lon']?.toString() ?? '');
          if (lat != null && lon != null) {
            return ll.LatLng(lat, lon);
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<_ResultadoRota?> _buscarRotaGoogleDirections(
    ll.LatLng origem,
    ll.LatLng destino,
  ) async {
    try {
      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/directions/json',
        {
          'origin': '${origem.latitude},${origem.longitude}',
          'destination': '${destino.latitude},${destino.longitude}',
          'mode': 'driving',
          'departure_time': 'now',
          'traffic_model': 'best_guess',
          'language': 'pt-BR',
          'region': 'br',
          'key': kGoogleMapsApiKey,
        },
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) return null;

      final data = jsonDecode(resp.body);
      if (data is Map &&
          data['status'] == 'OK' &&
          data['routes'] is List &&
          (data['routes'] as List).isNotEmpty) {
        final route = (data['routes'] as List).first;
        if (route is! Map) return null;
        final poly = route['overview_polyline'];
        final encoded = poly is Map ? (poly['points']?.toString() ?? '') : '';
        if (encoded.isEmpty) return null;

        final pontos = _decodificarPolyline(encoded);
        if (pontos.length < 2) return null;

        int duracaoSeg = 0;
        int duracaoTransitoSeg = 0;
        int distanciaM = 0;
        String? distanciaTxt;
        if (route['legs'] is List && (route['legs'] as List).isNotEmpty) {
          final leg = (route['legs'] as List).first;
          if (leg is Map) {
            final durMap = leg['duration'];
            final dur = durMap is Map ? durMap['value'] : null;
            if (dur is num) duracaoSeg = dur.toInt();

            final durTransMap = leg['duration_in_traffic'];
            final durTrans = durTransMap is Map ? durTransMap['value'] : null;
            if (durTrans is num) {
              duracaoTransitoSeg = durTrans.toInt();
            } else {
              duracaoTransitoSeg = duracaoSeg;
            }

            final distMap = leg['distance'];
            if (distMap is Map) {
              final distVal = distMap['value'];
              if (distVal is num) distanciaM = distVal.toInt();
              final txt = distMap['text']?.toString().trim();
              if (txt != null && txt.isNotEmpty) distanciaTxt = txt;
            }
          }
        }
        return _ResultadoRota(
          pontos: pontos,
          duracaoSegundos: duracaoSeg,
          duracaoTransitoSegundos: duracaoTransitoSeg,
          distanciaMetros: distanciaM,
          distanciaTexto: distanciaTxt,
        );
      }
    } catch (_) {}
    return null;
  }

  /// Fallback gratuito pelas ruas reais via OSRM (sem exigir chave de API).
  Future<_ResultadoRota?> _buscarRotaOsrmRuas(
    ll.LatLng origem,
    ll.LatLng destino,
  ) async {
    try {
      final path =
          '/route/v1/driving/${origem.longitude},${origem.latitude};${destino.longitude},${destino.latitude}';
      final uri = Uri.https(
        'router.project-osrm.org',
        path,
        {
          'overview': 'full',
          'geometries': 'polyline',
        },
      );
      final resp = await http
          .get(uri, headers: const {'User-Agent': 'SaborLocalApp/1.0'})
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;

      final data = jsonDecode(resp.body);
      if (data is Map &&
          data['code'] == 'Ok' &&
          data['routes'] is List &&
          (data['routes'] as List).isNotEmpty) {
        final route = (data['routes'] as List).first;
        if (route is! Map) return null;
        final encoded = route['geometry']?.toString() ?? '';
        if (encoded.isEmpty) return null;
        final pontos = _decodificarPolyline(encoded);
        if (pontos.length < 2) return null;
        final dur = route['duration'];
        final durSeg = dur is num ? dur.round() : 0;
        final dist = route['distance'];
        final distM = dist is num ? dist.round() : 0;
        return _ResultadoRota(
          pontos: pontos,
          duracaoSegundos: durSeg,
          distanciaMetros: distM,
        );
      }
    } catch (_) {}
    return null;
  }

  /// Decodificador da Encoded Polyline Algorithm (compatível com Google Directions e OSRM).
  List<ll.LatLng> _decodificarPolyline(String encoded) {
    final pontos = <ll.LatLng>[];
    int index = 0;
    final len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20 && index < len);
      final dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      if (index >= len) break;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20 && index < len);
      final dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      pontos.add(ll.LatLng(lat / 1e5, lng / 1e5));
    }
    return pontos;
  }

  List<ll.LatLng> _densificarRota(List<ll.LatLng> base) {
    if (base.length < 2) return base;
    final calc = ll.Distance();
    final resultado = <ll.LatLng>[base.first];
    for (int i = 1; i < base.length; i++) {
      final a = base[i - 1];
      final b = base[i];
      final dist = calc.as(ll.LengthUnit.Meter, a, b);
      final subdivisoes = (dist / 40.0).ceil().clamp(1, 14);
      for (int s = 1; s <= subdivisoes; s++) {
        final t = s / subdivisoes;
        resultado.add(
          ll.LatLng(
            a.latitude + (b.latitude - a.latitude) * t,
            a.longitude + (b.longitude - a.longitude) * t,
          ),
        );
      }
    }
    return resultado;
  }

  List<ll.LatLng> _gerarRotaFallback(ll.LatLng origem, ll.LatLng destino) {
    final distParaPadrao = ll.Distance().as(
      ll.LengthUnit.Meter,
      destino,
      _destinoPadraoSp,
    );
    if (distParaPadrao < 180) {
      return _densificarRota(_waypointsRuasSp);
    }
    // Caso offline para outro ponto em SP, usa segmentos ortogonais urbanos em L suave
    final esquina = ll.LatLng(destino.latitude, origem.longitude);
    return _densificarRota([origem, esquina, destino]);
  }

  double _anguloCurvaGraus(ll.LatLng prev, ll.LatLng cur, ll.LatLng next) {
    final cosLat = math.cos(cur.latitude * math.pi / 180.0);
    final v1x = (cur.longitude - prev.longitude) * cosLat;
    final v1y = cur.latitude - prev.latitude;
    final v2x = (next.longitude - cur.longitude) * cosLat;
    final v2y = next.latitude - cur.latitude;
    final m1 = math.sqrt(v1x * v1x + v1y * v1y);
    final m2 = math.sqrt(v2x * v2x + v2y * v2y);
    if (m1 <= 1e-9 || m2 <= 1e-9) return 0.0;
    final dot = ((v1x * v2x + v1y * v2y) / (m1 * m2)).clamp(-1.0, 1.0);
    return math.acos(dot) * 180.0 / math.pi;
  }

  void _calcularDistanciasRota() {
    final calc = ll.Distance();
    _distanciasAcumuladas = [0.0];
    _temposAcumuladosRota = [0.0];
    double acumDist = 0.0;
    double acumTempo = 0.0;
    for (int i = 1; i < _pontosRota.length; i++) {
      final segDist =
          calc.as(ll.LengthUnit.Meter, _pontosRota[i - 1], _pontosRota[i]);
      acumDist += segDist;
      _distanciasAcumuladas.add(acumDist);

      // Velocidade variável realista conforme geometria da via:
      // reduz suavemente em curvas fechadas/esquinas e mantém ritmo constante em retas
      double angInicio = 0.0;
      if (i - 2 >= 0) {
        angInicio =
            _anguloCurvaGraus(_pontosRota[i - 2], _pontosRota[i - 1], _pontosRota[i]);
      }
      double angFim = 0.0;
      if (i + 1 < _pontosRota.length) {
        angFim =
            _anguloCurvaGraus(_pontosRota[i - 1], _pontosRota[i], _pontosRota[i + 1]);
      }
      final maxCurva = math.max(angInicio, angFim);
      final double fatorVelocidade;
      if (maxCurva >= 55.0) {
        fatorVelocidade = 0.42;
      } else if (maxCurva >= 25.0) {
        fatorVelocidade = 0.68;
      } else if (maxCurva >= 10.0) {
        fatorVelocidade = 0.86;
      } else {
        fatorVelocidade = 1.0;
      }
      acumTempo += segDist / fatorVelocidade;
      _temposAcumuladosRota.add(acumTempo);
    }
    _distanciaTotalRota = acumDist > 0 ? acumDist : 1.0;
    _tempoPesoTotalRota = acumTempo > 0 ? acumTempo : 1.0;
  }

  ll.LatLng _posicaoNaRota(double progressoTempo) {
    final p = progressoTempo.clamp(0.0, 1.0);
    if (p <= 0.0) return _pontosRota.first;
    if (p >= 1.0) return _pontosRota.last;

    final alvoTempo = _tempoPesoTotalRota * p;
    for (int i = 1; i < _temposAcumuladosRota.length; i++) {
      if (_temposAcumuladosRota[i] >= alvoTempo) {
        final t0 = _temposAcumuladosRota[i - 1];
        final t1 = _temposAcumuladosRota[i];
        final trecho = t1 - t0;
        final frac = trecho > 0 ? (alvoTempo - t0) / trecho : 0.0;
        final a = _pontosRota[i - 1];
        final b = _pontosRota[i];
        return ll.LatLng(
          a.latitude + (b.latitude - a.latitude) * frac,
          a.longitude + (b.longitude - a.longitude) * frac,
        );
      }
    }
    return _pontosRota.last;
  }

  ({List<ll.LatLng> percorrido, List<ll.LatLng> restante}) _dividirRota(
    double progressoTempo,
  ) {
    final p = progressoTempo.clamp(0.0, 1.0);
    if (p <= 0.0) {
      return (percorrido: const [], restante: _pontosRota);
    }
    if (p >= 1.0) {
      return (percorrido: _pontosRota, restante: const []);
    }

    final alvoTempo = _tempoPesoTotalRota * p;
    final percorrido = <ll.LatLng>[_pontosRota.first];
    final restante = <ll.LatLng>[];
    bool encontrou = false;

    for (int i = 1; i < _temposAcumuladosRota.length; i++) {
      if (!encontrou && _temposAcumuladosRota[i] >= alvoTempo) {
        final t0 = _temposAcumuladosRota[i - 1];
        final t1 = _temposAcumuladosRota[i];
        final trecho = t1 - t0;
        final frac = trecho > 0 ? (alvoTempo - t0) / trecho : 0.0;
        final a = _pontosRota[i - 1];
        final b = _pontosRota[i];
        final atual = ll.LatLng(
          a.latitude + (b.latitude - a.latitude) * frac,
          a.longitude + (b.longitude - a.longitude) * frac,
        );
        percorrido.add(atual);
        restante.add(atual);
        restante.add(b);
        encontrou = true;
      } else if (!encontrou) {
        percorrido.add(_pontosRota[i]);
      } else {
        restante.add(_pontosRota[i]);
      }
    }

    return (percorrido: percorrido, restante: restante);
  }

  double _bearingSuaveNaRota(double progressoTempo) {
    if (_pontosRota.length < 2) return 0.0;
    final pA = _posicaoNaRota((progressoTempo - 0.008).clamp(0.0, 1.0));
    final pB = _posicaoNaRota((progressoTempo + 0.008).clamp(0.0, 1.0));
    final cosLat = math.cos(pA.latitude * math.pi / 180.0);
    final dx = (pB.longitude - pA.longitude) * cosLat;
    final dy = pB.latitude - pA.latitude;
    if (dx.abs() < 1e-9 && dy.abs() < 1e-9) return 0.0;
    // Ângulo em radianos no plano da tela (0 = Norte/cima, pi/2 = Leste/direita)
    return math.atan2(dx, dy);
  }

  bool _indoParaEsquerda(double progresso) {
    final pA = _posicaoNaRota((progresso - 0.012).clamp(0.0, 1.0));
    final pB = _posicaoNaRota((progresso + 0.012).clamp(0.0, 1.0));
    return (pB.longitude - pA.longitude) < 0;
  }

  PedidoAtivoCronometro _cronometroEfetivo(FFAppState estado) {
    final numeroResolvido = _numeroPedidoResolvido();
    if (numeroResolvido.isNotEmpty) {
      final c = estado.calcularCronometroParaPedido(numeroResolvido);
      if (c != null) return c;
    }

    // Cálculo 100% unificado em OrderTrackingTimeline a partir do createdAt do pedido
    final entregue = _pedidoJaEntregue;
    final pedidoMatch = _encontrarPedidoLocalCorrespondente();
    final criadoMs = widget.pedidoCriadoEm?.millisecondsSinceEpoch ??
        FFAppState.parseDataHoraPedidoMs(
          pedidoMatch?['created_at'] ?? widget.dataHora,
        );
    final tsMs = criadoMs > 0 ? criadoMs : DateTime.now().millisecondsSinceEpoch;
    final createdAt = DateTime.fromMillisecondsSinceEpoch(tsMs);
    final codigoMatch = (pedidoMatch?['codigo_entrega'] ??
            pedidoMatch?['codigoEntrega'] ??
            '')
        .toString()
        .trim();

    final timeline = OrderTrackingTimeline.evaluate(
      createdAt: createdAt,
      isDelivered: entregue,
      codigoEntrega: codigoMatch,
    );

    return PedidoAtivoCronometro(
      etapa: timeline.stageIndex,
      entregue: timeline.isDelivered,
      aguardandoCodigo: timeline.isArriving,
      progressoRota: timeline.mapProgress,
      segundosDecorridos: timeline.elapsedSeconds.round(),
      segundosRestantes: timeline.secondsRemaining,
      minutosRestantes: timeline.minutesRemaining,
      duracaoTotalSegundos: OrderTrackingTimeline.arrivalCompleteSeconds,
      previsaoHoraTexto: timeline.estimatedTimeText,
      faixaPrevisaoTexto: timeline.estimatedRangeText,
      tituloStatus: timeline.title,
      descricaoStatus: timeline.subtitle,
      transitoIntenso: false,
      atrasado: false,
      avisoDemora: null,
      codigoEntrega: timeline.codigoEntrega,
      distanciaKm: _distanciaTotalMetros / 1000.0,
    );
  }

  String _distanciaRestanteFormatada(double progressoRota) {
    final pNorm = progressoRota.clamp(0.0, 1.0);
    if (pNorm <= 0.02) return _distanciaTexto;
    final metrosRestantes = (_distanciaTotalMetros * (1.0 - pNorm))
        .clamp(0.0, _distanciaTotalMetros.toDouble());
    if (metrosRestantes < 80) return '< 100 m';
    return _formatarDistanciaMetros(metrosRestantes);
  }

  String _resolverCodigoEntrega4Digitos(
    FFAppState estado,
    PedidoAtivoCronometro crono,
    Map<String, dynamic>? pedidoCorrespondente,
    String numeroPedido,
  ) {
    final telDigitos =
        estado.usuarioTelefone.replaceAll(RegExp(r'\D'), '').trim();
    if (telDigitos.length >= 4) {
      return telDigitos.substring(telDigitos.length - 4);
    }
    final codCrono = crono.codigoEntrega.replaceAll(RegExp(r'\D'), '').trim();
    if (codCrono.length == 4) return codCrono;
    final codPedido =
        (pedidoCorrespondente?['codigo_entrega']?.toString() ??
                pedidoCorrespondente?['codigoEntrega']?.toString() ??
                '')
            .replaceAll(RegExp(r'\D'), '')
            .trim();
    if (codPedido.length == 4) return codPedido;
    // Fallback determinístico de 4 dígitos baseado no número do pedido
    int hash = 5381;
    final seed = numeroPedido.trim().isNotEmpty ? numeroPedido : 'sabor';
    for (final c in seed.codeUnits) {
      hash = ((hash * 33) ^ c) & 0x0FFFFFFF;
    }
    return (1000 + (hash % 9000)).toString();
  }

  void _marcarPedidoComoEntregue(
    BuildContext context,
    FFAppState estado,
    String numeroPedido,
  ) {
    final idAlvo =
        numeroPedido.trim().isNotEmpty ? numeroPedido.trim() : _numeroPedidoResolvido();
    estado.marcarPedidoComoEntregue(pedidoId: idAlvo);
    if (idAlvo.isNotEmpty) {
      unawaited(
        OrderNotificationService.instance.cancelarNotificacoesPedido(idAlvo),
      );
    }
    HapticFeedback.mediumImpact();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: _verdeSucesso,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 19),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pedido marcado como entregue!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }

  void _centralizarRota({bool animado = true, bool telaCheia = false}) {
    final pronto = telaCheia ? _fullMapaPronto : _mapaPronto;
    final ctrlMapa = telaCheia ? _fullMapController : _mapController;
    if (!pronto || _carregandoRota || _pontosRota.length < 2) return;
    try {
      final todosPontos = <ll.LatLng>[
        _restaurante,
        ..._pontosRota,
        _cliente,
      ];
      final bounds = LatLngBounds.fromPoints(todosPontos);
      final media = MediaQuery.of(context);
      final safeBottom = media.padding.bottom;
      final padding = telaCheia
          ? EdgeInsets.fromLTRB(48, 108, 64, 150 + safeBottom)
          : const EdgeInsets.fromLTRB(34, 52, 56, 26);
      final fit = CameraFit.bounds(
        bounds: bounds,
        padding: padding,
        maxZoom: telaCheia ? 15.8 : 15.0,
      );

      if (!animado) {
        ctrlMapa.fitCamera(fit);
        return;
      }

      final atual = ctrlMapa.camera;
      final alvo = fit.fit(atual);
      final latTween =
          Tween<double>(begin: atual.center.latitude, end: alvo.center.latitude);
      final lngTween = Tween<double>(
        begin: atual.center.longitude,
        end: alvo.center.longitude,
      );
      final zoomTween = Tween<double>(begin: atual.zoom, end: alvo.zoom);

      _cameraAnimController?.dispose();
      final ctrl = AnimationController(
        duration: const Duration(milliseconds: 380),
        vsync: this,
      );
      _cameraAnimController = ctrl;
      final curve = CurvedAnimation(parent: ctrl, curve: Curves.easeOutCubic);

      ctrl.addListener(() {
        if (!mounted) return;
        ctrlMapa.move(
          ll.LatLng(
            latTween.evaluate(curve),
            lngTween.evaluate(curve),
          ),
          zoomTween.evaluate(curve),
        );
      });
      ctrl.forward();
    } catch (_) {}
  }

  void _recentralizarComToque({bool telaCheia = false}) {
    HapticFeedback.selectionClick();
    _centralizarRota(animado: true, telaCheia: telaCheia);
  }

  void _ajustarZoomMapa(double delta, {bool telaCheia = false}) {
    HapticFeedback.selectionClick();
    final pronto = telaCheia ? _fullMapaPronto : _mapaPronto;
    final ctrlMapa = telaCheia ? _fullMapController : _mapController;
    if (!pronto) return;
    try {
      final cam = ctrlMapa.camera;
      final novoZoom = (cam.zoom + delta).clamp(10.5, 19.0);
      ctrlMapa.move(cam.center, novoZoom);
    } catch (_) {}
  }

  void _abrirMapaTelaCheia() {
    HapticFeedback.lightImpact();
    setState(() {
      _mapaTelaCheia = true;
      _fullMapaPronto = false;
    });
  }

  void _fecharMapaTelaCheia() {
    HapticFeedback.selectionClick();
    setState(() {
      _mapaTelaCheia = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _mapaPronto) _centralizarRota(animado: false);
    });
  }

  // Matriz suave que dessatura ícones poluídos do OSM mantendo ruas claras e legíveis (estilo 99)
  static const ColorFilter _filtroMapaLimpo99 = ColorFilter.matrix(<double>[
    0.72, 0.24, 0.08, 0, 14,
    0.18, 0.76, 0.10, 0, 14,
    0.16, 0.22, 0.66, 0, 12,
    0, 0, 0, 1, 0,
  ]);

  TileLayer _construirTileLayer() {
    if (_googleSessionToken != null && _temChaveGoogleValida) {
      return TileLayer(
        key: ValueKey('google_tiles_$_googleSessionToken'),
        urlTemplate:
            'https://tile.googleapis.com/v1/2dtiles/{z}/{x}/{y}?session=$_googleSessionToken&key=$kGoogleMapsApiKey',
        userAgentPackageName: 'com.saborlocal.app',
        maxNativeZoom: 20,
      );
    }
    return TileLayer(
      key: const ValueKey('osm_clean_99_tiles'),
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.saborlocal.app',
      maxNativeZoom: 19,
      tileBuilder: (context, tileWidget, tile) => ColorFiltered(
        colorFilter: _filtroMapaLimpo99,
        child: tileWidget,
      ),
    );
  }

  Future<void> _chamarMotoboyWhatsApp(
    BuildContext context,
    String numeroPedido,
  ) async {
    if (FFAppState().vibracaoESons) {
      HapticFeedback.lightImpact();
    }
    final pedidoTxt =
        numeroPedido.trim().isNotEmpty ? numeroPedido.trim() : 'Sabor Local';
    final endTxt = _enderecoDestinoExibicao.trim();
    final mensagem = endTxt.isNotEmpty
        ? 'Olá João Pedro! Sou cliente do Sabor Local. Gostaria de falar sobre a entrega do pedido $pedidoTxt no endereço: $endTxt.'
        : 'Olá João Pedro! Sou cliente do Sabor Local. Gostaria de falar sobre a entrega do pedido $pedidoTxt.';
    final encoded = Uri.encodeComponent(mensagem);
    final waMe = Uri.parse('https://wa.me/5511942505229?text=$encoded');
    final waScheme =
        Uri.parse('whatsapp://send?phone=5511942505229&text=$encoded');

    try {
      if (await launchUrl(waMe, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    try {
      if (await launchUrl(waScheme, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}
    _mostrarToast(
      'Não foi possível abrir o WhatsApp. Ligue para (11) 94250-5229.',
      cor: const Color(0xFFD9381E),
    );
  }

  void _mostrarToast(String texto, {Color cor = _verde}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: cor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(milliseconds: 2800),
          content: Text(
            texto,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
  }

  Future<void> _abrirSheetSuporte(BuildContext context, String numeroPedido) async {
    HapticFeedback.lightImpact();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(sheetCtx).padding.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _verde.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.headset_mic_rounded,
                    color: _verde,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Atendimento Sabor Local',
                        style: TextStyle(
                          color: _texto,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        numeroPedido.isNotEmpty
                            ? 'Suporte para o pedido $numeroPedido'
                            : 'Central de ajuda da cozinha',
                        style: const TextStyle(
                          color: _textoSuave,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                  icon: const Icon(Icons.close_rounded, color: _textoSuave),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              tileColor: _creme,
              leading: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _verde,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.chat_rounded,
                  color: _dourado,
                  size: 19,
                ),
              ),
              title: const Text(
                'Atendimento via WhatsApp',
                style: TextStyle(
                  color: _texto,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text(
                '(11) 96207-4458 • Resposta em minutos',
                style: TextStyle(color: _textoSuave, fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: _verde),
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                final msg = Uri.encodeComponent(
                  numeroPedido.isNotEmpty
                      ? 'Olá! Preciso de suporte para o pedido $numeroPedido no app Sabor Local.'
                      : 'Olá! Preciso de suporte no app Sabor Local.',
                );
                await Clipboard.setData(
                  const ClipboardData(text: '(11) 96207-4458'),
                );
                await launchURL('https://wa.me/5511962074458?text=$msg');
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              tileColor: _creme,
              leading: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _dourado.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.phone_in_talk_rounded,
                  color: _verde,
                  size: 19,
                ),
              ),
              title: const Text(
                'Falar com a cozinha (Paraíso)',
                style: TextStyle(
                  color: _texto,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text(
                '(11) 96207-4458 • Rua Cubatão, 726 • 11h às 23h',
                style: TextStyle(color: _textoSuave, fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: _verde),
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                await launchURL('tel:+5511962074458');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirSheetGorjeta(BuildContext context) async {
    HapticFeedback.lightImpact();
    int valorSelecionado = 5;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(sheetCtx).padding.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const Text(
                'Agradecer João Pedro',
                style: TextStyle(
                  color: _texto,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '100% do valor vai diretamente para o entregador.',
                style: TextStyle(color: _textoSuave, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [3, 5, 10].map((v) {
                  final ativo = valorSelecionado == v;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: v == 10 ? 0 : 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setSheetState(() => valorSelecionado = v);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: ativo ? _verde : _creme,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'R\$ $v,00',
                            style: TextStyle(
                              color: ativo ? Colors.white : _texto,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _mostrarToast(
                      'Gorjeta de R\$ $valorSelecionado,00 enviada para João Pedro!',
                      cor: _verdeSucesso,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: _verde,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Enviar R\$ $valorSelecionado,00',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _tituloDinamicoKeeta({
    required bool entregue,
    required PedidoAtivoCronometro crono,
  }) {
    if (entregue) return 'Pedido entregue';
    return crono.tituloStatus;
  }

  String _formaPagamentoResolvida(
    FFAppState estado,
    Map<String, dynamic>? pedidoMatch,
  ) {
    final raw = (pedidoMatch?['metodo_pagamento'] ??
            pedidoMatch?['formaPagamento'] ??
            pedidoMatch?['pagamento'] ??
            estado.formaPagamentoPadrao)
        .toString()
        .trim();
    if (raw.isEmpty) return 'Pix';
    switch (raw.toLowerCase()) {
      case 'pix':
        return 'Pix';
      case 'cartao':
      case 'credito':
        return 'Cartão de Crédito';
      case 'debito':
        return 'Cartão de Débito';
      case 'dinheiro':
        return 'Pagamento na entrega';
      default:
        return raw;
    }
  }

  /// Barra de progresso em 4 segmentos com efeito animado de carregamento
  /// sincronizada com `OrderTrackingTimeline`.
  Widget _linhaProgresso4Etapas({
    required int etapa,
    required double progressoRota,
    required bool entregue,
  }) {
    return AnimatedOrderProgressBar(
      currentStage: etapa,
      isDelivered: entregue,
    );
  }

  Widget _botaoControleMapa({
    required IconData icone,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icone,
              color: _texto,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }

  /// Constrói o widget FlutterMap compartilhado entre o mini-mapa e o modo tela cheia
  Widget _construirCanvasMapa({
    required bool telaCheia,
    required ll.LatLng centroInicial,
    required bool rotaPronta,
    required bool entregue,
    required PedidoAtivoCronometro crono,
    required ll.LatLng posMoto,
    required bool paraEsquerda,
    required double bearingRad,
    required ({List<ll.LatLng> percorrido, List<ll.LatLng> restante}) trechos,
    required String textoBalaoMoto,
  }) {
    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: telaCheia ? _fullMapController : _mapController,
            options: MapOptions(
              initialCenter: centroInicial,
              initialZoom: telaCheia ? 14.4 : 13.8,
              minZoom: 10.5,
              maxZoom: 19.0,
              onTap: telaCheia ? null : (_, __) => _abrirMapaTelaCheia(),
              onMapReady: () {
                if (telaCheia) {
                  _fullMapaPronto = true;
                } else {
                  _mapaPronto = true;
                }
                if (!_carregandoRota && _pontosRota.length >= 2) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      _centralizarRota(animado: false, telaCheia: telaCheia);
                    }
                  });
                }
              },
            ),
            children: [
              _construirTileLayer(),
              if (rotaPronta)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _pontosRota,
                      color: Colors.white.withValues(alpha: 0.94),
                      strokeWidth: 9.0,
                      strokeCap: StrokeCap.round,
                      strokeJoin: StrokeJoin.round,
                    ),
                    if (entregue)
                      Polyline(
                        points: _pontosRota,
                        color: _verde,
                        strokeWidth: 4.8,
                        strokeCap: StrokeCap.round,
                        strokeJoin: StrokeJoin.round,
                      )
                    else ...[
                      if (trechos.percorrido.length >= 2)
                        Polyline(
                          points: trechos.percorrido,
                          color: _dourado,
                          strokeWidth: 4.6,
                          strokeCap: StrokeCap.round,
                          strokeJoin: StrokeJoin.round,
                        ),
                      if (trechos.restante.length >= 2)
                        Polyline(
                          points: trechos.restante,
                          color: _verde,
                          strokeWidth: 4.8,
                          strokeCap: StrokeCap.round,
                          strokeJoin: StrokeJoin.round,
                        ),
                    ],
                  ],
                ),
              if (rotaPronta)
                MarkerLayer(
                  markers: [
                    // Origem fixa: Sabor Local (Rua Cubatão, 726)
                    Marker(
                      point: _restaurante,
                      width: 120,
                      height: 62,
                      alignment: Alignment.bottomCenter,
                      child: const _MarcadorPin(
                        corFundo: _verde,
                        corBorda: Colors.white,
                        icone: Icons.storefront_rounded,
                        rotulo: 'Sabor Local',
                        labelAbaixo: true,
                      ),
                    ),
                    // Destino do cliente em dourado #E89B25
                    Marker(
                      point: _cliente,
                      width: entregue ? 132 : 90,
                      height: 70,
                      alignment: Alignment.topCenter,
                      child: _MarcadorPin(
                        corFundo: entregue ? _verdeSucesso : _dourado,
                        corBorda: Colors.white,
                        icone: entregue
                            ? Icons.check_rounded
                            : Icons.location_on_rounded,
                        rotulo: entregue ? 'Entregue' : 'Você',
                        estiloBalao: true,
                      ),
                    ),
                    // Moto em movimento com balão branco flutuante acima ("3,5 km | 7 min")
                    if (!entregue)
                      Marker(
                        point: posMoto,
                        width: 158,
                        height: 98,
                        alignment: const Alignment(0.0, 0.34),
                        child: _MarcadorMotoboy(
                          viradoParaEsquerda: paraEsquerda,
                          bearingRad: bearingRad,
                          entregue: false,
                          textoBalao: textoBalaoMoto,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),

        // Loading limpo enquanto resolve endereço real e rota
        if (_carregandoRota)
          Positioned.fill(
            child: Container(
              color: _creme.withValues(alpha: 0.90),
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: _verde,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Traçando rota real...',
                      style: TextStyle(
                        color: _texto,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Controles circulares flutuantes à direita (centralizar, +, -, expandir)
        if (rotaPronta)
          Positioned(
            right: 10,
            top: telaCheia ? MediaQuery.paddingOf(context).top + 66 : 10,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _botaoControleMapa(
                  icone: Icons.my_location_rounded,
                  tooltip: 'Centralizar rota',
                  onTap: () => _recentralizarComToque(telaCheia: telaCheia),
                ),
                const SizedBox(height: 8),
                _botaoControleMapa(
                  icone: Icons.add_rounded,
                  tooltip: 'Aproximar',
                  onTap: () => _ajustarZoomMapa(1.0, telaCheia: telaCheia),
                ),
                const SizedBox(height: 8),
                _botaoControleMapa(
                  icone: Icons.remove_rounded,
                  tooltip: 'Afastar',
                  onTap: () => _ajustarZoomMapa(-1.0, telaCheia: telaCheia),
                ),
                if (!telaCheia) ...[
                  const SizedBox(height: 8),
                  _botaoControleMapa(
                    icone: Icons.open_in_full_rounded,
                    tooltip: 'Expandir mapa',
                    onTap: _abrirMapaTelaCheia,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  /// Modo Mapa em Tela Cheia com botão voltar `<` no topo esquerdo e controles na direita
  Widget _construirModoTelaCheia({
    required BuildContext context,
    required ll.LatLng centroInicial,
    required bool rotaPronta,
    required bool entregue,
    required PedidoAtivoCronometro crono,
    required ll.LatLng posMoto,
    required bool paraEsquerda,
    required double bearingRad,
    required ({List<ll.LatLng> percorrido, List<ll.LatLng> restante}) trechos,
    required String textoBalaoMoto,
  }) {
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Stack(
      children: [
        Positioned.fill(
          child: _construirCanvasMapa(
            telaCheia: true,
            centroInicial: centroInicial,
            rotaPronta: rotaPronta,
            entregue: entregue,
            crono: crono,
            posMoto: posMoto,
            paraEsquerda: paraEsquerda,
            bearingRad: bearingRad,
            trechos: trechos,
            textoBalaoMoto: textoBalaoMoto,
          ),
        ),
        // Topo esquerdo: botão voltar `<` + pílula de status ao vivo
        Positioned(
          top: topInset + 10,
          left: 14,
          right: 64,
          child: Row(
            children: [
              Material(
                color: Colors.white,
                shape: const CircleBorder(),
                elevation: 4,
                shadowColor: Colors.black.withValues(alpha: 0.16),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _fecharMapaTelaCheia,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: _texto,
                      size: 19,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.two_wheeler_rounded,
                        size: 16,
                        color: _verde,
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          entregue
                              ? 'Pedido entregue'
                              : '${crono.tituloStatus} • Prev. ${crono.previsaoHoraTexto}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _texto,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Cartão inferior compacto no modo tela cheia
        Positioned(
          left: 16,
          right: 16,
          bottom: bottomInset + 16,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _verde.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: _dourado,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        textoBalaoMoto,
                        style: const TextStyle(
                          color: _verde,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _enderecoDestinoExibicao,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _textoSuave,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: _fecharMapaTelaCheia,
                  style: FilledButton.styleFrom(
                    backgroundColor: _verde,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Detalhes',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<BoxShadow> get _sombraCard => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final numeroPedido = _numeroPedidoResolvido();
    final pedidoCorrespondente = _encontrarPedidoLocalCorrespondente();
    final resumoItensTexto = (widget.resumoItens ?? '').trim().isNotEmpty
        ? widget.resumoItens!.trim()
        : (pedidoCorrespondente?['resumo_itens']?.toString().trim() ??
            pedidoCorrespondente?['itensResumo']?.toString().trim() ??
            '');
    final valorResolvido = widget.valorTotal ??
        double.tryParse((pedidoCorrespondente?['total'] ??
                pedidoCorrespondente?['valorTotal'] ??
                '')
            .toString());
    final valorFmt = _valorFormatado(valorResolvido);
    final entregueFixo = _pedidoJaEntregue;

    final centroInicial = ll.LatLng(
      (_restaurante.latitude + _cliente.latitude) / 2,
      (_restaurante.longitude + _cliente.longitude) / 2,
    );

    final estado = FFAppState();
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      color: _creme,
      child: AnimatedBuilder(
        animation: estado,
        builder: (context, _) {
          final rotaPronta = !_carregandoRota && _pontosRota.length >= 2;
          final crono = _cronometroEfetivo(estado);
          final entregue = entregueFixo || crono.entregue;
          final etapa = entregue ? 3 : crono.etapa;
          final progressoRotaReal = !rotaPronta
              ? 0.0
              : (entregue ? 1.0 : crono.progressoRota);
          final posMoto = !rotaPronta
              ? _restaurante
              : (entregue ? _cliente : _posicaoNaRota(progressoRotaReal));
          final paraEsquerda =
              rotaPronta ? _indoParaEsquerda(progressoRotaReal) : false;
          final bearingRad =
              rotaPronta ? _bearingSuaveNaRota(progressoRotaReal) : 0.0;
          final trechos = rotaPronta
              ? _dividirRota(progressoRotaReal)
              : (
                  percorrido: const <ll.LatLng>[],
                  restante: const <ll.LatLng>[],
                );
          final codigoEntrega = _resolverCodigoEntrega4Digitos(
            estado,
            crono,
            pedidoCorrespondente,
            numeroPedido,
          );

          if (!entregue &&
              numeroPedido.isNotEmpty &&
              etapa > _ultimaEtapaNotificacaoLimpa) {
            _ultimaEtapaNotificacaoLimpa = etapa;
            if (etapa > 0) {
              unawaited(
                OrderNotificationService.instance.limparEtapasAnteriores(
                  pedidoId: numeroPedido,
                  etapaAtual: etapa,
                ),
              );
            }
          }

          final distRestante = _distanciaRestanteFormatada(progressoRotaReal);
          final String textoBalaoMoto = entregue
              ? 'Entregue'
              : (crono.aguardandoCodigo
                  ? 'No local • Cód. $codigoEntrega'
                  : '$distRestante | ${crono.minutosRestantes} min');

          final formaPagamento =
              _formaPagamentoResolvida(estado, pedidoCorrespondente);
          final nomeCliente = estado.usuarioNome.trim().isNotEmpty
              ? estado.usuarioNome.trim()
              : 'Cliente Sabor Local';
          final telCliente = estado.usuarioTelefone.trim();

          // Modo Mapa em Tela Cheia
          if (_mapaTelaCheia) {
            return _construirModoTelaCheia(
              context: context,
              centroInicial: centroInicial,
              rotaPronta: rotaPronta,
              entregue: entregue,
              crono: crono,
              posMoto: posMoto,
              paraEsquerda: paraEsquerda,
              bearingRad: bearingRad,
              trechos: trechos,
              textoBalaoMoto: textoBalaoMoto,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Barra superior limpa em #F6F7F9: `<` à esquerda e fone/suporte à direita
              Padding(
                padding: EdgeInsets.fromLTRB(12, topInset + 6, 12, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 1,
                      shadowColor: Colors.black.withValues(alpha: 0.08),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          if (Navigator.of(context).canPop()) {
                            context.pop();
                          } else {
                            context.goNamed('HomePage');
                          }
                        },
                        child: const SizedBox(
                          width: 42,
                          height: 42,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: _texto,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    if (numeroPedido.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(99),
                          boxShadow: _sombraCard,
                        ),
                        child: Text(
                          'Pedido $numeroPedido',
                          style: const TextStyle(
                            color: _textoSuave,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 1,
                      shadowColor: Colors.black.withValues(alpha: 0.08),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _abrirSheetSuporte(context, numeroPedido),
                        child: const SizedBox(
                          width: 42,
                          height: 42,
                          child: Icon(
                            Icons.headset_mic_outlined,
                            color: _texto,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Conteúdo rolável estilo Keeta
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16, 8, 16, bottomInset + 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Título dinâmico + pulso discreto de status + descrição sincronizada
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _StatusPulsanteIndicador(isDelivered: entregue),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _tituloDinamicoKeeta(
                                entregue: entregue,
                                crono: crono,
                              ),
                              style: const TextStyle(
                                color: _texto,
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                                height: 1.15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        crono.descricaoStatus,
                        style: const TextStyle(
                          color: _textoSuave,
                          fontSize: 13.2,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Banner de aviso dispensável em dourado suave (#E89B25 14% opacidade)
                      if (!entregue && _mostrarBannerAviso) ...[
                        Container(
                          padding: const EdgeInsets.fromLTRB(13, 11, 8, 11),
                          decoration: BoxDecoration(
                            color: _dourado.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.info_outline_rounded,
                                  color: Color(0xFF9A5B06),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  'O pedido pode chegar antes do previsto. Confira as atualizações. Horário estimado da entrega: ${crono.previsaoHoraTexto}',
                                  style: const TextStyle(
                                    color: Color(0xFF784304),
                                    fontSize: 12.2,
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _mostrarBannerAviso = false);
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: Color(0xFF784304),
                                    size: 17,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // ======================================================
                      // CARD 1 — Progresso Visual + Previsão + Mini-Mapa Interativo
                      // ======================================================
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: _sombraCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Linha de progresso ilustrada em 4 etapas
                            _linhaProgresso4Etapas(
                              etapa: etapa,
                              progressoRota: progressoRotaReal,
                              entregue: entregue,
                            ),
                            const SizedBox(height: 16),

                            // Linha de previsão em negrito + horário original
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: _abrirMapaTelaCheia,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          entregue
                                              ? _horarioEntregaFormatado()
                                              : '${crono.faixaPrevisaoTexto.replaceAll(' - ', '–')}  Previsão de entrega atual',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: _texto,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: _textoSuave,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    entregue
                                        ? 'Entrega concluída com sucesso pelo Sabor Local'
                                        : 'Horário estimado da entrega original: ${crono.previsaoHoraTexto}',
                                    style: const TextStyle(
                                      color: _textoSuave,
                                      fontSize: 12.2,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Faixa de status em dourado suave ("⚡ No Horário" ou alerta trânsito)
                            if (!entregue)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: crono.avisoDemora != null
                                        ? const Color(0xFFFEF3C7)
                                        : _dourado.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        crono.avisoDemora != null
                                            ? Icons.traffic_rounded
                                            : Icons.bolt_rounded,
                                        size: 15,
                                        color: const Color(0xFFB45309),
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          crono.avisoDemora != null
                                              ? crono.avisoDemora!
                                              : 'No Horário',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF92400E),
                                            fontSize: 12.2,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 14),

                            // Mapa embutido interativo (height: 230, Radius 16)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: SizedBox(
                                height: 230,
                                width: double.infinity,
                                child: _construirCanvasMapa(
                                  telaCheia: false,
                                  centroInicial: centroInicial,
                                  rotaPronta: rotaPronta,
                                  entregue: entregue,
                                  crono: crono,
                                  posMoto: posMoto,
                                  paraEsquerda: paraEsquerda,
                                  bearingRad: bearingRad,
                                  trechos: trechos,
                                  textoBalaoMoto: textoBalaoMoto,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Dois botões em pílula na base do Card 1
                            if (entregue)
                              SizedBox(
                                height: 46,
                                child: FilledButton.icon(
                                  onPressed: () => _pedirNovamente(context),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _verde,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.replay_rounded,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Pedir novamente',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 44,
                                      child: OutlinedButton(
                                        onPressed: () {
                                          HapticFeedback.selectionClick();
                                          if (etapa < 2) {
                                            context.pushNamed(
                                              'CadastroEnderecoPage',
                                            );
                                          } else {
                                            _abrirMapaTelaCheia();
                                          }
                                        },
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFF3F4F6),
                                          foregroundColor: _texto,
                                          side: BorderSide.none,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(24),
                                          ),
                                        ),
                                        child: Text(
                                          etapa < 2
                                              ? 'Alterar endereço'
                                              : 'Ver rota completa',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: SizedBox(
                                      height: 44,
                                      child: FilledButton(
                                        onPressed: () {
                                          if (etapa < 2 && !_lembreteEnviado) {
                                            HapticFeedback.lightImpact();
                                            setState(
                                              () => _lembreteEnviado = true,
                                            );
                                            _mostrarToast(
                                              'Lembrete enviado para a cozinha Sabor Local!',
                                            );
                                          } else {
                                            _marcarPedidoComoEntregue(
                                              context,
                                              estado,
                                              numeroPedido,
                                            );
                                          }
                                        },
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              crono.aguardandoCodigo
                                                  ? _dourado
                                                  : _verde,
                                          foregroundColor:
                                              crono.aguardandoCodigo
                                                  ? _verde
                                                  : Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(24),
                                          ),
                                        ),
                                        child: Text(
                                          (etapa < 2 && !_lembreteEnviado)
                                              ? 'Enviar lembrete'
                                              : 'Já recebi o pedido',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ======================================================
                      // CARD 2 — Código de entrega de 4 dígitos em destaque
                      // ======================================================
                      if (!entregue && codigoEntrega.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _dourado.withValues(alpha: 0.45),
                              width: 1.2,
                            ),
                            boxShadow: _sombraCard,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: _verde.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.verified_user_rounded,
                                  color: _verde,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Código de entrega',
                                      style: TextStyle(
                                        color: _texto,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Informe este código ao motoboy na entrega',
                                      style: TextStyle(
                                        color: _textoSuave,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Material(
                                color: _dourado,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: codigoEntrega),
                                    );
                                    HapticFeedback.lightImpact();
                                    _mostrarToast(
                                      'Código $codigoEntrega copiado!',
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Text(
                                      codigoEntrega.split('').join(' '),
                                      style: const TextStyle(
                                        color: _verde,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.0,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ======================================================
                      // CARD 3 — Entregador e Loja
                      // ======================================================
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: _sombraCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Avatar centralizado do entregador
                            Center(
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: _verde,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _dourado,
                                        width: 2.2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.sports_motorsports_rounded,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  Positioned(
                                    bottom: -7,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(99),
                                        boxShadow: _sombraCard,
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.star_rounded,
                                            size: 12,
                                            color: _dourado,
                                          ),
                                          SizedBox(width: 2),
                                          Text(
                                            '4,9',
                                            style: TextStyle(
                                              color: _texto,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'João Pedro',
                                  style: TextStyle(
                                    color: _texto,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: _textoSuave,
                                  size: 18,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Motocicleta • Honda CG 160 • (11) 94250-5229',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _textoSuave,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Botão destacado WhatsApp do Motoboy (sem chat interno)
                            SizedBox(
                              height: 48,
                              child: FilledButton.icon(
                                onPressed: () => _chamarMotoboyWhatsApp(
                                  context,
                                  numeroPedido,
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF25D366),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.chat_rounded,
                                  size: 19,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Chamar motoboy no WhatsApp',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Divider(height: 1, color: _borda),
                            ),

                            // Linha da loja: Sabor Local • Cozinha Artesanal
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _dourado.withValues(alpha: 0.6),
                                      width: 1.4,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: Image.asset(
                                      'assets/images/logo_sabor_mineiro_circulo.png',
                                      width: 42,
                                      height: 42,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 11),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Sabor Local',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: _texto,
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(height: 1),
                                      Text(
                                        'Sabor Local • Cozinha Artesanal',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: _textoSuave,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Material(
                                  color: const Color(0xFFF3F4F6),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () =>
                                        _abrirSheetSuporte(context, numeroPedido),
                                    child: const SizedBox(
                                      width: 38,
                                      height: 38,
                                      child: Icon(
                                        Icons.phone_outlined,
                                        color: _texto,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Material(
                                  color: const Color(0xFFF3F4F6),
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () =>
                                        _abrirSheetSuporte(context, numeroPedido),
                                    child: const SizedBox(
                                      width: 38,
                                      height: 38,
                                      child: Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        color: _verde,
                                        size: 17,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ======================================================
                      // CARD 4 — Detalhes do Pedido
                      // ======================================================
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: _sombraCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Endereço real + nome/telefone + "Editar >"
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.location_on_outlined,
                                    color: _verde,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _enderecoDestinoExibicao,
                                        style: const TextStyle(
                                          color: _texto,
                                          fontSize: 13.8,
                                          fontWeight: FontWeight.w700,
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        telCliente.isNotEmpty
                                            ? '$nomeCliente • $telCliente'
                                            : nomeCliente,
                                        style: const TextStyle(
                                          color: _textoSuave,
                                          fontSize: 12.2,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!entregue)
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      context.pushNamed('CadastroEnderecoPage');
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Editar',
                                            style: TextStyle(
                                              color: _verde,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right_rounded,
                                            color: _verde,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1, color: _borda),
                            ),

                            // Loja + resumo real dos itens
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.storefront_outlined,
                                    color: _verde,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        numeroPedido.isNotEmpty
                                            ? 'Sabor Local • $numeroPedido'
                                            : 'Sabor Local',
                                        style: const TextStyle(
                                          color: _texto,
                                          fontSize: 13.8,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        resumoItensTexto.isNotEmpty
                                            ? resumoItensTexto
                                            : 'Pratos artesanais Sabor Local',
                                        style: const TextStyle(
                                          color: _textoSuave,
                                          fontSize: 12.8,
                                          fontWeight: FontWeight.w500,
                                          height: 1.35,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      const Text(
                                        'Saída: $_enderecoLoja',
                                        style: TextStyle(
                                          color: Color(0xFF9CA3AF),
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1, color: _borda),
                            ),

                            // Forma de pagamento + valor total real
                            Row(
                              children: [
                                const Icon(
                                  Icons.receipt_outlined,
                                  color: _verde,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Pago via $formaPagamento',
                                    style: const TextStyle(
                                      color: _textoSuave,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (valorFmt.isNotEmpty)
                                  Text(
                                    valorFmt,
                                    style: const TextStyle(
                                      color: _verde,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!entregue)
                Container(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    bottomInset > 0 ? bottomInset + 8 : 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: const Border(
                      top: BorderSide(color: _borda, width: 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _marcarPedidoComoEntregue(
                        context,
                        estado,
                        numeroPedido,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _verde,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Marcar como entregue',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ResultadoRota {
  const _ResultadoRota({
    required this.pontos,
    required this.duracaoSegundos,
    this.duracaoTransitoSegundos,
    this.distanciaMetros = 0,
    this.distanciaTexto,
  });

  final List<ll.LatLng> pontos;
  final int duracaoSegundos;
  final int? duracaoTransitoSegundos;
  final int distanciaMetros;
  final String? distanciaTexto;
}

class _MarcadorPin extends StatelessWidget {
  const _MarcadorPin({
    required this.corFundo,
    required this.corBorda,
    required this.icone,
    required this.rotulo,
    this.labelAbaixo = false,
    this.estiloBalao = false,
  });

  final Color corFundo;
  final Color corBorda;
  final IconData icone;
  final String rotulo;
  final bool labelAbaixo;
  final bool estiloBalao;

  @override
  Widget build(BuildContext context) {
    final badge = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: estiloBalao ? 10 : 8,
            vertical: estiloBalao ? 4 : 3,
          ),
          decoration: BoxDecoration(
            color: estiloBalao ? corFundo : Colors.white,
            borderRadius: BorderRadius.circular(estiloBalao ? 12 : 10),
            border: Border.all(
              color: estiloBalao ? Colors.white : corFundo,
              width: estiloBalao ? 1.5 : 1.2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E000000),
                blurRadius: 7,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            rotulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: estiloBalao ? Colors.white : corFundo,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (estiloBalao && !labelAbaixo)
          CustomPaint(
            size: const Size(10, 5),
            painter: _TrianguloBalaoPainter(cor: corFundo),
          ),
      ],
    );

    final circulo = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: corFundo,
        shape: BoxShape.circle,
        border: Border.all(color: corBorda, width: 2.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x38000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icone, color: Colors.white, size: 18),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: labelAbaixo
          ? [circulo, const SizedBox(height: 3), badge]
          : [badge, SizedBox(height: estiloBalao ? 2 : 3), circulo],
    );
  }
}

class _TrianguloBalaoPainter extends CustomPainter {
  const _TrianguloBalaoPainter({required this.cor});

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(covariant _TrianguloBalaoPainter oldDelegate) =>
      oldDelegate.cor != cor;
}

class _MarcadorMotoboy extends StatelessWidget {
  const _MarcadorMotoboy({
    required this.viradoParaEsquerda,
    required this.entregue,
    this.bearingRad = 0.0,
    this.textoBalao = '',
  });

  final bool viradoParaEsquerda;
  final bool entregue;
  final double bearingRad;
  final String textoBalao;

  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _texto = Color(0xFF111827);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (textoBalao.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2B000000),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              textoBalao,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _texto,
                fontSize: 11.2,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          CustomPaint(
            size: const Size(10, 5),
            painter: const _TrianguloBalaoPainter(cor: Colors.white),
          ),
          const SizedBox(height: 2),
        ],
        SizedBox(
          width: 54,
          height: 54,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Anel direcional suave apontando para o sentido da rua (bearing)
              if (!entregue)
                Transform.rotate(
                  angle: bearingRad,
                  child: const SizedBox(
                    width: 52,
                    height: 52,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: 0,
                          child: CustomPaint(
                            size: Size(11, 7),
                            painter: _SetaDirecaoMotoPainter(cor: _verde),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _dourado.withValues(alpha: 0.24),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _verde,
                  shape: BoxShape.circle,
                  border: Border.all(color: _dourado, width: 2.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3D000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Transform(
                  alignment: Alignment.center,
                  transform: (!entregue && viradoParaEsquerda)
                      ? Matrix4.diagonal3Values(-1.0, 1.0, 1.0)
                      : Matrix4.identity(),
                  child: Icon(
                    entregue ? Icons.check_rounded : Icons.two_wheeler_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SetaDirecaoMotoPainter extends CustomPainter {
  const _SetaDirecaoMotoPainter({required this.cor});

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(path, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(covariant _SetaDirecaoMotoPainter oldDelegate) =>
      oldDelegate.cor != cor;
}

/// Barra de progresso em 4 segmentos horizontais arredondados com efeito animado
/// de carregamento (shimmer contínuo estilo iFood) na etapa atual, 100% guiada
/// pela `OrderTrackingTimeline`.
class AnimatedOrderProgressBar extends StatefulWidget {
  const AnimatedOrderProgressBar({
    super.key,
    required this.currentStage,
    required this.isDelivered,
  });

  final int currentStage;
  final bool isDelivered;

  @override
  State<AnimatedOrderProgressBar> createState() =>
      _AnimatedOrderProgressBarState();
}

class _AnimatedOrderProgressBarState extends State<AnimatedOrderProgressBar>
    with SingleTickerProviderStateMixin {
  static const Color _verdeEscuro = Color(0xFF1B3B1A);
  static const Color _verdeVivo = Color(0xFF2E7D32);
  static const Color _verdeBrilho = Color(0xFF4CAF50);
  static const Color _cinzaNeutro = Color(0xFFE5E7EB);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (!widget.isDelivered) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedOrderProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDelivered && _controller.isAnimating) {
      _controller.stop();
    } else if (!widget.isDelivered && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stages = OrderTrackingTimeline.stages;
    final int stageAtual = widget.currentStage.clamp(0, stages.length - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: List.generate(stages.length, (idx) {
            final bool concluido = widget.isDelivered || idx < stageAtual;
            final bool atual = !widget.isDelivered && idx == stageAtual;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: idx < stages.length - 1 ? 6.0 : 0.0,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: SizedBox(
                    height: 6,
                    child: concluido
                        ? const ColoredBox(color: _verdeEscuro)
                        : (atual
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  ColoredBox(
                                    color: _verdeEscuro.withValues(alpha: 0.16),
                                  ),
                                  AnimatedBuilder(
                                    animation: _controller,
                                    builder: (context, _) {
                                      return LayoutBuilder(
                                        builder: (context, constraints) {
                                          final w = constraints.maxWidth;
                                          final barW = w * 0.56;
                                          final dx = -barW +
                                              (_controller.value * (w + barW));
                                          return Transform.translate(
                                            offset: Offset(dx, 0),
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: Container(
                                                width: barW,
                                                height: 6,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(99),
                                                  gradient:
                                                      const LinearGradient(
                                                    colors: [
                                                      Color(0x002E7D32),
                                                      _verdeVivo,
                                                      _verdeBrilho,
                                                      _verdeEscuro,
                                                      Color(0x001B3B1A),
                                                    ],
                                                    stops: [
                                                      0.0,
                                                      0.25,
                                                      0.55,
                                                      0.82,
                                                      1.0,
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ],
                              )
                            : const ColoredBox(color: _cinzaNeutro)),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(stages.length, (idx) {
            final bool ativo =
                (!widget.isDelivered && idx == stageAtual) ||
                    (widget.isDelivered && idx == stages.length - 1);
            final bool passado = widget.isDelivered || idx <= stageAtual;
            final String label = (widget.isDelivered && idx == stages.length - 1)
                ? 'Entregue'
                : stages[idx].shortLabel;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: idx < stages.length - 1 ? 6.0 : 0.0,
                ),
                child: Text(
                  label,
                  textAlign: idx == 0
                      ? TextAlign.left
                      : (idx == stages.length - 1
                          ? TextAlign.right
                          : TextAlign.center),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ativo
                        ? _verdeEscuro
                        : (passado ? _texto : _textoSuave),
                    fontSize: 11,
                    fontWeight: ativo ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Indicador discreto pulsante ao lado do título da etapa atual;
/// para automaticamente ao marcar o pedido como entregue.
class _StatusPulsanteIndicador extends StatefulWidget {
  const _StatusPulsanteIndicador({required this.isDelivered});

  final bool isDelivered;

  @override
  State<_StatusPulsanteIndicador> createState() =>
      _StatusPulsanteIndicadorState();
}

class _StatusPulsanteIndicadorState extends State<_StatusPulsanteIndicador>
    with SingleTickerProviderStateMixin {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeVivo = Color(0xFF2E7D32);

  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.45).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _opacityAnim = Tween<double>(begin: 0.55, end: 0.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    if (!widget.isDelivered) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _StatusPulsanteIndicador oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDelivered && _pulseCtrl.isAnimating) {
      _pulseCtrl.stop();
    } else if (!widget.isDelivered && !_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isDelivered) {
      return Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: _verde,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 15,
        ),
      );
    }

    return SizedBox(
      width: 22,
      height: 22,
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (context, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: _scaleAnim.value,
                child: Opacity(
                  opacity: _opacityAnim.value,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: _verdeVivo,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: _verde,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
