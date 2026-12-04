import 'package:flutter/material.dart'
    show ChangeNotifier, Color, Colors, VoidCallback;
import '/backend/api_requests/api_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'flutter_flow/flutter_flow_util.dart';
import '/custom_code/order_tracking_timeline.dart';
import 'dart:convert';
import 'dart:math' as math;

class FFAppState extends ChangeNotifier {
  static FFAppState _instance = FFAppState._internal();

  factory FFAppState() {
    return _instance;
  }

  FFAppState._internal();

  static void reset() {
    _instance = FFAppState._internal();
  }

  SharedPreferences? _prefs;
  String _usuarioEscopoUid = '';
  String get usuarioEscopoUid => _usuarioEscopoUid;

  String? _chaveUsuario(String base) {
    final uidLimpo = _usuarioEscopoUid.trim();
    if (uidLimpo.isEmpty) return null;
    return 'ff_u_${uidLimpo}_$base';
  }

  Future<void> _persistirStringUsuario(String base, String value) async {
    final chave = _chaveUsuario(base);
    if (chave == null) return;
    await _persistirString(chave, value);
  }

  Future<void> _persistirStringListUsuario(
    String base,
    List<String> value,
  ) async {
    final chave = _chaveUsuario(base);
    if (chave == null) return;
    await _persistirStringList(chave, value);
  }

  Future<void> _persistirBoolUsuario(String base, bool value) async {
    final chave = _chaveUsuario(base);
    if (chave == null) return;
    await _persistirBool(chave, value);
  }

  bool _pertenceAoUsuarioAtual(Map raw, String uidAlvo) {
    if (uidAlvo.isEmpty) return false;
    final dono = (raw['user_uid'] ?? raw['userUid'] ?? '').toString().trim();
    if (dono.isEmpty) return true;
    return dono == uidAlvo;
  }

  Future<void> _limparChavesGlobaisLegadas() async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      _prefs = prefs;
      const chavesLegadas = [
        'ff_pedidosAtivos',
        'ff_pedidosUsuario',
        'ff_cartoesSalvos',
        'ff_formaPagamentoPadrao',
        'ff_cartaoPadraoId',
        'ff_jaFezPrimeiraCompra',
        'ff_favoritosIds',
        'ff_favoritosProdutos',
        'ff_pedidoAtivo',
        'ff_pedidoAtivoId',
        'ff_pedidoAtivoTimestamp',
        'ff_pedidoAtivoStatus',
        'ff_pedidoAtivoItensResumo',
        'ff_pedidoAtivoValor',
        'ff_pedidoAtivoCodigoEntrega',
        'ff_pedidoAtivoDistanciaKm',
        'ff_pedidoAtivoDuracaoSegundos',
      ];
      for (final k in chavesLegadas) {
        if (prefs.containsKey(k)) {
          await prefs.remove(k);
        }
      }
    } catch (_) {}
  }

  /// Sincroniza todo o histórico de pedidos, pedidos ativos, cartões salvos,
  /// favoritos e cupons estritamente ao [uid] do usuário autenticado.
  /// Garante isolamento total entre contas (uma conta nova nunca vê dados de outra).
  Future<void> sincronizarEscopoUsuario(String? uid) async {
    final novoUid = (uid ?? '').trim();
    final trocouUsuario = _usuarioEscopoUid != novoUid;
    _usuarioEscopoUid = novoUid;

    // Reseta o estado em memória pertencente a usuário antes de carregar o novo escopo
    _pedidosAtivos = [];
    _pedidoAtivoProgressoRota = 0.0;
    _pedidosUsuario = LoggableList([]);
    _cartoesSalvos = LoggableList([]);
    _formaPagamentoPadrao = '';
    _cartaoPadraoId = '';
    _favoritosIds = LoggableList([]);
    _favoritosProdutos = {};
    _jaFezPrimeiraCompra = false;
    _cuponsUtilizados = LoggableList([]);

    if (trocouUsuario || novoUid.isEmpty) {
      _carrinhoItens = LoggableList([]);
      _cupomCodigo = '';
      _cupomPercentual = 0.0;
      _enderecosSalvos = LoggableList([]);
    }

    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _limparChavesGlobaisLegadas();

      if (novoUid.isNotEmpty) {
        final prefs = _prefs!;
        final kFavIds = _chaveUsuario('favoritosIds')!;
        final favIds = prefs.getStringList(kFavIds);
        if (favIds != null) {
          _favoritosIds = LoggableList(
            favIds.map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
          );
        }

        final kFavMap = _chaveUsuario('favoritosProdutos')!;
        final favMapRaw = prefs.getString(kFavMap);
        if (favMapRaw != null && favMapRaw.trim().isNotEmpty) {
          final decoded = jsonDecode(favMapRaw);
          if (decoded is Map) {
            _favoritosProdutos = decoded.map(
              (k, v) => MapEntry(
                k.toString(),
                v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{},
              ),
            );
          }
        }

        final kCupons = _chaveUsuario('cuponsUtilizados')!;
        final cuponsSalvos = prefs.getStringList(kCupons);
        if (cuponsSalvos != null) {
          _cuponsUtilizados = LoggableList(
            cuponsSalvos
                .map((e) => e.trim().toUpperCase())
                .where((e) => e.isNotEmpty)
                .toList(),
          );
        }

        _jaFezPrimeiraCompra =
            prefs.getBool(_chaveUsuario('jaFezPrimeiraCompra')!) ?? false;

        final pedidosAtivosRaw =
            prefs.getString(_chaveUsuario('pedidosAtivos')!);
        final listaAtivosCarregada = <Map<String, dynamic>>[];
        if (pedidosAtivosRaw != null && pedidosAtivosRaw.trim().isNotEmpty) {
          final decoded = jsonDecode(pedidosAtivosRaw);
          if (decoded is List) {
            for (final item in decoded.whereType<Map>()) {
              if (!_pertenceAoUsuarioAtual(item, novoUid)) continue;
              final mapa = _normalizarPedidoAtivoMapa(
                Map<String, dynamic>.from(item),
              );
              mapa['user_uid'] = novoUid;
              final idLimpo = (mapa['id'] ?? '').toString().trim();
              if (idLimpo.isNotEmpty &&
                  !statusIndicaEntregue(mapa['status']?.toString())) {
                listaAtivosCarregada.add(mapa);
              }
            }
          }
        }
        _pedidosAtivos = listaAtivosCarregada;

        final pedidosRaw = prefs.getString(_chaveUsuario('pedidosUsuario')!);
        if (pedidosRaw != null && pedidosRaw.trim().isNotEmpty) {
          final decoded = jsonDecode(pedidosRaw);
          if (decoded is List) {
            _pedidosUsuario = LoggableList(
              decoded
                  .whereType<Map>()
                  .where((e) => _pertenceAoUsuarioAtual(e, novoUid))
                  .map((e) => {
                        ...Map<String, dynamic>.from(e),
                        'user_uid': novoUid,
                      })
                  .where((e) =>
                      ((e['numero'] ?? e['id'])?.toString().trim().isNotEmpty ??
                          false))
                  .toList(),
            );
          }
        }

        final cartoesRaw = prefs.getString(_chaveUsuario('cartoesSalvos')!);
        if (cartoesRaw != null && cartoesRaw.trim().isNotEmpty) {
          final decoded = jsonDecode(cartoesRaw);
          if (decoded is List) {
            _cartoesSalvos = LoggableList(
              decoded
                  .whereType<Map>()
                  .where((e) => _pertenceAoUsuarioAtual(e, novoUid))
                  .map((e) => {
                        ...Map<String, dynamic>.from(e),
                        'user_uid': novoUid,
                      })
                  .toList(),
            );
          }
        }

        final formaPadraoSalva =
            prefs.getString(_chaveUsuario('formaPagamentoPadrao')!)?.trim() ??
                '';
        if (formaPadraoSalva.isNotEmpty &&
            formaPadraoSalva != 'vale_refeicao' &&
            formaPadraoSalva != 'vale_alimentacao') {
          _formaPagamentoPadrao = formaPadraoSalva;
        }
        final cartaoPadraoSalvo =
            prefs.getString(_chaveUsuario('cartaoPadraoId')!)?.trim() ?? '';
        if (cartaoPadraoSalvo.isNotEmpty) {
          _cartaoPadraoId = cartaoPadraoSalvo;
        }
        final fotoUsuarioSalva =
            prefs.getString(_chaveUsuario('usuarioFotoUrl')!)?.trim() ?? '';
        if (fotoUsuarioSalva.isNotEmpty) {
          _usuarioFotoUrl = fotoUsuarioSalva;
        }
        final nomeUsuarioSalvo =
            prefs.getString(_chaveUsuario('usuarioNome')!)?.trim() ?? '';
        if (!ehNomePlaceholder(nomeUsuarioSalvo)) {
          _usuarioNome = nomeUsuarioSalvo;
        }
        final telUsuarioSalvo =
            prefs.getString(_chaveUsuario('usuarioTelefone')!)?.trim() ?? '';
        if (telUsuarioSalvo.isNotEmpty) {
          _usuarioTelefone = telUsuarioSalvo;
        }
        final parsedUid = int.tryParse(novoUid);
        if (parsedUid != null && parsedUid > 0) {
          _usuarioId = parsedUid;
        }
        final enderecosRaw = prefs.getString('sm_enderecos_salvos_uid_$novoUid') ??
            prefs.getString(_chaveUsuario('enderecosSalvos')!) ??
            (_usuarioEmail.trim().isNotEmpty
                ? prefs.getString(
                    'sm_enderecos_salvos_em_${_usuarioEmail.trim().toLowerCase()}',
                  )
                : null);
        if (enderecosRaw != null && enderecosRaw.trim().isNotEmpty) {
          final decoded = jsonDecode(enderecosRaw);
          if (decoded is List && decoded.isNotEmpty) {
            _enderecosSalvos = LoggableList(
              decoded
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList(),
            );
          }
        }
      } else {
        _usuarioId = 0;
      }
    } catch (_) {}

    notifyListeners();
    debugLogAppState(this);
  }

  Future initializePersistedState() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _limparChavesGlobaisLegadas();

      _notifStatusPedido = _prefs?.getBool('ff_notifStatusPedido') ?? true;
      _notifAlertasEntrega =
          _prefs?.getBool('ff_notifAlertasEntrega') ?? true;
      _notifOfertas = _prefs?.getBool('ff_notifOfertas') ?? true;
      _vibracaoESons = _prefs?.getBool('ff_vibracaoESons') ?? true;

      final distKmSalva = _prefs?.getDouble('ff_entregaDistanciaKm');
      if (distKmSalva != null && distKmSalva > 0) {
        _entregaDistanciaKm = distKmSalva;
      }
      final distTxtSalva =
          _prefs?.getString('ff_entregaDistanciaTexto')?.trim() ?? '';
      if (distTxtSalva.isNotEmpty) {
        _entregaDistanciaTexto = distTxtSalva;
      }
      final tempoSalvo = _prefs?.getInt('ff_entregaTempoMinutos');
      if (tempoSalvo != null && tempoSalvo > 0) {
        _entregaTempoMinutos = tempoSalvo;
      }
      final faixaSalva =
          _prefs?.getString('ff_entregaFaixaTempo')?.trim() ?? '';
      if (faixaSalva.isNotEmpty) {
        _entregaFaixaTempo = faixaSalva;
      }
      final taxaSalva = _prefs?.getDouble('ff_entregaTaxaBase');
      if (taxaSalva != null && taxaSalva >= 0) {
        _entregaTaxaBase = taxaSalva;
      }
      _entregaForaDeArea = _prefs?.getBool('ff_entregaForaDeArea') ?? false;
      _entregaEnderecoCalculado =
          _prefs?.getString('ff_entregaEnderecoCalculado')?.trim() ?? '';
      _entregaDestinoLat = _prefs?.getDouble('ff_entregaDestinoLat');
      _entregaDestinoLng = _prefs?.getDouble('ff_entregaDestinoLng');
      final durBaseSalva = _prefs?.getInt('ff_entregaDuracaoBaseSeg');
      if (durBaseSalva != null && durBaseSalva > 0) {
        _entregaDuracaoTrajetoBaseSegundos = durBaseSalva;
      }
      final durTransSalva = _prefs?.getInt('ff_entregaDuracaoTransitoSeg');
      if (durTransSalva != null && durTransSalva > 0) {
        _entregaDuracaoTrajetoTransitoSegundos = durTransSalva;
      }
      _entregaTransitoIntenso =
          _prefs?.getBool('ff_entregaTransitoIntenso') ?? false;

      final nomeSalvo = _prefs?.getString('ff_usuarioNome')?.trim() ?? '';
      if (!ehNomePlaceholder(nomeSalvo)) _usuarioNome = nomeSalvo;
      final telSalvo = _prefs?.getString('ff_usuarioTelefone')?.trim() ?? '';
      if (telSalvo.isNotEmpty) _usuarioTelefone = telSalvo;
      final emailSalvo = _prefs?.getString('ff_usuarioEmail')?.trim() ?? '';
      if (emailSalvo.isNotEmpty) _usuarioEmail = emailSalvo;
      final fotoSalva = _prefs?.getString('ff_usuarioFotoUrl')?.trim() ?? '';
      if (fotoSalva.isNotEmpty) _usuarioFotoUrl = fotoSalva;
      final idSalvo = _prefs?.getInt('ff_usuarioId') ?? 0;
      if (idSalvo > 0) _usuarioId = idSalvo;
    } catch (_) {}
  }

  Future<void> _persistirStringList(String key, List<String> value) async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      _prefs = prefs;
      await prefs.setStringList(key, value);
    } catch (_) {}
  }

  Future<void> _persistirString(String key, String value) async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      _prefs = prefs;
      await prefs.setString(key, value);
    } catch (_) {}
  }

  Future<void> _persistirBool(String key, bool value) async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      _prefs = prefs;
      await prefs.setBool(key, value);
    } catch (_) {}
  }

  Future<void> _persistirDouble(String key, double value) async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      _prefs = prefs;
      await prefs.setDouble(key, value);
    } catch (_) {}
  }

  Future<void> _persistirInt(String key, int value) async {
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      _prefs = prefs;
      await prefs.setInt(key, value);
    } catch (_) {}
  }

  void update(VoidCallback callback) {
    callback();
    notifyListeners();
  }

  late LoggableList<dynamic> _carrinhoItens = LoggableList([]);
  List<dynamic> get carrinhoItens =>
      _carrinhoItens?..logger = () => debugLogAppState(this);
  set carrinhoItens(List<dynamic> value) {
    if (value != null) {
      _carrinhoItens = LoggableList(value);
    }

    debugLogAppState(this);
  }

  void addToCarrinhoItens(dynamic value) {
    carrinhoItens.add(value);
  }

  void removeFromCarrinhoItens(dynamic value) {
    carrinhoItens.remove(value);
  }

  void removeAtIndexFromCarrinhoItens(int index) {
    carrinhoItens.removeAt(index);
  }

  void updateCarrinhoItensAtIndex(
    int index,
    dynamic Function(dynamic) updateFn,
  ) {
    carrinhoItens[index] = updateFn(_carrinhoItens[index]);
  }

  void insertAtIndexInCarrinhoItens(int index, dynamic value) {
    carrinhoItens.insert(index, value);
  }

  /// App state cupomCodigo
  String _cupomCodigo = '';
  String get cupomCodigo => _cupomCodigo;
  set cupomCodigo(String value) {
    _cupomCodigo = value;

    debugLogAppState(this);
  }

  /// App state cupomPercentual
  double _cupomPercentual = 0.0;
  double get cupomPercentual => _cupomPercentual;
  set cupomPercentual(double value) {
    _cupomPercentual = value;

    debugLogAppState(this);
  }

  /// App state enderecosSalvos
  late LoggableList<dynamic> _enderecosSalvos = LoggableList([]);
  List<dynamic> get enderecosSalvos =>
      _enderecosSalvos?..logger = () => debugLogAppState(this);
  set enderecosSalvos(List<dynamic> value) {
    if (value != null) {
      final sanitizados = value
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      _enderecosSalvos = LoggableList(sanitizados);
      final encoded = jsonEncode(sanitizados);
      _persistirStringUsuario('enderecosSalvos', encoded);
      if (_usuarioEscopoUid.trim().isNotEmpty) {
        _persistirString(
          'sm_enderecos_salvos_uid_${_usuarioEscopoUid.trim()}',
          encoded,
        );
      }
      if (_usuarioEmail.trim().isNotEmpty) {
        _persistirString(
          'sm_enderecos_salvos_em_${_usuarioEmail.trim().toLowerCase()}',
          encoded,
        );
      }
    }

    debugLogAppState(this);
  }

  void addToEnderecosSalvos(dynamic value) {
    enderecosSalvos.add(value);
  }

  void removeFromEnderecosSalvos(dynamic value) {
    enderecosSalvos.remove(value);
  }

  void removeAtIndexFromEnderecosSalvos(int index) {
    enderecosSalvos.removeAt(index);
  }

  void updateEnderecosSalvosAtIndex(
    int index,
    dynamic Function(dynamic) updateFn,
  ) {
    enderecosSalvos[index] = updateFn(_enderecosSalvos[index]);
  }

  void insertAtIndexInEnderecosSalvos(int index, dynamic value) {
    enderecosSalvos.insert(index, value);
  }

  /// App state cartoesSalvos (isolado estritamente por user_uid, apenas dados mascarados)
  late LoggableList<dynamic> _cartoesSalvos = LoggableList([]);
  List<dynamic> get cartoesSalvos =>
      _cartoesSalvos?..logger = () => debugLogAppState(this);

  dynamic _carimbarUsuarioNoMapa(dynamic item) {
    if (item is Map) {
      final m = Map<String, dynamic>.from(item);
      if (_usuarioEscopoUid.isNotEmpty) {
        m['user_uid'] = _usuarioEscopoUid;
      }
      return m;
    }
    return item;
  }

  set cartoesSalvos(List<dynamic> value) {
    if (value != null) {
      final sanitizados = value.map(_carimbarUsuarioNoMapa).toList();
      _cartoesSalvos = LoggableList(sanitizados);
      _persistirStringUsuario('cartoesSalvos', jsonEncode(sanitizados));
    }

    debugLogAppState(this);
  }

  void addToCartoesSalvos(dynamic value) {
    cartoesSalvos.add(_carimbarUsuarioNoMapa(value));
    _persistirStringUsuario('cartoesSalvos', jsonEncode(_cartoesSalvos));
  }

  void removeFromCartoesSalvos(dynamic value) {
    cartoesSalvos.remove(value);
    _persistirStringUsuario('cartoesSalvos', jsonEncode(_cartoesSalvos));
  }

  void removeAtIndexFromCartoesSalvos(int index) {
    cartoesSalvos.removeAt(index);
    _persistirStringUsuario('cartoesSalvos', jsonEncode(_cartoesSalvos));
  }

  void updateCartoesSalvosAtIndex(
    int index,
    dynamic Function(dynamic) updateFn,
  ) {
    cartoesSalvos[index] =
        _carimbarUsuarioNoMapa(updateFn(_cartoesSalvos[index]));
    _persistirStringUsuario('cartoesSalvos', jsonEncode(_cartoesSalvos));
  }

  void insertAtIndexInCartoesSalvos(int index, dynamic value) {
    cartoesSalvos.insert(index, _carimbarUsuarioNoMapa(value));
    _persistirStringUsuario('cartoesSalvos', jsonEncode(_cartoesSalvos));
  }

  /// Preferência persistida de forma de pagamento ('cartao', 'pix', 'entrega_cartao', 'entrega_dinheiro')
  String _formaPagamentoPadrao = '';
  String get formaPagamentoPadrao => _formaPagamentoPadrao;
  set formaPagamentoPadrao(String value) {
    _formaPagamentoPadrao = value;
    _persistirStringUsuario('formaPagamentoPadrao', value);
    notifyListeners();
  }

  String _cartaoPadraoId = '';
  String get cartaoPadraoId => _cartaoPadraoId;
  set cartaoPadraoId(String value) {
    _cartaoPadraoId = value;
    _persistirStringUsuario('cartaoPadraoId', value);
    notifyListeners();
  }

  void selecionarFormaPagamento(String modo, {String? cartaoId}) {
    _formaPagamentoPadrao = modo;
    _persistirStringUsuario('formaPagamentoPadrao', modo);
    if (cartaoId != null) {
      _cartaoPadraoId = cartaoId;
      _persistirStringUsuario('cartaoPadraoId', cartaoId);
    } else if (modo != 'cartao') {
      _cartaoPadraoId = '';
      _persistirStringUsuario('cartaoPadraoId', '');
    }
    notifyListeners();
  }

  /// App state usuarioId (inteiro do Xano persistido)
  int _usuarioId = 0;
  int get usuarioId => _usuarioId;
  set usuarioId(int value) {
    _usuarioId = value;
    _persistirInt('ff_usuarioId', value);
    notifyListeners();
    debugLogAppState(this);
  }

  /// Verifica se um nome é vazio ou placeholder genérico (nunca tratado como nome real)
  static bool ehNomePlaceholder(String? raw) {
    final limpo = (raw ?? '').trim().toLowerCase();
    return limpo.isEmpty ||
        limpo == 'null' ||
        limpo == 'cliente sabor mineiro' ||
        limpo == 'cliente sabor local';
  }

  /// Primeiro nome limpo com inicial maiúscula para saudação personalizada na Home
  String get primeiroNomeUsuario {
    final limpo = _usuarioNome.trim();
    if (ehNomePlaceholder(limpo)) return '';
    final partes =
        limpo.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '';
    final primeiro = partes.first;
    if (primeiro.length <= 1) return primeiro.toUpperCase();
    return '${primeiro[0].toUpperCase()}${primeiro.substring(1).toLowerCase()}';
  }

  /// Nome completo real (vazio se apenas placeholder)
  String get nomeCompletoReal {
    final limpo = _usuarioNome.trim();
    return ehNomePlaceholder(limpo) ? '' : limpo;
  }

  /// App state usuarioNome
  String _usuarioNome = '';
  String get usuarioNome => _usuarioNome;
  set usuarioNome(String value) {
    final limpo = value.trim();
    if (limpo.isEmpty) {
      _usuarioNome = '';
      _persistirString('ff_usuarioNome', '');
      _persistirStringUsuario('usuarioNome', '');
      notifyListeners();
      debugLogAppState(this);
      return;
    }
    if (ehNomePlaceholder(limpo)) {
      return;
    }
    _usuarioNome = limpo;
    _persistirString('ff_usuarioNome', limpo);
    _persistirStringUsuario('usuarioNome', limpo);
    notifyListeners();
    debugLogAppState(this);
  }

  /// App state usuarioTelefone
  String _usuarioTelefone = '';
  String get usuarioTelefone => _usuarioTelefone;
  set usuarioTelefone(String value) {
    _usuarioTelefone = value;
    _persistirString('ff_usuarioTelefone', value);
    _persistirStringUsuario('usuarioTelefone', value);
    notifyListeners();
    debugLogAppState(this);
  }

  /// App state usuarioEmail
  String _usuarioEmail = '';
  String get usuarioEmail => _usuarioEmail;
  set usuarioEmail(String value) {
    _usuarioEmail = value;
    _persistirString('ff_usuarioEmail', value);
    notifyListeners();
    debugLogAppState(this);
  }

  /// App state usuarioFotoUrl (aceita URL remota ou caminho local persistente)
  String _usuarioFotoUrl = '';
  String get usuarioFotoUrl => _usuarioFotoUrl;
  set usuarioFotoUrl(String value) {
    _usuarioFotoUrl = value;
    _persistirString('ff_usuarioFotoUrl', value);
    _persistirStringUsuario('usuarioFotoUrl', value);
    notifyListeners();
    debugLogAppState(this);
  }

  /// App state cuponsUtilizados (persistido por user_uid)
  late LoggableList<String> _cuponsUtilizados = LoggableList([]);
  List<String> get cuponsUtilizados =>
      _cuponsUtilizados?..logger = () => debugLogAppState(this);
  set cuponsUtilizados(List<String> value) {
    if (value != null) {
      _cuponsUtilizados = LoggableList(value);
      _persistirStringListUsuario(
        'cuponsUtilizados',
        List<String>.from(_cuponsUtilizados),
      );
    }

    debugLogAppState(this);
  }

  void addToCuponsUtilizados(String value) {
    cuponsUtilizados.add(value);
    _persistirStringListUsuario(
      'cuponsUtilizados',
      List<String>.from(_cuponsUtilizados),
    );
  }

  void removeFromCuponsUtilizados(String value) {
    cuponsUtilizados.remove(value);
    _persistirStringListUsuario(
      'cuponsUtilizados',
      List<String>.from(_cuponsUtilizados),
    );
  }

  void removeAtIndexFromCuponsUtilizados(int index) {
    cuponsUtilizados.removeAt(index);
    _persistirStringListUsuario(
      'cuponsUtilizados',
      List<String>.from(_cuponsUtilizados),
    );
  }

  void updateCuponsUtilizadosAtIndex(
    int index,
    String Function(String) updateFn,
  ) {
    cuponsUtilizados[index] = updateFn(_cuponsUtilizados[index]);
    _persistirStringListUsuario(
      'cuponsUtilizados',
      List<String>.from(_cuponsUtilizados),
    );
  }

  void insertAtIndexInCuponsUtilizados(int index, String value) {
    cuponsUtilizados.insert(index, value);
    _persistirStringListUsuario(
      'cuponsUtilizados',
      List<String>.from(_cuponsUtilizados),
    );
  }

  /// App state pedidosUsuario (isolado estritamente por user_uid)
  late LoggableList<dynamic> _pedidosUsuario = LoggableList([]);
  List<dynamic> get pedidosUsuario =>
      _pedidosUsuario?..logger = () => debugLogAppState(this);
  set pedidosUsuario(List<dynamic> value) {
    if (value != null) {
      final sanitizados = value.map(_carimbarUsuarioNoMapa).toList();
      _pedidosUsuario = LoggableList(sanitizados);
      _persistirStringUsuario('pedidosUsuario', jsonEncode(sanitizados));
    }

    debugLogAppState(this);
  }

  void addToPedidosUsuario(dynamic value) {
    pedidosUsuario.add(_carimbarUsuarioNoMapa(value));
    _persistirStringUsuario('pedidosUsuario', jsonEncode(_pedidosUsuario));
  }

  void removeFromPedidosUsuario(dynamic value) {
    pedidosUsuario.remove(value);
    _persistirStringUsuario('pedidosUsuario', jsonEncode(_pedidosUsuario));
  }

  void removeAtIndexFromPedidosUsuario(int index) {
    pedidosUsuario.removeAt(index);
    _persistirStringUsuario('pedidosUsuario', jsonEncode(_pedidosUsuario));
  }

  void updatePedidosUsuarioAtIndex(
    int index,
    dynamic Function(dynamic) updateFn,
  ) {
    pedidosUsuario[index] =
        _carimbarUsuarioNoMapa(updateFn(_pedidosUsuario[index]));
    _persistirStringUsuario('pedidosUsuario', jsonEncode(_pedidosUsuario));
  }

  void insertAtIndexInPedidosUsuario(int index, dynamic value) {
    pedidosUsuario.insert(index, _carimbarUsuarioNoMapa(value));
    _persistirStringUsuario('pedidosUsuario', jsonEncode(_pedidosUsuario));
  }

  /// App state favoritosIds (persistido por user_uid em SharedPreferences)
  late LoggableList<String> _favoritosIds = LoggableList([]);
  List<String> get favoritosIds =>
      _favoritosIds..logger = () => debugLogAppState(this);
  set favoritosIds(List<String> value) {
    _favoritosIds = LoggableList(
      value.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList(),
    );
    _persistirStringListUsuario(
      'favoritosIds',
      List<String>.from(_favoritosIds),
    );
    debugLogAppState(this);
  }

  Map<String, Map<String, dynamic>> _favoritosProdutos = {};

  List<Map<String, dynamic>> get favoritosProdutosList {
    final resultado = <Map<String, dynamic>>[];
    for (final id in _favoritosIds) {
      final prod = _favoritosProdutos[id];
      if (prod != null && prod.isNotEmpty) {
        resultado.add(Map<String, dynamic>.from(prod));
      }
    }
    return resultado;
  }

  bool isFavorito(String id) {
    final cleanId = id.trim();
    if (cleanId.isEmpty) return false;
    return _favoritosIds.contains(cleanId);
  }

  void toggleFavorito(String id, {Map<String, dynamic>? produto}) {
    final cleanId = id.trim();
    if (cleanId.isEmpty) return;
    final atual = List<String>.from(_favoritosIds);
    if (atual.contains(cleanId)) {
      atual.remove(cleanId);
      _favoritosProdutos.remove(cleanId);
    } else {
      atual.insert(0, cleanId);
      if (produto != null) {
        _favoritosProdutos[cleanId] = {
          'id': cleanId,
          'nome': produto['nome']?.toString() ?? 'Prato Sabor Local',
          'descricao': produto['descricao']?.toString() ?? '',
          'preco': produto['preco'] ?? 0.0,
          'categoria': produto['categoria']?.toString() ?? '',
          'url_imagem': produto['url_imagem']?.toString() ?? '',
        };
      }
    }
    _favoritosIds = LoggableList(atual);
    _persistirStringListUsuario('favoritosIds', atual);
    _persistirStringUsuario('favoritosProdutos', jsonEncode(_favoritosProdutos));
    notifyListeners();
    debugLogAppState(this);
  }

  void registrarSnapshotFavoritoSeExistir(Map<String, dynamic> produto) {
    final cleanId = (produto['id'] ?? '').toString().trim();
    if (cleanId.isEmpty || !_favoritosIds.contains(cleanId)) return;
    if (!_favoritosProdutos.containsKey(cleanId)) {
      _favoritosProdutos[cleanId] = {
        'id': cleanId,
        'nome': produto['nome']?.toString() ?? 'Prato Sabor Local',
        'descricao': produto['descricao']?.toString() ?? '',
        'preco': produto['preco'] ?? 0.0,
        'categoria': produto['categoria']?.toString() ?? '',
        'url_imagem': produto['url_imagem']?.toString() ?? '',
      };
      _persistirStringUsuario(
          'favoritosProdutos', jsonEncode(_favoritosProdutos));
    }
  }

  /// Preferências de notificação (persistidas em SharedPreferences)
  bool _notifStatusPedido = true;
  bool get notifStatusPedido => _notifStatusPedido;
  set notifStatusPedido(bool value) {
    _notifStatusPedido = value;
    _persistirBool('ff_notifStatusPedido', value);
    notifyListeners();
    debugLogAppState(this);
  }

  bool _notifAlertasEntrega = true;
  bool get notifAlertasEntrega => _notifAlertasEntrega;
  set notifAlertasEntrega(bool value) {
    _notifAlertasEntrega = value;
    _persistirBool('ff_notifAlertasEntrega', value);
    notifyListeners();
    debugLogAppState(this);
  }

  bool _notifOfertas = true;
  bool get notifOfertas => _notifOfertas;
  set notifOfertas(bool value) {
    _notifOfertas = value;
    _persistirBool('ff_notifOfertas', value);
    notifyListeners();
    debugLogAppState(this);
  }

  bool _vibracaoESons = true;
  bool get vibracaoESons => _vibracaoESons;
  set vibracaoESons(bool value) {
    _vibracaoESons = value;
    _persistirBool('ff_vibracaoESons', value);
    notifyListeners();
    debugLogAppState(this);
  }

  /// Cálculo real de distância, tempo e taxa de entrega (persistido em SharedPreferences)
  static const int kMetaFreteGratisCentavos = 5990;
  static const int kJanelaPedidoAtivoMinutos = 25;

  double _entregaDistanciaKm = 2.2;
  double get entregaDistanciaKm => _entregaDistanciaKm;

  String _entregaDistanciaTexto = '2,2 km';
  String get entregaDistanciaTexto => _entregaDistanciaTexto;

  int _entregaTempoMinutos = 27;
  int get entregaTempoMinutos => _entregaTempoMinutos;

  String _entregaFaixaTempo = '25–35 min';
  String get entregaFaixaTempo => _entregaFaixaTempo;

  double _entregaTaxaBase = 5.90;
  double get entregaTaxaBase => _entregaTaxaBase;
  int get entregaTaxaBaseCentavos => (_entregaTaxaBase * 100).round();

  bool _entregaForaDeArea = false;
  bool get entregaForaDeArea => _entregaForaDeArea;

  String _entregaEnderecoCalculado = '';
  String get entregaEnderecoCalculado => _entregaEnderecoCalculado;

  double? _entregaDestinoLat;
  double? get entregaDestinoLat => _entregaDestinoLat;

  double? _entregaDestinoLng;
  double? get entregaDestinoLng => _entregaDestinoLng;

  int _entregaDuracaoTrajetoBaseSegundos = 720;
  int get entregaDuracaoTrajetoBaseSegundos =>
      _entregaDuracaoTrajetoBaseSegundos;

  int _entregaDuracaoTrajetoTransitoSegundos = 720;
  int get entregaDuracaoTrajetoTransitoSegundos =>
      _entregaDuracaoTrajetoTransitoSegundos;

  bool _entregaTransitoIntenso = false;
  bool get entregaTransitoIntenso => _entregaTransitoIntenso;

  bool _entregaCalculando = false;
  bool get entregaCalculando => _entregaCalculando;

  String get entregaTaxaBaseFormatada =>
      'R\$ ${_entregaTaxaBase.toStringAsFixed(2).replaceAll('.', ',')}';

  int taxaEntregaCentavosParaSubtotal(int subtotalCentavos) {
    if (_entregaForaDeArea) return entregaTaxaBaseCentavos;
    if (subtotalCentavos >= kMetaFreteGratisCentavos) return 0;
    return entregaTaxaBaseCentavos;
  }

  void definirCalculandoEntrega(bool valor) {
    if (_entregaCalculando == valor) return;
    _entregaCalculando = valor;
    notifyListeners();
  }

  void atualizarCalculoEntrega({
    required double distanciaKm,
    required String distanciaTexto,
    required int tempoMinutos,
    required String faixaTempo,
    required double taxaBase,
    required bool foraDeArea,
    required String enderecoCalculado,
    double? destinoLat,
    double? destinoLng,
    int? duracaoTrajetoBaseSegundos,
    int? duracaoTrajetoTransitoSegundos,
    bool? transitoIntenso,
  }) {
    _entregaDistanciaKm = distanciaKm;
    _entregaDistanciaTexto = distanciaTexto;
    _entregaTempoMinutos = tempoMinutos;
    _entregaFaixaTempo = faixaTempo;
    _entregaTaxaBase = taxaBase;
    _entregaForaDeArea = foraDeArea;
    _entregaEnderecoCalculado = enderecoCalculado;
    if (destinoLat != null && destinoLng != null) {
      _entregaDestinoLat = destinoLat;
      _entregaDestinoLng = destinoLng;
      _persistirDouble('ff_entregaDestinoLat', destinoLat);
      _persistirDouble('ff_entregaDestinoLng', destinoLng);
    }
    if (duracaoTrajetoBaseSegundos != null && duracaoTrajetoBaseSegundos > 0) {
      _entregaDuracaoTrajetoBaseSegundos = duracaoTrajetoBaseSegundos;
      _persistirInt('ff_entregaDuracaoBaseSeg', duracaoTrajetoBaseSegundos);
    }
    if (duracaoTrajetoTransitoSegundos != null &&
        duracaoTrajetoTransitoSegundos > 0) {
      _entregaDuracaoTrajetoTransitoSegundos = duracaoTrajetoTransitoSegundos;
      _persistirInt(
          'ff_entregaDuracaoTransitoSeg', duracaoTrajetoTransitoSegundos);
    }
    if (transitoIntenso != null) {
      _entregaTransitoIntenso = transitoIntenso;
      _persistirBool('ff_entregaTransitoIntenso', transitoIntenso);
    }
    _entregaCalculando = false;

    _persistirDouble('ff_entregaDistanciaKm', distanciaKm);
    _persistirString('ff_entregaDistanciaTexto', distanciaTexto);
    _persistirInt('ff_entregaTempoMinutos', tempoMinutos);
    _persistirString('ff_entregaFaixaTempo', faixaTempo);
    _persistirDouble('ff_entregaTaxaBase', taxaBase);
    _persistirBool('ff_entregaForaDeArea', foraDeArea);
    _persistirString('ff_entregaEnderecoCalculado', enderecoCalculado);

    notifyListeners();
    debugLogAppState(this);
  }

  /// Helpers unificados de status e data/hora brasileira (dd/MM/yyyy HH:mm)
  static bool statusIndicaEntregue(String? rawStatus) {
    final s = (rawStatus ?? '').trim().toLowerCase();
    if (s.isEmpty) return false;
    if (s.contains('saiu para entrega') ||
        s.contains('em rota') ||
        s.contains('em andamento') ||
        s.contains('preparando') ||
        s.contains('em preparo') ||
        s.contains('confirmado') ||
        s.contains('a caminho')) {
      return false;
    }
    return s == 'entregue' ||
        s.contains('entregue') ||
        s.contains('conclu') ||
        s.contains('finaliz') ||
        s.contains('delivered');
  }

  static int parseDataHoraPedidoMs(dynamic raw) {
    if (raw == null) return 0;
    if (raw is DateTime) return raw.millisecondsSinceEpoch;
    if (raw is int) {
      if (raw <= 0) return 0;
      return raw < 100000000000 ? raw * 1000 : raw;
    }
    if (raw is num) {
      final v = raw.toInt();
      if (v <= 0) return 0;
      return v < 100000000000 ? v * 1000 : v;
    }
    final str = raw.toString().trim();
    if (str.isEmpty) return 0;
    final parsedInt = int.tryParse(str);
    if (parsedInt != null && parsedInt > 0) {
      return parsedInt < 100000000000 ? parsedInt * 1000 : parsedInt;
    }
    // Formato brasileiro: dd/MM/yyyy HH:mm(:ss) ou dd/MM/yyyy às HH:mm
    final matchBr = RegExp(
      r'^(\d{1,2})/(\d{1,2})/(\d{4})(?:[,\s]+(?:às\s+|as\s+)?(\d{1,2}):(\d{2})(?::(\d{2}))?)?',
      caseSensitive: false,
    ).firstMatch(str);
    if (matchBr != null) {
      final dia = int.tryParse(matchBr.group(1)!) ?? 1;
      final mes = int.tryParse(matchBr.group(2)!) ?? 1;
      final ano = int.tryParse(matchBr.group(3)!) ?? 2026;
      final hora = int.tryParse(matchBr.group(4) ?? '0') ?? 0;
      final min = int.tryParse(matchBr.group(5) ?? '0') ?? 0;
      final seg = int.tryParse(matchBr.group(6) ?? '0') ?? 0;
      return DateTime(ano, mes, dia, hora, min, seg).millisecondsSinceEpoch;
    }
    final dtIso = DateTime.tryParse(str);
    return dtIso?.millisecondsSinceEpoch ?? 0;
  }

  static String normalizarNumeroPedido(String? raw) {
    return (raw ?? '').trim().replaceAll('#', '').toLowerCase();
  }

  static String gerarCodigoEntrega4Digitos() {
    final n = 1000 + math.Random().nextInt(9000);
    return n.toString();
  }

  /// Usa os últimos 4 dígitos do telefone cadastrado do usuário quando disponível;
  /// caso contrário, gera um código fixo de 4 dígitos para o pedido.
  static String codigoEntrega4DigitosParaTelefone(String? telefone) {
    final digitos = (telefone ?? '').replaceAll(RegExp(r'\D'), '');
    if (digitos.length >= 4) {
      return digitos.substring(digitos.length - 4);
    }
    return gerarCodigoEntrega4Digitos();
  }

  String gerarCodigoEntregaDoUsuario() =>
      codigoEntrega4DigitosParaTelefone(_usuarioTelefone);

  /// Conta quantos pedidos foram efetivamente concluídos/entregues pelo usuário
  /// para alimentar a meta de Fidelidade (10 pedidos = 65% OFF).
  int qtdPedidosConcluidosFidelidade({String? uidAtual}) {
    final alvoUid = (uidAtual ?? _usuarioEscopoUid).trim();
    final idsConcluidos = <String>{};
    for (final p in _pedidosUsuario.whereType<Map>()) {
      final dono = (p['user_uid'] ?? '').toString().trim();
      if (alvoUid.isNotEmpty && dono.isNotEmpty && dono != alvoUid) continue;
      if (!statusIndicaEntregue(p['status']?.toString())) continue;
      final id = normalizarNumeroPedido(
        (p['numero'] ?? p['id'] ?? p['pedidoId'])?.toString(),
      );
      if (id.isNotEmpty) idsConcluidos.add(id);
    }
    return idsConcluidos.length;
  }

  /// Lista persistida de pedidos ativos em andamento (suporta múltiplos pedidos simultâneos)
  /// exibida no carrossel flutuante da Home, em Meus Pedidos e no Mapa de Rastreio.
  List<Map<String, dynamic>> _pedidosAtivos = [];
  List<Map<String, dynamic>> get pedidosAtivos => _pedidosAtivos
      .map((e) => Map<String, dynamic>.from(e))
      .toList(growable: false);

  /// Compatibilidade: retorna o pedido ativo mais recente (ou null se não houver nenhum).
  Map<String, dynamic>? get pedidoAtivo => _pedidosAtivos.isEmpty
      ? null
      : Map<String, dynamic>.from(_pedidosAtivos.first);

  Map<String, dynamic>? buscarPedidoAtivoPorId(String? pedidoId) {
    final alvo = normalizarNumeroPedido(pedidoId);
    if (alvo.isEmpty) return null;
    for (final p in _pedidosAtivos) {
      final idNorm = normalizarNumeroPedido((p['id'] ?? p['pedidoId'])?.toString());
      if (idNorm == alvo) return Map<String, dynamic>.from(p);
    }
    return null;
  }

  static Map<String, dynamic> _normalizarPedidoAtivoMapa(
    Map<String, dynamic> dados,
  ) {
    final mapa = Map<String, dynamic>.from(dados);
    final rawId = (mapa['id'] ?? mapa['pedidoId'] ?? mapa['numero'] ?? '')
        .toString()
        .trim();
    final idFmt = rawId.isEmpty
        ? ''
        : (rawId.startsWith('#') ? rawId : '#$rawId');
    final tsMs = parseDataHoraPedidoMs(
      mapa['timestamp'] ?? mapa['timestampInicio'] ?? mapa['created_at'],
    );
    final tsFinal = tsMs > 0 ? tsMs : DateTime.now().millisecondsSinceEpoch;
    final valorNum = double.tryParse(
          (mapa['valorTotal'] ?? mapa['total'] ?? '0').toString(),
        ) ??
        0.0;
    final codRaw =
        (mapa['codigoEntrega'] ?? mapa['codigo_entrega'] ?? '').toString().trim();
    final codFinal =
        codRaw.length == 4 ? codRaw : gerarCodigoEntrega4Digitos();
    final qtdRaw = mapa['qtdItens'] ?? mapa['qtd_itens'];
    final qtdItens = (qtdRaw is num && qtdRaw > 0) ? qtdRaw.toInt() : 1;
    final confirmSeg =
        (mapa['confirmacaoSegundos'] is num && (mapa['confirmacaoSegundos'] as num) > 0)
            ? (mapa['confirmacaoSegundos'] as num).toInt()
            : 20;
    final prepSeg =
        (mapa['preparoSegundos'] is num && (mapa['preparoSegundos'] as num) > 0)
            ? (mapa['preparoSegundos'] as num).toInt()
            : (6 + math.max(0, qtdItens - 1) * 2) * 60;
    final distKm = (mapa['distanciaKm'] is num && (mapa['distanciaKm'] as num) > 0)
        ? (mapa['distanciaKm'] as num).toDouble()
        : 2.2;
    final baseTrajSeg = (mapa['duracaoBaseTrajetoSegundos'] is num &&
            (mapa['duracaoBaseTrajetoSegundos'] as num) > 0)
        ? (mapa['duracaoBaseTrajetoSegundos'] as num).toInt()
        : math.max(300, ((distKm / 22.0) * 3600).round());
    final transTrajSeg = (mapa['duracaoTransitoTrajetoSegundos'] is num &&
            (mapa['duracaoTransitoTrajetoSegundos'] as num) > 0)
        ? (mapa['duracaoTransitoTrajetoSegundos'] as num).toInt()
        : baseTrajSeg;
    final durTotalSeg = (mapa['duracaoSegundos'] is num &&
            (mapa['duracaoSegundos'] as num) > 0)
        ? (mapa['duracaoSegundos'] as num).toInt()
        : (confirmSeg + prepSeg + transTrajSeg);

    mapa['id'] = idFmt;
    mapa['pedidoId'] = idFmt;
    mapa['codigoEntrega'] = codFinal;
    mapa['timestamp'] = tsFinal;
    mapa['timestampInicio'] = tsFinal;
    mapa['status'] = (mapa['status']?.toString().trim().isNotEmpty == true)
        ? mapa['status'].toString().trim()
        : 'Confirmado';
    mapa['itensResumo'] =
        (mapa['itensResumo'] ?? mapa['resumo_itens'] ?? '').toString().trim();
    mapa['valorTotal'] = valorNum;
    mapa['total'] = valorNum;
    mapa['distanciaKm'] = distKm;
    mapa['qtdItens'] = qtdItens;
    mapa['confirmacaoSegundos'] = confirmSeg;
    mapa['preparoSegundos'] = prepSeg;
    mapa['duracaoBaseTrajetoSegundos'] = baseTrajSeg;
    mapa['duracaoTransitoTrajetoSegundos'] = transTrajSeg;
    mapa['duracaoSegundos'] = durTotalSeg;
    mapa['tempoEstimadoMinutos'] = (mapa['tempoEstimadoMinutos'] is num &&
            (mapa['tempoEstimadoMinutos'] as num) > 0)
        ? (mapa['tempoEstimadoMinutos'] as num).toInt()
        : (durTotalSeg / 60.0).ceil();
    mapa['enderecoEntrega'] =
        (mapa['enderecoEntrega'] ?? mapa['endereco'] ?? '').toString().trim();
    mapa['metodoPagamento'] =
        (mapa['metodoPagamento'] ?? mapa['forma_pagamento'] ?? '')
            .toString()
            .trim();
    mapa['progressoRota'] = (mapa['progressoRota'] is num)
        ? (mapa['progressoRota'] as num).toDouble().clamp(0.0, 1.0)
        : 0.0;
    return mapa;
  }

  String get pedidoAtivoId =>
      (_pedidosAtivos.isEmpty ? '' : (_pedidosAtivos.first['id'] ?? ''))
          .toString()
          .trim();

  int get pedidoAtivoTimestamp => _pedidosAtivos.isEmpty
      ? 0
      : parseDataHoraPedidoMs(
          _pedidosAtivos.first['timestamp'] ??
              _pedidosAtivos.first['timestampInicio'],
        );

  String get pedidoAtivoStatus =>
      (_pedidosAtivos.isEmpty ? '' : (_pedidosAtivos.first['status'] ?? ''))
          .toString()
          .trim();

  String get pedidoAtivoItensResumo => (_pedidosAtivos.isEmpty
          ? ''
          : (_pedidosAtivos.first['itensResumo'] ?? ''))
      .toString()
      .trim();

  double get pedidoAtivoValor => _pedidosAtivos.isEmpty
      ? 0.0
      : (double.tryParse((_pedidosAtivos.first['valorTotal'] ??
                  _pedidosAtivos.first['total'] ??
                  '0')
              .toString()) ??
          0.0);

  String get pedidoAtivoCodigoEntrega {
    if (_pedidosAtivos.isEmpty) return '';
    final cod =
        (_pedidosAtivos.first['codigoEntrega'] ?? '').toString().trim();
    return cod.length == 4 ? cod : '';
  }

  double get pedidoAtivoDistanciaKm {
    if (_pedidosAtivos.isEmpty) return _entregaDistanciaKm;
    final v = _pedidosAtivos.first['distanciaKm'];
    if (v is num && v > 0) return v.toDouble();
    return _entregaDistanciaKm;
  }

  int get pedidoAtivoQtdItens {
    if (_pedidosAtivos.isEmpty) return 1;
    final q = _pedidosAtivos.first['qtdItens'];
    if (q is num && q > 0) return q.toInt();
    return 1;
  }

  int get pedidoAtivoConfirmacaoSegundos {
    if (_pedidosAtivos.isEmpty) return 20;
    final c = _pedidosAtivos.first['confirmacaoSegundos'];
    if (c is num && c > 0) return c.toInt();
    return 20;
  }

  int get pedidoAtivoPreparoSegundos {
    if (_pedidosAtivos.isEmpty) return 6 * 60;
    final p = _pedidosAtivos.first['preparoSegundos'];
    if (p is num && p > 0) return p.toInt();
    final qtd = math.max(1, pedidoAtivoQtdItens);
    return (6 + (qtd - 1) * 2) * 60;
  }

  int get pedidoAtivoDuracaoBaseTrajetoSegundos {
    if (_pedidosAtivos.isEmpty) return _entregaDuracaoTrajetoBaseSegundos;
    final d = _pedidosAtivos.first['duracaoBaseTrajetoSegundos'];
    if (d is num && d > 0) return d.toInt();
    return _entregaDuracaoTrajetoBaseSegundos > 0
        ? _entregaDuracaoTrajetoBaseSegundos
        : math.max(300, ((pedidoAtivoDistanciaKm / 22.0) * 3600).round());
  }

  int get pedidoAtivoDuracaoTransitoTrajetoSegundos {
    if (_pedidosAtivos.isEmpty) return _entregaDuracaoTrajetoTransitoSegundos;
    final d = _pedidosAtivos.first['duracaoTransitoTrajetoSegundos'];
    if (d is num && d > 0) return d.toInt();
    if (_entregaDuracaoTrajetoTransitoSegundos > 0) {
      return _entregaDuracaoTrajetoTransitoSegundos;
    }
    return pedidoAtivoDuracaoBaseTrajetoSegundos;
  }

  int get pedidoAtivoDuracaoSegundos {
    if (_pedidosAtivos.isEmpty) {
      return 20 + (6 * 60) + _entregaDuracaoTrajetoTransitoSegundos;
    }
    final d = _pedidosAtivos.first['duracaoSegundos'];
    if (d is num && d > 0) return d.toInt();
    return pedidoAtivoConfirmacaoSegundos +
        pedidoAtivoPreparoSegundos +
        pedidoAtivoDuracaoTransitoTrajetoSegundos;
  }

  bool get pedidoAtivoTransitoIntenso {
    if (_pedidosAtivos.isEmpty) return _entregaTransitoIntenso;
    if (_pedidosAtivos.first['transitoIntenso'] == true) return true;
    final base = pedidoAtivoDuracaoBaseTrajetoSegundos;
    final trans = pedidoAtivoDuracaoTransitoTrajetoSegundos;
    return base > 0 && trans > (base * 1.15);
  }

  double _pedidoAtivoProgressoRota = 0.0;
  double get pedidoAtivoProgressoRota => _pedidoAtivoProgressoRota;

  /// Calcula em tempo real (100% sincronizado com `OrderTrackingTimeline`)
  /// a etapa exata, textos e progresso do motoboy a partir do `createdAt`.
  PedidoAtivoCronometro calcularCronometroDoMapa(
    Map<String, dynamic> pedido, {
    DateTime? agora,
  }) {
    final now = agora ?? DateTime.now();
    final tsParsed = parseDataHoraPedidoMs(
      pedido['timestamp'] ?? pedido['timestampInicio'] ?? pedido['created_at'],
    );
    final tsMs = tsParsed > 0 ? tsParsed : now.millisecondsSinceEpoch;
    final createdAt = DateTime.fromMillisecondsSinceEpoch(tsMs);

    final distKm =
        (pedido['distanciaKm'] is num && (pedido['distanciaKm'] as num) > 0)
            ? (pedido['distanciaKm'] as num).toDouble()
            : _entregaDistanciaKm;

    final bool entregue = statusIndicaEntregue(pedido['status']?.toString());
    final codEntrega =
        (pedido['codigoEntrega'] ?? pedido['codigo_entrega'] ?? '')
            .toString()
            .trim();

    final timeline = OrderTrackingTimeline.evaluate(
      createdAt: createdAt,
      isDelivered: entregue,
      codigoEntrega: codEntrega,
      now: now,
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
      distanciaKm: distKm,
    );
  }

  PedidoAtivoCronometro? calcularCronometroParaPedido(
    String? pedidoId, {
    DateTime? agora,
  }) {
    final encontrado = buscarPedidoAtivoPorId(pedidoId);
    if (encontrado == null) return null;
    return calcularCronometroDoMapa(encontrado, agora: agora);
  }

  PedidoAtivoCronometro? calcularCronometroPedidoAtivo({
    String? pedidoId,
    DateTime? agora,
  }) {
    if (pedidoId != null && pedidoId.trim().isNotEmpty) {
      return calcularCronometroParaPedido(pedidoId, agora: agora);
    }
    if (_pedidosAtivos.isEmpty) return null;
    return calcularCronometroDoMapa(_pedidosAtivos.first, agora: agora);
  }

  bool isPedidoEmAndamento({
    String? pedidoId,
    int? createdAtMs,
    String? dataHora,
    String? status,
    bool? isEntregueParam,
    bool? isPedidoAtivoParam,
  }) {
    final normId = normalizarNumeroPedido(pedidoId);

    // 1. Se existe um pedido específico na lista ativa, ele está em andamento (salvo se entregue)
    if (normId.isNotEmpty) {
      final ativo = buscarPedidoAtivoPorId(normId);
      if (ativo != null) {
        return !statusIndicaEntregue(ativo['status']?.toString());
      }
      // Se já está registrado como entregue em pedidosUsuario, nunca volta a ficar ativo
      for (final raw in _pedidosUsuario.whereType<Map>()) {
        final n = normalizarNumeroPedido((raw['numero'] ?? raw['id'])?.toString());
        if (n == normId) {
          if (statusIndicaEntregue(raw['status']?.toString())) {
            return false;
          }
        }
      }
    }

    if (isEntregueParam == true) return false;
    if (statusIndicaEntregue(status)) return false;
    if (isPedidoAtivoParam == true) return true;
    if (isEntregueParam == false) return true;

    return false;
  }

  void adicionarPedidoAtivo(Map<String, dynamic> dados) {
    final mapa = _normalizarPedidoAtivoMapa(dados);
    if (_usuarioEscopoUid.isNotEmpty) {
      mapa['user_uid'] = _usuarioEscopoUid;
    }
    final normId = normalizarNumeroPedido(mapa['id']?.toString());
    if (normId.isEmpty) return;

    final novaLista = _pedidosAtivos
        .where((e) =>
            normalizarNumeroPedido((e['id'] ?? e['pedidoId'])?.toString()) !=
            normId)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    novaLista.insert(0, mapa);
    _pedidosAtivos = novaLista;
    _pedidoAtivoProgressoRota =
        (mapa['progressoRota'] is num) ? (mapa['progressoRota'] as num).toDouble() : 0.0;
    _persistirStringUsuario('pedidosAtivos', jsonEncode(_pedidosAtivos));
    notifyListeners();
    debugLogAppState(this);
  }

  /// Compatibilidade: adiciona o novo pedido à lista de pedidos ativos sem apagar os anteriores.
  void definirPedidoAtivo(Map<String, dynamic> dados) {
    adicionarPedidoAtivo(dados);
  }

  void removerPedidoAtivo(String pedidoId) {
    final alvo = normalizarNumeroPedido(pedidoId);
    if (alvo.isEmpty) return;
    final antes = _pedidosAtivos.length;
    _pedidosAtivos = _pedidosAtivos
        .where((e) =>
            normalizarNumeroPedido((e['id'] ?? e['pedidoId'])?.toString()) !=
            alvo)
        .toList();
    if (_pedidosAtivos.length != antes) {
      _persistirStringUsuario('pedidosAtivos', jsonEncode(_pedidosAtivos));
      notifyListeners();
      debugLogAppState(this);
    }
  }

  void atualizarMetricasTransitoPedidoAtivo({
    required double distanciaKm,
    required int duracaoBaseSegundos,
    required int duracaoTransitoSegundos,
    String? pedidoIdAlvo,
  }) {
    if (_pedidosAtivos.isEmpty) return;
    final alvo = normalizarNumeroPedido(pedidoIdAlvo);
    final idx = alvo.isNotEmpty
        ? _pedidosAtivos.indexWhere((e) =>
            normalizarNumeroPedido((e['id'] ?? e['pedidoId'])?.toString()) ==
            alvo)
        : 0;
    if (idx < 0 || idx >= _pedidosAtivos.length) return;

    final atual = Map<String, dynamic>.from(_pedidosAtivos[idx]);
    final confirmSeg = (atual['confirmacaoSegundos'] is num &&
            (atual['confirmacaoSegundos'] as num) > 0)
        ? (atual['confirmacaoSegundos'] as num).toInt()
        : 20;
    final prepSeg = (atual['preparoSegundos'] is num &&
            (atual['preparoSegundos'] as num) > 0)
        ? (atual['preparoSegundos'] as num).toInt()
        : 6 * 60;
    final tsMs = parseDataHoraPedidoMs(
      atual['timestamp'] ?? atual['timestampInicio'],
    );
    final baseSeg = math.max(180, duracaoBaseSegundos);
    final transSeg = math.max(180, duracaoTransitoSegundos);
    final intenso = transSeg > (baseSeg * 1.15);
    final totalSeg = confirmSeg + prepSeg + transSeg;
    final totalMin = math.max(10, (totalSeg / 60.0).ceil());
    final chegada = DateTime.fromMillisecondsSinceEpoch(
      (tsMs > 0 ? tsMs : DateTime.now().millisecondsSinceEpoch) +
          (totalSeg * 1000),
    );
    final hhmm =
        '${chegada.hour.toString().padLeft(2, '0')}:${chegada.minute.toString().padLeft(2, '0')}';

    atual['distanciaKm'] = double.parse(distanciaKm.toStringAsFixed(1));
    atual['duracaoBaseTrajetoSegundos'] = baseSeg;
    atual['duracaoTransitoTrajetoSegundos'] = transSeg;
    atual['duracaoSegundos'] = totalSeg;
    atual['tempoEstimadoMinutos'] = totalMin;
    atual['horarioPrevisto'] = hhmm;
    atual['transitoIntenso'] = intenso;
    _pedidosAtivos[idx] = atual;

    _persistirStringUsuario('pedidosAtivos', jsonEncode(_pedidosAtivos));
    notifyListeners();
  }

  bool confirmarEntregaComCodigo(
    String codigoInformado, {
    String? pedidoId,
  }) {
    final normId = normalizarNumeroPedido(pedidoId);
    final Map<String, dynamic>? alvo = normId.isNotEmpty
        ? buscarPedidoAtivoPorId(normId)
        : (_pedidosAtivos.isNotEmpty ? _pedidosAtivos.first : null);

    String esperado = '';
    String idEfetivo = normId;
    if (alvo != null) {
      esperado = (alvo['codigoEntrega'] ?? '').toString().trim();
      idEfetivo = normalizarNumeroPedido((alvo['id'] ?? alvo['pedidoId'])?.toString());
    } else if (normId.isNotEmpty) {
      for (final raw in _pedidosUsuario.whereType<Map>()) {
        final n = normalizarNumeroPedido((raw['numero'] ?? raw['id'])?.toString());
        if (n == normId) {
          esperado = (raw['codigo_entrega'] ?? raw['codigoEntrega'] ?? '')
              .toString()
              .trim();
          break;
        }
      }
    }

    final limpo = codigoInformado.replaceAll(RegExp(r'\D'), '').trim();
    if (esperado.length == 4 && limpo != esperado) {
      return false;
    }

    atualizarStatusPedidoAtivo('Entregue', pedidoId: idEfetivo);
    return true;
  }

  void atualizarProgressoRotaPedidoAtivo(
    double progresso, {
    String? novoStatus,
    String? pedidoId,
  }) {
    if (_pedidosAtivos.isEmpty) return;
    final alvo = normalizarNumeroPedido(pedidoId);
    final idx = alvo.isNotEmpty
        ? _pedidosAtivos.indexWhere((e) =>
            normalizarNumeroPedido((e['id'] ?? e['pedidoId'])?.toString()) ==
            alvo)
        : 0;
    if (idx < 0 || idx >= _pedidosAtivos.length) return;

    final p = progresso.clamp(0.0, 1.0);
    final item = _pedidosAtivos[idx];
    final mudouStatus = novoStatus != null &&
        novoStatus.trim().isNotEmpty &&
        item['status']?.toString() != novoStatus.trim();
    if ((p - _pedidoAtivoProgressoRota).abs() < 0.02 && !mudouStatus) {
      return;
    }
    _pedidoAtivoProgressoRota = p;
    if (mudouStatus) {
      _pedidosAtivos[idx] = {
        ...item,
        'status': novoStatus.trim(),
        'progressoRota': p,
      };
      _persistirStringUsuario('pedidosAtivos', jsonEncode(_pedidosAtivos));
    }
    notifyListeners();
  }

  void marcarPedidoComoEntregue({String? pedidoId}) {
    atualizarStatusPedidoAtivo('Entregue', pedidoId: pedidoId);
  }

  void atualizarStatusPedidoAtivo(
    String novoStatus, {
    String? pedidoId,
    String? horarioPrevisto,
    int? tempoEstimadoMinutos,
  }) {
    final alvoNorm = normalizarNumeroPedido(
      (pedidoId != null && pedidoId.trim().isNotEmpty)
          ? pedidoId
          : pedidoAtivoId,
    );
    if (alvoNorm.isEmpty) return;

    final ehEntregue = statusIndicaEntregue(novoStatus);
    Map<String, dynamic>? snapAtivo;
    for (final e in _pedidosAtivos) {
      final idE = normalizarNumeroPedido((e['id'] ?? e['pedidoId'])?.toString());
      if (idE == alvoNorm) {
        snapAtivo = Map<String, dynamic>.from(e);
        break;
      }
    }

    if (ehEntregue) {
      _pedidosAtivos = _pedidosAtivos
          .where((e) =>
              normalizarNumeroPedido((e['id'] ?? e['pedidoId'])?.toString()) !=
              alvoNorm)
          .toList();
      _pedidoAtivoProgressoRota = 1.0;
    } else {
      final idx = _pedidosAtivos.indexWhere((e) =>
          normalizarNumeroPedido((e['id'] ?? e['pedidoId'])?.toString()) ==
          alvoNorm);
      if (idx >= 0) {
        final atualizado = Map<String, dynamic>.from(_pedidosAtivos[idx]);
        atualizado['status'] = novoStatus;
        if (horarioPrevisto != null && horarioPrevisto.trim().isNotEmpty) {
          atualizado['horarioPrevisto'] = horarioPrevisto.trim();
        }
        if (tempoEstimadoMinutos != null && tempoEstimadoMinutos > 0) {
          atualizado['tempoEstimadoMinutos'] = tempoEstimadoMinutos;
        }
        _pedidosAtivos[idx] = atualizado;
      }
    }
    _persistirStringUsuario('pedidosAtivos', jsonEncode(_pedidosAtivos));

    // Sincroniza status também no histórico local pedidosUsuario
    bool encontrouNoHistorico = false;
    final lista = _pedidosUsuario.whereType<Map>().map((e) {
      final m = Map<String, dynamic>.from(e);
      final nNum = normalizarNumeroPedido(m['numero']?.toString());
      final nId = normalizarNumeroPedido(m['id']?.toString());
      final nPed = normalizarNumeroPedido(m['pedidoId']?.toString());
      if (nNum == alvoNorm || nId == alvoNorm || nPed == alvoNorm) {
        encontrouNoHistorico = true;
        m['status'] = novoStatus;
        if (ehEntregue) {
          m['entregue_em'] = DateTime.now().millisecondsSinceEpoch;
        }
      }
      return m;
    }).toList();

    if (!encontrouNoHistorico && ehEntregue) {
      final numFmt = (pedidoId != null && pedidoId.trim().isNotEmpty)
          ? (pedidoId.trim().startsWith('#')
              ? pedidoId.trim()
              : '#${pedidoId.trim()}')
          : (snapAtivo?['id']?.toString().trim().isNotEmpty == true
              ? snapAtivo!['id'].toString().trim()
              : '#$alvoNorm');
      final agora = DateTime.now();
      lista.insert(0, {
        'id': (snapAtivo?['xano_order_id'] ?? numFmt).toString(),
        'numero': numFmt,
        if (_usuarioEscopoUid.isNotEmpty) 'user_uid': _usuarioEscopoUid,
        'status': 'Entregue',
        'entregue_em': agora.millisecondsSinceEpoch,
        'created_at':
            snapAtivo?['timestamp'] ?? agora.millisecondsSinceEpoch,
        'data_formatada': (snapAtivo?['dataHora']?.toString().trim().isNotEmpty ==
                true)
            ? snapAtivo!['dataHora'].toString().trim()
            : dateTimeFormat('dd/MM/yyyy HH:mm', agora),
        'resumo_itens': (snapAtivo?['itensResumo'] ?? '').toString(),
        'total': snapAtivo?['valorTotal'] ?? snapAtivo?['total'] ?? 0.0,
        'forma_pagamento': (snapAtivo?['metodoPagamento'] ?? '').toString(),
        'endereco': (snapAtivo?['enderecoEntrega'] ?? '').toString(),
        if ((snapAtivo?['codigoEntrega']?.toString().trim().isNotEmpty == true))
          'codigo_entrega': snapAtivo!['codigoEntrega'].toString().trim(),
      });
      encontrouNoHistorico = true;
    }

    if (encontrouNoHistorico) {
      _pedidosUsuario = LoggableList(lista);
      _persistirStringUsuario('pedidosUsuario', jsonEncode(lista));
    }

    notifyListeners();
    debugLogAppState(this);
  }

  void limparPedidoAtivo({String? pedidoId}) {
    if (pedidoId != null && pedidoId.trim().isNotEmpty) {
      removerPedidoAtivo(pedidoId);
      return;
    }
    if (_pedidosAtivos.isEmpty) return;
    _pedidosAtivos = [];
    _pedidoAtivoProgressoRota = 0.0;
    _persistirStringUsuario('pedidosAtivos', '[]');
    notifyListeners();
    debugLogAppState(this);
  }

  /// Flag persistida por usuário indicando se a conta já concluiu pelo menos 1 pedido
  bool _jaFezPrimeiraCompra = false;
  bool get jaFezPrimeiraCompra =>
      _jaFezPrimeiraCompra || _pedidosUsuario.isNotEmpty;
  set jaFezPrimeiraCompra(bool value) {
    if (_jaFezPrimeiraCompra == value &&
        (!value || _cupomCodigo.trim().toUpperCase() != 'BEMVINDO50')) {
      return;
    }
    _jaFezPrimeiraCompra = value;
    _persistirBoolUsuario('jaFezPrimeiraCompra', value);
    if (value && _cupomCodigo.trim().toUpperCase() == 'BEMVINDO50') {
      _cupomCodigo = '';
      _cupomPercentual = 0.0;
    }
    notifyListeners();
    debugLogAppState(this);
  }

  bool get podeUsarBemVindo50 =>
      !jaFezPrimeiraCompra &&
      !_cuponsUtilizados
          .map((c) => c.trim().toUpperCase())
          .contains('BEMVINDO50');

  Map<String, DebugDataField> toDebugSerializableMap() => {
        'carrinhoItens': debugSerializeParam(
          carrinhoItens,
          ParamType.JSON,
          isList: true,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CiMKGQoNY2FycmluaG9JdGVucxIIaG5lNDZwemJyBBICCAl6AFoNY2FycmluaG9JdGVucw==',
          name: 'dynamic',
          nullable: false,
        ),
        'cupomCodigo': debugSerializeParam(
          cupomCodigo,
          ParamType.String,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CjQKFwoLY3Vwb21Db2RpZ28SCDV4amlwYmtlcgIIA3oVQXBwIHN0YXRlIGN1cG9tQ29kaWdvWgtjdXBvbUNvZGlnbw==',
          name: 'String',
          nullable: false,
        ),
        'cupomPercentual': debugSerializeParam(
          cupomPercentual,
          ParamType.double,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CjwKGwoPY3Vwb21QZXJjZW50dWFsEgh5cHQxcjJxZ3ICCAJ6GUFwcCBzdGF0ZSBjdXBvbVBlcmNlbnR1YWxaD2N1cG9tUGVyY2VudHVhbA==',
          name: 'double',
          nullable: false,
        ),
        'enderecosSalvos': debugSerializeParam(
          enderecosSalvos,
          ParamType.JSON,
          isList: true,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=Cj4KGwoPZW5kZXJlY29zU2Fsdm9zEghkeWJncjltYXIEEgIICXoZQXBwIHN0YXRlIGVuZGVyZWNvc1NhbHZvc1oPZW5kZXJlY29zU2Fsdm9z',
          name: 'dynamic',
          nullable: false,
        ),
        'cartoesSalvos': debugSerializeParam(
          cartoesSalvos,
          ParamType.JSON,
          isList: true,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CjoKGQoNY2FydG9lc1NhbHZvcxIIMzd1a254NDlyBBICCAl6F0FwcCBzdGF0ZSBjYXJ0b2VzU2Fsdm9zWg1jYXJ0b2VzU2Fsdm9z',
          name: 'dynamic',
          nullable: false,
        ),
        'usuarioNome': debugSerializeParam(
          usuarioNome,
          ParamType.String,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CjQKFwoLdXN1YXJpb05vbWUSCGRlNGJ0YXlmcgIIA3oVQXBwIHN0YXRlIHVzdWFyaW9Ob21lWgt1c3VhcmlvTm9tZQ==',
          name: 'String',
          nullable: false,
        ),
        'usuarioTelefone': debugSerializeParam(
          usuarioTelefone,
          ParamType.String,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CjwKGwoPdXN1YXJpb1RlbGVmb25lEghyNmcxa3d4bHICCAN6GUFwcCBzdGF0ZSB1c3VhcmlvVGVsZWZvbmVaD3VzdWFyaW9UZWxlZm9uZQ==',
          name: 'String',
          nullable: false,
        ),
        'usuarioEmail': debugSerializeParam(
          usuarioEmail,
          ParamType.String,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CjYKGAoMdXN1YXJpb0VtYWlsEgh5NjRnanY0dHICCAN6FkFwcCBzdGF0ZSB1c3VhcmlvRW1haWxaDHVzdWFyaW9FbWFpbA==',
          name: 'String',
          nullable: false,
        ),
        'cuponsUtilizados': debugSerializeParam(
          cuponsUtilizados,
          ParamType.String,
          isList: true,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CkAKHAoQY3Vwb25zVXRpbGl6YWRvcxIIaGFzZnZjaHJyBBICCAN6GkFwcCBzdGF0ZSBjdXBvbnNVdGlsaXphZG9zWhBjdXBvbnNVdGlsaXphZG9z',
          name: 'String',
          nullable: false,
        ),
        'pedidosUsuario': debugSerializeParam(
          pedidosUsuario,
          ParamType.JSON,
          isList: true,
          link:
              'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=appValues&appValuesTab=state',
          searchReference:
              'reference=CjwKGgoOcGVkaWRvc1VzdWFyaW8SCGlqcmZodHlzcgQSAggJehhBcHAgc3RhdGUgcGVkaWRvc1VzdWFyaW9aDnBlZGlkb3NVc3Vhcmlv',
          name: 'dynamic',
          nullable: false,
        )
      };
}

/// Snapshot imutável do cronômetro real do pedido ativo (sincronizado entre Home, Meus Pedidos e Mapa).
class PedidoAtivoCronometro {
  const PedidoAtivoCronometro({
    required this.etapa,
    required this.entregue,
    required this.aguardandoCodigo,
    required this.progressoRota,
    required this.segundosDecorridos,
    required this.segundosRestantes,
    required this.minutosRestantes,
    required this.duracaoTotalSegundos,
    required this.previsaoHoraTexto,
    required this.faixaPrevisaoTexto,
    required this.tituloStatus,
    required this.descricaoStatus,
    required this.transitoIntenso,
    required this.atrasado,
    required this.codigoEntrega,
    required this.distanciaKm,
    this.avisoDemora,
  });

  final int etapa;
  final bool entregue;
  final bool aguardandoCodigo;
  final double progressoRota;
  final int segundosDecorridos;
  final int segundosRestantes;
  final int minutosRestantes;
  final int duracaoTotalSegundos;
  final String previsaoHoraTexto;
  final String faixaPrevisaoTexto;
  final String tituloStatus;
  final String descricaoStatus;
  final bool transitoIntenso;
  final bool atrasado;
  final String codigoEntrega;
  final double distanciaKm;
  final String? avisoDemora;
}
