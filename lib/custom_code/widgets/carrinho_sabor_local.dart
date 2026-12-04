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
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/services/entrega_calculator.dart';
import '/services/order_notification_service.dart';
import '/services/perfil_usuario_service.dart';

class CarrinhoSaborLocal extends StatefulWidget {
  const CarrinhoSaborLocal({
    super.key,
    this.width,
    this.height,
    this.modo,
    this.produto,
  });

  final double? width;
  final double? height;
  final String? modo;
  final dynamic? produto;

  @override
  State<CarrinhoSaborLocal> createState() => _CarrinhoSaborLocalState();
}

class _CarrinhoSaborLocalState extends State<CarrinhoSaborLocal> {
  static const Color verde = Color(0xFF1B3B1A);
  static const Color verdeSucesso = Color(0xFF1F7A3A);
  static const Color terracota = Color(0xFF8B3E1D);
  static const Color dourado = Color(0xFFE89B25);
  static const int _metaFreteGratisCentavos = 5990;

  static const String _produtosApiUrl =
      'https://x8ki-letl-twmt.n7.xano.io/api:H0N82CTu/produto';
  static List<Map<String, dynamic>> _produtosApiCache = [];

  static const List<Map<String, dynamic>> _sugestoesCrossSell = [
    {
      'id': 'beb_suco_laranja_500',
      'nome': 'Suco de Laranja 500ml',
      'precoCentavos': 1190,
      'url_imagem': '',
      'icone': 'drink',
    },
    {
      'id': 'beb_guarana_lata',
      'nome': 'Guaraná Lata 350ml',
      'precoCentavos': 690,
      'url_imagem': '',
      'icone': 'drink',
    },
    {
      'id': 'sob_romeu_julieta',
      'nome': 'Romeu & Julieta',
      'precoCentavos': 1690,
      'url_imagem': '',
      'icone': 'cake',
    },
    {
      'id': 'sob_doce_leite_tacho',
      'nome': 'Doce de Leite c/ Queijo',
      'precoCentavos': 1590,
      'url_imagem': '',
      'icone': 'cake',
    },
    {
      'id': 'por_pao_queijo_recheado',
      'nome': 'Pão de Queijo (8 un.)',
      'precoCentavos': 1990,
      'url_imagem':
          'https://i.ibb.co/bR2WjrCv/Gemini-Generated-Image-tsl90utsl90utsl9.jpg',
      'icone': 'food',
    },
  ];

  bool _buscandoProdutosApi = false;

  @override
  void initState() {
    super.initState();
    final m = widget.modo?.trim() ?? '';
    if (m.isEmpty || m == 'carrinho') {
      _carregarProdutosCrossSell();
    }
  }

  Future<void> _carregarProdutosCrossSell() async {
    if (_produtosApiCache.isNotEmpty || _buscandoProdutosApi) return;
    _buscandoProdutosApi = true;
    try {
      final resp = await http
          .get(Uri.parse(_produtosApiUrl))
          .timeout(const Duration(seconds: 10));
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final decoded = jsonDecode(resp.body);
        final listaRaw = decoded is List
            ? decoded
            : (decoded is Map && decoded['items'] is List
                ? decoded['items'] as List
                : const []);
        final normalizados = <Map<String, dynamic>>[];
        for (final raw in listaRaw.whereType<Map>()) {
          final id = raw['id']?.toString().trim() ?? '';
          final nome = raw['nome']?.toString().trim() ?? '';
          if (nome.isEmpty) continue;
          final preco = double.tryParse(
                (raw['preco'] ?? '0').toString().replaceAll(',', '.'),
              ) ??
              0.0;
          final precoCentavos =
              (preco.isFinite && preco > 0) ? (preco * 100).round() : 0;
          if (precoCentavos <= 0) continue;
          final urlImagem = (raw['url_imagem'] ??
                  raw['imagem'] ??
                  raw['foto'] ??
                  '')
              .toString()
              .trim();
          final cat =
              (raw['categoria'] ?? raw['tipo'] ?? '').toString().toLowerCase();
          final texto = '$cat ${nome.toLowerCase()}';
          final icone = (texto.contains('bebida') ||
                  texto.contains('suco') ||
                  texto.contains('refri') ||
                  texto.contains('guaran') ||
                  texto.contains('coca') ||
                  texto.contains('agua') ||
                  texto.contains('água'))
              ? 'drink'
              : ((texto.contains('sobremesa') ||
                      texto.contains('doce') ||
                      texto.contains('pudim') ||
                      texto.contains('romeu'))
                  ? 'cake'
                  : 'food');
          normalizados.add({
            'id': id.isEmpty ? nome : id,
            'nome': nome,
            'precoCentavos': precoCentavos,
            'url_imagem': urlImagem,
            'categoria': cat,
            'icone': icone,
          });
        }
        if (normalizados.isNotEmpty) {
          _produtosApiCache = normalizados;
          if (mounted) setState(() {});
        }
      }
    } catch (_) {
      // Fallback silencioso para sugestões locais
    } finally {
      _buscandoProdutosApi = false;
    }
  }

  List<Map<String, dynamic>> _montarSugestoesCrossSell(
    List<Map<String, dynamic>> itensCarrinho,
  ) {
    final idsNoCarrinho =
        itensCarrinho.map((e) => e['id']?.toString().trim() ?? '').toSet();
    final nomesNoCarrinho = itensCarrinho
        .map((e) => (e['nome']?.toString().trim().toLowerCase() ?? ''))
        .toSet();

    bool jaEsta(Map<String, dynamic> p) {
      final id = p['id']?.toString().trim() ?? '';
      final nome = p['nome']?.toString().trim().toLowerCase() ?? '';
      return idsNoCarrinho.contains(id) || nomesNoCarrinho.contains(nome);
    }

    int prioridade(Map<String, dynamic> p) {
      final ic = p['icone']?.toString() ?? 'food';
      final temFoto = (p['url_imagem']?.toString().trim().isNotEmpty ?? false);
      if (ic == 'drink' && temFoto) return 0;
      if (ic == 'cake' && temFoto) return 1;
      if (temFoto) return 2;
      if (ic == 'drink') return 3;
      if (ic == 'cake') return 4;
      return 5;
    }

    final combinados = <Map<String, dynamic>>[];
    final nomesVistos = <String>{};

    final apiElegiveis =
        _produtosApiCache.where((p) => !jaEsta(p)).toList()
          ..sort((a, b) => prioridade(a).compareTo(prioridade(b)));

    for (final p in apiElegiveis) {
      final keyNome = p['nome'].toString().trim().toLowerCase();
      if (nomesVistos.add(keyNome)) {
        combinados.add(p);
      }
    }

    for (final s in _sugestoesCrossSell) {
      if (jaEsta(s)) continue;
      final keyNome = s['nome'].toString().trim().toLowerCase();
      if (nomesVistos.add(keyNome)) {
        combinados.add(s);
      }
    }

    return combinados.take(8).toList();
  }

  double? get width => widget.width;
  double? get height => widget.height;
  String? get modo => widget.modo?.trim();
  dynamic get produto => widget.produto;

  List<Map<String, dynamic>> _itens(FFAppState estado) =>
      estado.carrinhoItens.whereType<Map<String, dynamic>>().toList();

  void _ajustar(FFAppState estado, Map<String, dynamic> item, int delta,
      {String? observacao}) {
    final itens = _itens(estado);
    final obsLimpa =
        (observacao ?? item['observacao']?.toString() ?? '').trim();
    final precoLinha = item['precoCentavos'];
    final indice = itens.indexWhere((linha) =>
        linha['id']?.toString() == item['id']?.toString() &&
        (linha['observacao']?.toString().trim() ?? '') == obsLimpa &&
        linha['precoCentavos'] == precoLinha);
    if (indice < 0) {
      if (delta <= 0) return;
      itens.add({
        ...item,
        'quantidade': delta,
        if (obsLimpa.isNotEmpty) 'observacao': obsLimpa,
      });
    } else {
      final linha = itens[indice];
      final quantidade = (linha['quantidade'] as int) + delta;
      if (quantidade <= 0) {
        itens.removeAt(indice);
      } else {
        itens[indice] = {
          ...linha,
          'quantidade': quantidade,
          if (obsLimpa.isNotEmpty) 'observacao': obsLimpa,
        };
      }
    }
    estado.update(() => estado.carrinhoItens = itens);
  }

  String _reais(int centavos) {
    final reais = centavos ~/ 100;
    final resto = (centavos % 100).toString().padLeft(2, '0');
    return 'R\$ $reais,$resto';
  }

  static const Map<String, dynamic> _produtoFallback = {
    'id': '1',
    'nome': 'Tutu à Mineira',
    'descricao':
        'Feijão refogado e engrossado com farinha de mandioca, servido com torresmo crocante, couve refogada, ovo frito e arroz branco.',
    'url_imagem':
        'https://i.ibb.co/JR7dZt9r/Gemini-Generated-Image-qn6o5mqn6o5mqn6o.jpg',
    'categoria': 'prato principal',
    'preco': 32.23,
    'precoCentavos': 3223,
  };

  Map<String, dynamic>? _mapaProdutoBruto() {
    try {
      dynamic dados = produto;
      if (dados == null) return Map<String, dynamic>.from(_produtoFallback);
      if (dados is String) {
        final limpo = dados.trim();
        if (limpo.isEmpty) return Map<String, dynamic>.from(_produtoFallback);
        final decoded = jsonDecode(limpo);
        if (decoded is Map) {
          dados = decoded;
        }
      }
      if (dados is! Map) return Map<String, dynamic>.from(_produtoFallback);
      return Map<String, dynamic>.from(dados);
    } catch (_) {
      return Map<String, dynamic>.from(_produtoFallback);
    }
  }

  Map<String, dynamic>? _produtoSelecionado() {
    try {
      final dados = _mapaProdutoBruto();
      if (dados == null) return Map<String, dynamic>.from(_produtoFallback);
      final id = dados['id']?.toString().trim() ?? '';
      final nome = dados['nome']?.toString().trim() ?? '';
      final preco = double.tryParse(
            (dados['preco'] ?? '0').toString().replaceAll(',', '.'),
          ) ??
          0.0;
      if (id.isEmpty && nome.isEmpty) {
        return Map<String, dynamic>.from(_produtoFallback);
      }
      return {
        'id': id.isEmpty ? nome : id,
        'nome': nome.isEmpty ? 'Prato Sabor Local' : nome,
        'descricao': dados['descricao']?.toString() ??
            'Receita mineira artesanal preparada na hora.',
        'url_imagem': dados['url_imagem']?.toString() ?? '',
        'asset_imagem': dados['asset_imagem']?.toString() ?? '',
        'categoria': dados['categoria']?.toString() ?? '',
        'preco': preco.isFinite && preco >= 0 ? preco : 0.0,
        'precoCentavos':
            (preco.isFinite && preco >= 0) ? (preco * 100).round() : 0,
      };
    } catch (_) {
      return Map<String, dynamic>.from(_produtoFallback);
    }
  }

  Widget _foto(String url) {
    final vazio = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6EE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5DEC9)),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_rounded,
        color: terracota,
        size: 26,
      ),
    );
    final limpo = url.trim();
    if (limpo.isEmpty) return vazio;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CachedNetworkImage(
        imageUrl: limpo,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          width: 64,
          height: 64,
          color: const Color(0xFFE9E2D0),
        )
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1000.ms, color: Colors.white70),
        errorWidget: (_, __, ___) => vazio,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const verde = Color(0xFF1B3B1A);
    const terracota = Color(0xFF8B3E1D);
    if ((modo?.trim() ?? '') == 'badge') {
      final estado = FFAppState();
      return AnimatedBuilder(
        animation: estado,
        builder: (context, _) {
          final total = _itens(estado).fold<int>(
            0,
            (soma, item) => soma + (item['quantidade'] as int),
          );
          return SizedBox(
            width: width,
            height: height,
            child: Center(
              child: Text(
                '$total',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      );
    }
    if (modo == 'perfil')
      return SizedBox(
          width: width, height: height, child: const _PerfilLocal());
    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: verde,
          primary: verde,
          secondary: terracota,
          surface: Colors.white,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: verde,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: verde,
            side: const BorderSide(color: verde, width: 1.5),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Color(0xFF4A453E), fontSize: 14),
        child: Builder(builder: (context) {
          if (modo == 'historico') {
            return SizedBox(
                width: width,
                height: height,
                child: const _HistoricoPedidos(mostrarCabecalho: false));
          }
          try {
            return _conteudo(context);
          } catch (e, stack) {
            debugPrint('Erro CarrinhoSaborLocal: $e\n$stack');
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Erro: $e'),
              ),
            );
          }
        }),
      ),
    );
  }

  static const List<Map<String, dynamic>> _cuponsCatalogo = [
    {
      'codigo': 'FIDELIDADE65',
      'percentual': 65.0,
      'minCentavos': 0,
      'descricao': '65% OFF Fidelidade • Prêmio ao completar 10 pedidos',
    },
    {
      'codigo': 'BEMVINDO50',
      'percentual': 50.0,
      'minCentavos': 0,
      'descricao': '50% OFF na Primeira Compra • Sem pedido mínimo',
    },
    {
      'codigo': 'FAMILIA25',
      'percentual': 25.0,
      'minCentavos': 0,
      'descricao': '25% OFF em Combos Especiais Sabor Local • Sem pedido mínimo',
    },
    {
      'codigo': 'CAPITAL20',
      'percentual': 20.0,
      'minCentavos': 3500,
      'descricao': '20% OFF no pedido • Válido acima de R\$ 35,00',
    },
    {
      'codigo': 'MINEIRO10',
      'percentual': 10.0,
      'minCentavos': 3000,
      'descricao': '10% OFF no pedido • Válido acima de R\$ 30,00',
    },
    {
      'codigo': 'SABOR5',
      'percentual': 5.0,
      'minCentavos': 2000,
      'descricao': '5% OFF no pedido • Válido acima de R\$ 20,00',
    },
  ];

  int _qtdPedidosFidelidadeUsuario(FFAppState estado) {
    return estado.qtdPedidosConcluidosFidelidade(uidAtual: currentUserUid);
  }

  Set<String> _codigosUtilizados(FFAppState estado) => estado.cuponsUtilizados
      .map((c) => c.trim().toUpperCase())
      .where((c) => c.isNotEmpty)
      .toSet();

  List<Map<String, dynamic>> _cuponsDisponiveis(FFAppState estado) {
    final usados = _codigosUtilizados(estado);
    final jaComprou = estado.jaFezPrimeiraCompra;
    final atingiuFidelidade = _qtdPedidosFidelidadeUsuario(estado) >= 10;
    return _cuponsCatalogo.where((c) {
      final cod = (c['codigo'] as String).toUpperCase();
      if (jaComprou && cod == 'BEMVINDO50') return false;
      if (cod == 'FIDELIDADE65' && !atingiuFidelidade) return false;
      return !usados.contains(cod);
    }).toList();
  }

  Map<String, dynamic>? _melhorCupomPara(
    int subtotalCentavos,
    FFAppState estado,
  ) {
    final disponiveis = _cuponsDisponiveis(estado);
    if (disponiveis.isEmpty) return null;
    final elegiveis = disponiveis
        .where((c) => subtotalCentavos >= (c['minCentavos'] as int))
        .toList();
    if (elegiveis.isEmpty) return null;
    elegiveis.sort((a, b) =>
        (b['percentual'] as double).compareTo(a['percentual'] as double));
    return elegiveis.first;
  }

  Future<void> _abrirSeletorCupons(
    BuildContext context,
    FFAppState estado,
    int subtotalCentavos,
  ) async {
    final disponiveis = _cuponsDisponiveis(estado);
    final usados = _codigosUtilizados(estado);
    final melhor = _melhorCupomPara(subtotalCentavos, estado);
    final melhorCod = melhor?['codigo']?.toString() ?? '';
    final cupomInputCtrl = TextEditingController();
    String? erroCodigo;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          final bottomInset = MediaQuery.of(sheetCtx).viewInsets.bottom;
          final safeBottom = MediaQuery.of(sheetCtx).padding.bottom;

          void tentarAplicarManual() {
            final dig = cupomInputCtrl.text.trim().toUpperCase();
            if (dig.isEmpty) {
              setSheetState(
                  () => erroCodigo = 'Digite um código de cupom para aplicar.');
              return;
            }
            if (dig == 'BEMVINDO50' && estado.jaFezPrimeiraCompra) {
              setSheetState(() =>
                  erroCodigo = 'Cupom válido apenas para a primeira compra');
              return;
            }
            if (dig == 'FIDELIDADE65' &&
                _qtdPedidosFidelidadeUsuario(estado) < 10) {
              setSheetState(() => erroCodigo =
                  'Complete 10 pedidos no Fidelidade para liberar o cupom FIDELIDADE65.');
              return;
            }
            final match =
                _cuponsCatalogo.where((c) => c['codigo'] == dig).toList();
            if (match.isEmpty) {
              setSheetState(() => erroCodigo = 'Cupom "$dig" não encontrado.');
              return;
            }
            final c = match.first;
            final minC = c['minCentavos'] as int;
            if (usados.contains(dig)) {
              setSheetState(
                  () => erroCodigo = 'O cupom $dig já foi utilizado nesta conta.');
              return;
            }
            if (subtotalCentavos < minC) {
              setSheetState(() => erroCodigo =
                  'Válido acima de ${_reais(minC)} (faltam ${_reais(minC - subtotalCentavos)}).');
              return;
            }
            estado.update(() {
              estado.cupomCodigo = dig;
              estado.cupomPercentual = c['percentual'] as double;
            });
            Navigator.of(sheetCtx).pop();
          }

          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetCtx).size.height * 0.85,
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF8F3E8),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(
                18,
                10,
                18,
                (bottomInset > 0 ? bottomInset : safeBottom) + 18,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD5CEBE),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.confirmation_number_rounded,
                                color: verde, size: 22),
                            SizedBox(width: 8),
                            Text(
                              'Cupom de desconto',
                              style: TextStyle(
                                color: verde,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                          icon:
                              const Icon(Icons.close, color: Color(0xFF4A453E)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Campo de código no topo do Bottom Sheet
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: TextField(
                              controller: cupomInputCtrl,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => tentarAplicarManual(),
                              onChanged: (_) {
                                if (erroCodigo != null) {
                                  setSheetState(() => erroCodigo = null);
                                }
                              },
                              style: const TextStyle(
                                color: Color(0xFF2C2520),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Digite o código do cupom',
                                hintStyle: const TextStyle(
                                  color: Color(0xFF7A7369),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 11,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFE5DEC9)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: verde,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 44,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: verde,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(86, 44),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: tentarAplicarManual,
                            child: const Text(
                              'Aplicar',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (erroCodigo != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        erroCodigo!,
                        style: const TextStyle(
                          color: terracota,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text(
                      'Cupons disponíveis',
                      style: TextStyle(
                        color: Color(0xFF4A453E),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (disponiveis.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5DEC9)),
                        ),
                        child: const Text(
                          'Você já aproveitou todos os cupons promocionais disponíveis nesta conta.',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: Color(0xFF4A453E), fontSize: 13),
                        ),
                      ),
                    ...disponiveis.map((c) {
                      final codigo = c['codigo'] as String;
                      final pct = c['percentual'] as double;
                      final minC = c['minCentavos'] as int;
                      final elegivel = subtotalCentavos >= minC;
                      final isMelhor =
                          melhorCod.isNotEmpty && codigo == melhorCod;
                      final selecionado =
                          estado.cupomCodigo.trim().toUpperCase() == codigo;
                      final economia =
                          (subtotalCentavos * (pct / 100.0)).round();
                      final regraMinimo = minC > 0
                          ? 'Válido acima de ${_reais(minC)}'
                          : 'Sem pedido mínimo';

                      return InkWell(
                        onTap: elegivel
                            ? () {
                                estado.update(() {
                                  estado.cupomCodigo = codigo;
                                  estado.cupomPercentual = pct;
                                });
                                Navigator.of(sheetCtx).pop();
                              }
                            : null,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: selecionado
                                ? const Color(0xFFEAF2E9)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selecionado
                                  ? verde
                                  : (isMelhor
                                      ? verdeSucesso.withOpacity(0.6)
                                      : const Color(0xFFE5DEC9)),
                              width: selecionado ? 1.8 : 1.1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isMelhor)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: verdeSucesso,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Melhor desconto',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '$codigo • ${pct.toInt()}% OFF',
                                          style: TextStyle(
                                            color: elegivel
                                                ? verde
                                                : const Color(0xFF8A8277),
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          regraMinimo,
                                          style: TextStyle(
                                            color: elegivel
                                                ? const Color(0xFF4A453E)
                                                : const Color(0xFF8A8277),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        if (elegivel)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Text(
                                              'Economize ${_reais(economia)} neste pedido',
                                              style: const TextStyle(
                                                color: verdeSucesso,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          )
                                        else
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Text(
                                              'Faltam ${_reais(minC - subtotalCentavos)} para liberar',
                                              style: const TextStyle(
                                                color: terracota,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selecionado
                                          ? verde
                                          : (elegivel
                                              ? const Color(0xFFFAF6EE)
                                              : const Color(0xFFEDE8DC)),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: elegivel
                                            ? verde
                                            : const Color(0xFFD5CEBE),
                                      ),
                                    ),
                                    child: Text(
                                      selecionado
                                          ? 'Aplicado'
                                          : (elegivel ? 'Aplicar' : 'Indisp.'),
                                      style: TextStyle(
                                        color: selecionado
                                            ? Colors.white
                                            : (elegivel
                                                ? verde
                                                : const Color(0xFF8A8277)),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    if (estado.cupomCodigo.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          estado.update(() {
                            estado.cupomCodigo = '';
                            estado.cupomPercentual = 0.0;
                          });
                          Navigator.of(sheetCtx).pop();
                        },
                        child: const Text(
                          'Remover cupom aplicado',
                          style: TextStyle(
                            color: terracota,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    cupomInputCtrl.dispose();
  }

  Widget _conteudo(BuildContext context) {
    final estado = FFAppState();
    if ((modo?.trim() ?? '') == 'adicionar') {
      final item = _produtoSelecionado();
      return _AdicionarPersonalizadoWidget(
        item: item,
        rawProduto: produto,
        reais: _reais,
        onAdicionar: (quantidade, precoUnitarioCentavos, observacao) {
          if (item == null) return;
          final itemPersonalizado = {
            ...item,
            'precoCentavos': precoUnitarioCentavos,
          };
          _ajustar(
            estado,
            itemPersonalizado,
            quantidade,
            observacao: observacao,
          );
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                backgroundColor: const Color(0xFF1B3B1A),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                content: Text(
                  '${item['nome']} adicionado ao carrinho!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          context.pushNamed('carrinho');
        },
      );
    }

    if ((modo?.trim() ?? '') == 'pagamento') {
      return _CheckoutSaborMineiroWidget(
        reais: _reais,
        cuponsDisponiveis: () => _cuponsDisponiveis(estado),
        melhorCupom: (sub) => _melhorCupomPara(sub, estado),
        onAbrirSeletorCupons: (ctx, sub) =>
            _abrirSeletorCupons(ctx, estado, sub),
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: AnimatedBuilder(
        animation: estado,
        builder: (context, _) {
          final itens = _itens(estado);
          final cabecalho = Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        context.goNamed('HomePage');
                      }
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Color(0xFF111827),
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sua Sacola',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Revise seus itens antes de ir para o pagamento',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

          if (itens.isEmpty) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  cabecalho,
                  const SizedBox(height: 36),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE5DEC9)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shopping_bag_outlined,
                            size: 46, color: terracota),
                        const SizedBox(height: 12),
                        const Text(
                          'Seu carrinho está vazio.',
                          style: TextStyle(
                            color: Color(0xFF2C2520),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Escolha pratos e bebidas artesanais para continuar.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF6B655D),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => context.goNamed('cardapio'),
                          icon: const Icon(Icons.restaurant_menu_rounded,
                              size: 18),
                          label: const Text('Ir para o cardápio'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          final subtotal = itens.fold<int>(
              0,
              (soma, item) =>
                  soma +
                  (item['precoCentavos'] as int) * (item['quantidade'] as int));
          final foraArea = estado.entregaForaDeArea;
          final freteBaseCentavos = estado.entregaTaxaBaseCentavos;
          final freteCentavos = estado.taxaEntregaCentavosParaSubtotal(subtotal);
          final faltamFrete = (_metaFreteGratisCentavos - subtotal)
              .clamp(0, _metaFreteGratisCentavos);
          final progFrete =
              (subtotal / _metaFreteGratisCentavos).clamp(0.0, 1.0);
          final usadosSet = _codigosUtilizados(estado);
          final codAtivo = estado.cupomCodigo.trim().toUpperCase();
          final bloqueadoPrimeiraCompra =
              codAtivo == 'BEMVINDO50' && estado.jaFezPrimeiraCompra;
          final cupomAplicado = codAtivo.isNotEmpty &&
              !usadosSet.contains(codAtivo) &&
              !bloqueadoPrimeiraCompra;
          final pctCupom = cupomAplicado
              ? estado.cupomPercentual.clamp(0.0, 100.0)
              : 0.0;
          final descontoCentavos = (subtotal * (pctCupom / 100.0)).round();
          final totalFinalCentavos =
              (subtotal - descontoCentavos).clamp(0, 999999999) + freteCentavos;

          final sugestoesVisiveis = _montarSugestoesCrossSell(itens);

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // a) Cabeçalho ("Seu Carrinho" + subtítulo)
                cabecalho,

                // b) Barra de progresso de Entrega Grátis ou aviso de fora de área (> 25 km)
                if (foraArea)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFFCA5A5),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_off_rounded,
                          size: 19,
                          color: Color(0xFFD9381E),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Endereço fora da área de entrega (${estado.entregaDistanciaTexto} • Máx. 25 km da Rua Cubatão, 726). Altere seu endereço para concluir.',
                            style: const TextStyle(
                              color: Color(0xFFB91C1C),
                              fontSize: 12.2,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: faltamFrete == 0
                          ? const Color(0xFFE9F6EC)
                          : const Color(0xFFFFF8E8),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: faltamFrete == 0 ? verdeSucesso : dourado,
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              faltamFrete == 0
                                  ? Icons.verified_rounded
                                  : Icons.two_wheeler_rounded,
                              size: 18,
                              color:
                                  faltamFrete == 0 ? verdeSucesso : terracota,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                faltamFrete == 0
                                    ? 'Parabéns! Você ganhou entrega grátis'
                                    : 'Faltam ${_reais(faltamFrete)} para ganhar entrega grátis',
                                style: TextStyle(
                                  color: faltamFrete == 0 ? verdeSucesso : verde,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: progFrete),
                            duration: const Duration(milliseconds: 350),
                            builder: (context, val, _) =>
                                LinearProgressIndicator(
                              value: val,
                              minHeight: 6,
                              backgroundColor: const Color(0xFFE5DEC9),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                faltamFrete == 0 ? verdeSucesso : dourado,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // c) Lista limpa dos itens adicionados na sacola (Referência My Order)
                ...itens.map((item) {
                  final quantidade = item['quantidade'] as int;
                  final preco = item['precoCentavos'] as int;
                  final obs = (item['observacao']?.toString() ?? '').trim();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _foto(item['url_imagem']?.toString() ?? ''),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['nome']?.toString() ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF111827),
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                              if (obs.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  obs,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontSize: 11.5,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF6F7F9),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        InkWell(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          onTap: () =>
                                              _ajustar(estado, item, -1),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 6,
                                            ),
                                            child: Icon(
                                              quantidade == 1
                                                  ? Icons.delete_outline_rounded
                                                  : Icons.remove_rounded,
                                              size: 16,
                                              color: quantidade == 1
                                                  ? const Color(0xFFD9381E)
                                                  : const Color(0xFF111827),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6),
                                          child: Text(
                                            '$quantidade',
                                            style: const TextStyle(
                                              color: Color(0xFF111827),
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          onTap: () =>
                                              _ajustar(estado, item, 1),
                                          child: const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 6,
                                            ),
                                            child: Icon(
                                              Icons.add_rounded,
                                              size: 16,
                                              color: verde,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    _reais(preco * quantidade),
                                    style: const TextStyle(
                                      color: Color(0xFF111827),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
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
                  );
                }),

                // d) Seção horizontal "Complete seu pedido" com foto real da API
                if (sugestoesVisiveis.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                          color: dourado, size: 17),
                      SizedBox(width: 6),
                      Text(
                        'Complete seu pedido',
                        style: TextStyle(
                          color: verde,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 176,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: sugestoesVisiveis.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, idx) {
                        final sug = sugestoesVisiveis[idx];
                        final imgUrl =
                            (sug['url_imagem']?.toString() ?? '').trim();
                        final icStr = sug['icone']?.toString() ?? 'drink';
                        final ic = icStr == 'cake'
                            ? Icons.cake_rounded
                            : (icStr == 'food'
                                ? Icons.restaurant_rounded
                                : Icons.local_drink_rounded);
                        final fallbackThumb = Container(
                          height: 82,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFFAF4E6), Color(0xFFF1E6CE)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(ic, size: 30, color: terracota),
                        );

                        return Container(
                          width: 154,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border:
                                Border.all(color: const Color(0xFFE5DEC9)),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x08000000),
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              imgUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: imgUrl,
                                      height: 82,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) => Container(
                                        height: 82,
                                        color: const Color(0xFFE9E2D0),
                                      )
                                          .animate(onPlay: (c) => c.repeat())
                                          .shimmer(
                                            duration: 1000.ms,
                                            color: Colors.white70,
                                          ),
                                      errorWidget: (_, __, ___) =>
                                          fallbackThumb,
                                    )
                                  : fallbackThumb,
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      9, 7, 9, 8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        sug['nome']?.toString() ?? '',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFF2C2520),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          height: 1.15,
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _reais(sug['precoCentavos'] as int),
                                            style: const TextStyle(
                                              color: verde,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () => _ajustar(
                                              estado,
                                              {
                                                'id': sug['id'],
                                                'nome': sug['nome'],
                                                'url_imagem': sug['url_imagem'],
                                                'precoCentavos':
                                                    sug['precoCentavos'],
                                              },
                                              1,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: verde,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                '+ Add',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // e) Card compacto de Cupom de desconto Sabor Mineiro
                Material(
                  color: cupomAplicado
                      ? const Color(0xFFF1F8F2)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: cupomAplicado
                        ? null
                        : () => _abrirSeletorCupons(context, estado, subtotal),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 64),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: cupomAplicado
                              ? verdeSucesso.withOpacity(0.55)
                              : const Color(0xFFE5DEC9),
                          width: cupomAplicado ? 1.3 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: cupomAplicado
                                  ? verdeSucesso.withOpacity(0.14)
                                  : const Color(0xFFFAF6EE),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              cupomAplicado
                                  ? Icons.confirmation_number_rounded
                                  : Icons.confirmation_number_outlined,
                              color: cupomAplicado ? verdeSucesso : verde,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: cupomAplicado
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '$codAtivo aplicado',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: verde,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        'Desconto de ${_reais(descontoCentavos)} (${pctCupom.toInt()}% OFF)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: verdeSucesso,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  )
                                : const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Cupom de desconto',
                                        style: TextStyle(
                                          color: verde,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(height: 1),
                                      Text(
                                        'Adicionar ou escolher cupom',
                                        style: TextStyle(
                                          color: Color(0xFF6B655D),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          const SizedBox(width: 6),
                          if (cupomAplicado)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => _abrirSeletorCupons(
                                      context, estado, subtotal),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 6,
                                    ),
                                    child: Text(
                                      'Trocar',
                                      style: TextStyle(
                                        color: verde,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 14,
                                  color: const Color(0xFFD5CEBE),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () {
                                    estado.update(() {
                                      estado.cupomCodigo = '';
                                      estado.cupomPercentual = 0.0;
                                    });
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 6,
                                    ),
                                    child: Text(
                                      'Remover',
                                      style: TextStyle(
                                        color: terracota,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Adicionar',
                                  style: TextStyle(
                                    color: terracota,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: terracota,
                                  size: 19,
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // f) Card de Resumo de valores limpo sem bordas pesadas
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Resumo de valores',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Subtotal',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            _reais(subtotal),
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      if (descontoCentavos > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Desconto ($codAtivo)',
                              style: const TextStyle(
                                color: verdeSucesso,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '- ${_reais(descontoCentavos)}',
                              style: const TextStyle(
                                color: verdeSucesso,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              foraArea
                                  ? 'Entrega (Fora da área)'
                                  : 'Entrega (${estado.entregaDistanciaTexto} • ${estado.entregaFaixaTempo})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          foraArea
                              ? const Text(
                                  'Indisponível',
                                  style: TextStyle(
                                    color: Color(0xFFD9381E),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              : (freteCentavos == 0
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _reais(freteBaseCentavos),
                                          style: const TextStyle(
                                            color: Color(0xFF9CA3AF),
                                            fontSize: 12,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'Grátis',
                                          style: TextStyle(
                                            color: verdeSucesso,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      _reais(freteCentavos),
                                      style: const TextStyle(
                                        color: Color(0xFF111827),
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )),
                        ],
                      ),
                      const Divider(height: 22, color: Color(0xFFECEEF2)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            _reais(totalFinalCentavos),
                            style: const TextStyle(
                              color: verde,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        context.goNamed('cardapio');
                      }
                    },
                    icon: const Icon(
                      Icons.add_shopping_cart_rounded,
                      size: 17,
                      color: verde,
                    ),
                    label: const Text(
                      'Continuar comprando',
                      style: TextStyle(
                        color: verde,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class RodapeCarrinhoSaborLocal extends StatelessWidget {
  const RodapeCarrinhoSaborLocal({super.key});

  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);

  String _reais(int centavos) {
    final reais = centavos ~/ 100;
    final resto = (centavos % 100).toString().padLeft(2, '0');
    return 'R\$ $reais,$resto';
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return AnimatedBuilder(
      animation: estado,
      builder: (context, _) {
        final itens =
            estado.carrinhoItens.whereType<Map<String, dynamic>>().toList();
        if (itens.isEmpty) {
          return const SizedBox.shrink();
        }
        final subtotal = itens.fold<int>(
          0,
          (soma, item) =>
              soma +
              ((item['precoCentavos'] as int?) ?? 0) *
                  ((item['quantidade'] as int?) ?? 1),
        );
        final freteBaseCentavos = estado.entregaTaxaBaseCentavos;
        final freteCentavos = estado.taxaEntregaCentavosParaSubtotal(subtotal);
        final usados = estado.cuponsUtilizados
            .map((c) => c.trim().toUpperCase())
            .where((c) => c.isNotEmpty)
            .toSet();
        final codAtivo = estado.cupomCodigo.trim().toUpperCase();
        final bloqueadoPrimeiraCompra =
            codAtivo == 'BEMVINDO50' && estado.jaFezPrimeiraCompra;
        final pctCupom = (codAtivo.isNotEmpty &&
                !usados.contains(codAtivo) &&
                !bloqueadoPrimeiraCompra)
            ? estado.cupomPercentual.clamp(0.0, 100.0)
            : 0.0;
        final descontoCentavos = (subtotal * (pctCupom / 100.0)).round();
        final totalFinalCentavos =
            (subtotal - descontoCentavos).clamp(0, 999999999) + freteCentavos;
        final economiaTotal = descontoCentavos +
            (!estado.entregaForaDeArea && freteCentavos == 0
                ? freteBaseCentavos
                : 0);

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: _borda)),
            boxShadow: [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 12,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Final',
                          style: TextStyle(
                            color: Color(0xFF6B655D),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _reais(totalFinalCentavos),
                          style: const TextStyle(
                            color: _texto,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                        if (economiaTotal > 0)
                          Text(
                            'Economia de ${_reais(economiaTotal)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _verdeSucesso,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _verde,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(168, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => context.pushNamed('Pagamento'),
                      child: const Text(
                        'Ir para pagamento',
                        style: TextStyle(
                          fontSize: 14.5,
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
      },
    );
  }
}

class _PerfilLocal extends StatelessWidget {
  const _PerfilLocal();
  @override
  Widget build(BuildContext context) {
    const verde = Color(0xFF1B3B1A);
    const terracota = Color(0xFF8B3E1D);
    Widget item(IconData icon, String titulo, VoidCallback? acao) => Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE5DEC9))),
        child: ListTile(
            leading: Icon(icon, color: verde),
            title: Text(titulo,
                style: const TextStyle(
                    color: Color(0xFF4A453E), fontWeight: FontWeight.w600)),
            subtitle: acao == null ? const Text('Em breve') : null,
            trailing: const Icon(Icons.chevron_right, color: terracota),
            onTap: acao));
    return Container(
        color: const Color(0xFFF8F3E8),
        child: SafeArea(
            child: ListView(padding: const EdgeInsets.all(18), children: [
          Row(children: [
            IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: verde)),
            const Text('Meu perfil',
                style: TextStyle(
                    color: verde, fontSize: 22, fontWeight: FontWeight.bold))
          ]),
          const SizedBox(height: 8),
          Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: verde, borderRadius: BorderRadius.circular(16)),
              child: const Row(children: [
                CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person_outline, color: verde, size: 30)),
                SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Minha conta',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20)),
                      Text('Sabor Local',
                          style: TextStyle(color: Colors.white70))
                    ]))
              ])),
          const SizedBox(height: 22),
          const Text('Conta',
              style: TextStyle(
                  color: terracota, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          item(Icons.credit_card, 'Opções de pagamento', null),
          item(Icons.notifications_outlined, 'Configurações de notificação',
              null),
          item(Icons.person_outline, 'Editar perfil', null),
          item(
              Icons.location_on_outlined,
              'Endereços',
              () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const _EnderecoPerfil()))),
          const SizedBox(height: 18),
          const Text('Geral',
              style: TextStyle(
                  color: terracota, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          item(Icons.help_outline, 'FAQ', null),
          item(Icons.description_outlined, 'Termos de serviço', null),
          const SizedBox(height: 20)
        ])));
  }
}

class _EnderecoPerfil extends StatefulWidget {
  const _EnderecoPerfil();
  @override
  State<_EnderecoPerfil> createState() => _EnderecoPerfilState();
}

class _EnderecoPerfilState extends State<_EnderecoPerfil> {
  final form = GlobalKey<FormState>();
  final cep = TextEditingController();
  final rua = TextEditingController();
  final numero = TextEditingController();
  final bairro = TextEditingController();
  final cidade = TextEditingController();
  final uf = TextEditingController();
  final complemento = TextEditingController();
  final referencia = TextEditingController();
  bool ocupado = false;
  String? mensagem;
  @override
  void dispose() {
    for (final c in [
      cep,
      rua,
      numero,
      bairro,
      cidade,
      uf,
      complemento,
      referencia
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> buscarCep() async {
    final c = cep.text.replaceAll(RegExp(r'\D'), '');
    if (c.length != 8) {
      setState(() => mensagem = 'Informe um CEP com oito dígitos.');
      return;
    }
    setState(() {
      ocupado = true;
      mensagem = null;
    });
    try {
      final r = await http
          .get(Uri.https('viacep.com.br', '/ws/$c/json/'))
          .timeout(const Duration(seconds: 10));
      final d = jsonDecode(r.body);
      if (r.statusCode != 200 || d is! Map || d['erro'] == true)
        throw Exception();
      rua.text = d['logradouro']?.toString() ?? '';
      bairro.text = d['bairro']?.toString() ?? '';
      cidade.text = d['localidade']?.toString() ?? '';
      uf.text = d['uf']?.toString() ?? '';
    } catch (_) {
      mensagem = 'CEP não encontrado. Preencha o endereço manualmente.';
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> salvar() async {
    if (ocupado || !(form.currentState?.validate() ?? false)) return;
    setState(() {
      ocupado = true;
      mensagem = null;
    });
    try {
      final r = await _checkoutXano('/enderecos', dados: {
        'cep': cep.text.replaceAll(RegExp(r'\D'), ''),
        'logradouro': rua.text.trim(),
        'numero': numero.text.trim(),
        'bairro': bairro.text.trim(),
        'cidade': cidade.text.trim(),
        'uf': uf.text.trim().toUpperCase(),
        'complemento': complemento.text.trim(),
        'referencia': referencia.text.trim()
      });
      if (r['endereco_id'] == null) throw Exception();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Endereço salvo com sucesso.')));
        Navigator.of(context).pop();
      }
    } on _FalhaCheckout catch (e) {
      mensagem = e.mensagem;
    } catch (_) {
      mensagem = 'Não foi possível salvar o endereço. Tente novamente.';
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Widget campo(String titulo, TextEditingController c,
          {bool obrigatorio = true,
          TextInputType? teclado,
          String? Function(String?)? validar}) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
              controller: c,
              enabled: !ocupado,
              keyboardType: teclado,
              decoration: InputDecoration(
                  labelText: titulo,
                  labelStyle: const TextStyle(color: Color(0xFF4A453E)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5DEC9))),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5DEC9))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFF1B3B1A), width: 1.5))),
              validator: validar ??
                  (v) => obrigatorio && (v?.trim().isEmpty ?? true)
                      ? 'Preencha este campo.'
                      : null));
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: const Color(0xFFF8F3E8),
      appBar: AppBar(
          backgroundColor: const Color(0xFF1B3B1A),
          foregroundColor: Colors.white,
          title: const Text('Novo endereço')),
      body: SafeArea(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                  key: form,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        campo('CEP', cep,
                            teclado: TextInputType.number,
                            validar: (v) => (v ?? '')
                                        .replaceAll(RegExp(r'\D'), '')
                                        .length ==
                                    8
                                ? null
                                : 'Informe 8 dígitos.'),
                        OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1B3B1A),
                              side: const BorderSide(color: Color(0xFF1B3B1A)),
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: ocupado ? null : buscarCep,
                            child: const Text('Buscar CEP')),
                        const SizedBox(height: 12),
                        campo('Logradouro', rua),
                        campo('Número', numero),
                        campo('Bairro', bairro),
                        campo('Cidade', cidade),
                        campo('UF', uf,
                            validar: (v) => RegExp(r'^[A-Za-z]{2}$')
                                    .hasMatch(v?.trim() ?? '')
                                ? null
                                : 'Informe a sigla da UF.'),
                        campo('Complemento', complemento, obrigatorio: false),
                        campo('Referência', referencia, obrigatorio: false),
                        if (mensagem != null)
                          Text(mensagem!,
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error)),
                        if (ocupado) const LinearProgressIndicator(),
                        const SizedBox(height: 12),
                        FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF1B3B1A),
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: ocupado ? null : salvar,
                            child: const Text('Salvar endereço'))
                      ])))));
}

class _FalhaCheckout implements Exception {
  const _FalhaCheckout(this.mensagem);
  final String mensagem;
}

Future<Map<String, dynamic>> _checkoutXano(
  String caminho, {
  Map<String, dynamic>? dados,
}) async {
  final token = currentAuthenticationToken;
  if (token == null || token.isEmpty) {
    throw const _FalhaCheckout('Entre novamente para continuar.');
  }
  final uri =
      Uri.parse('https://x8ki-letl-twmt.n7.xano.io/api:LhnJd77U' + caminho);
  final headers = {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };
  final chamada = dados == null
      ? http.get(uri, headers: headers)
      : http.post(uri, headers: headers, body: jsonEncode(dados));
  final resposta = await chamada.timeout(const Duration(seconds: 20));
  if (resposta.statusCode == 401) {
    throw const _FalhaCheckout('Sua sessão expirou. Entre novamente.');
  }
  if (resposta.statusCode == 429) {
    throw const _FalhaCheckout('Aguarde alguns segundos e tente novamente.');
  }
  if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
    if (caminho == '/pedidos' && resposta.statusCode < 500) {
      throw const _FalhaCheckout(
        'Confira o endereço e os produtos do carrinho antes de tentar novamente.',
      );
    }
    throw const _FalhaCheckout('O servidor não confirmou a operação.');
  }
  final resultado = jsonDecode(resposta.body);
  if (resultado is! Map<String, dynamic>) {
    throw const _FalhaCheckout('O servidor retornou uma resposta inválida.');
  }
  return resultado;
}

class _HistoricoPedidos extends StatefulWidget {
  const _HistoricoPedidos({this.mostrarCabecalho = true});

  final bool mostrarCabecalho;

  @override
  State<_HistoricoPedidos> createState() => _HistoricoPedidosState();
}

class _HistoricoPedidosState extends State<_HistoricoPedidos> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _terracota = Color(0xFF1B3B1A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  late Future<Map<String, dynamic>> _dados = _buscarPedidosXano();
  Timer? _tickCrono;

  Future<Map<String, dynamic>> _buscarPedidosXano() async {
    final userId = await PerfilUsuarioService.resolverUserIdLogado();
    if (userId == null) {
      return {'pedidos': <dynamic>[], 'status': <dynamic>[]};
    }
    try {
      final resp = await GetOrdersCall.call(userId: userId);
      if (resp.succeeded) {
        final raw = resp.jsonBody;
        final List lista = raw is List
            ? raw
            : (raw is Map && raw['items'] is List
                ? raw['items'] as List
                : (raw is Map && raw['orders'] is List
                    ? raw['orders'] as List
                    : const []));
        return {'pedidos': lista, 'status': <dynamic>[]};
      }
    } catch (_) {}
    return {'pedidos': <dynamic>[], 'status': <dynamic>[]};
  }

  @override
  void initState() {
    super.initState();
    _tickCrono = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && FFAppState().pedidosAtivos.isNotEmpty) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tickCrono?.cancel();
    super.dispose();
  }

  void _atualizar() => setState(() => _dados = _buscarPedidosXano());

  String _valor(dynamic valor) {
    final numero = num.tryParse(valor.toString());
    return numero == null
        ? 'R\$ 0,00'
        : 'R\$ ' + numero.toStringAsFixed(2).replaceAll('.', ',');
  }

  int _parseTimestampMs(dynamic raw) {
    return FFAppState.parseDataHoraPedidoMs(raw);
  }

  String _data(dynamic valor) {
    final ms = _parseTimestampMs(valor);
    if (ms <= 0) return '';
    final data = DateTime.fromMillisecondsSinceEpoch(ms);
    return dateTimeFormat('dd/MM/yyyy HH:mm', data);
  }

  List<Map<String, dynamic>> _decodificarItensPedido(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final dec = jsonDecode(raw);
        if (dec is List) {
          return dec
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      } catch (_) {}
    }
    return const [];
  }

  String _extrairResumoItens(Map<dynamic, dynamic> p) {
    final resumoDireto =
        (p['itensResumo'] ?? p['resumo_itens'] ?? p['resumo'] ?? '')
            .toString()
            .trim();
    if (resumoDireto.isNotEmpty) {
      return resumoDireto;
    }

    final rawItens = _decodificarItensPedido(
      p['itens'] ?? p['items_json'] ?? p['pedido_itens'] ?? p['items'],
    );
    if (rawItens.isNotEmpty) {
      final partes = <String>[];
      int totalQtd = 0;
      for (final r in rawItens) {
        final q =
            int.tryParse((r['quantidade'] ?? r['qtd'] ?? '1').toString()) ?? 1;
        totalQtd += q;
        final nome =
            (r['nome'] ?? r['name'] ?? r['produto_nome'] ?? '').toString().trim();
        if (nome.isNotEmpty) {
          partes.add('${q}x $nome');
        }
      }
      if (partes.isNotEmpty) return partes.join(', ');
      if (totalQtd > 0) {
        return '$totalQtd ${totalQtd == 1 ? 'item' : 'itens'} Sabor Local';
      }
    }

    return 'Pedido Sabor Local';
  }

  void _pedirNovamente(
    BuildContext context,
    FFAppState estado,
    Map<String, dynamic> p,
  ) {
    HapticFeedback.lightImpact();
    final rawItens = p['itens'];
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

  void _abrirMapaPedido(BuildContext context, Map<String, dynamic> p) {
    HapticFeedback.lightImpact();
    final estado = FFAppState();
    final ativo = p['ativo'] == true;
    final criadoMs = (p['created_at_ms'] as int?) ?? 0;
    final criadoDt = criadoMs > 0
        ? DateTime.fromMillisecondsSinceEpoch(criadoMs)
        : (ativo
            ? DateTime.now()
            : DateTime.now().subtract(const Duration(hours: 2)));
    final tempoEst =
        (p['tempo_estimado_minutos'] as int?) ?? estado.entregaTempoMinutos;
    final numero = (p['numero']?.toString() ?? '').trim();
    final statusReal = (p['status']?.toString() ?? 'Entregue').trim();
    final dataHora = (p['data']?.toString() ?? '').trim();
    final totalDouble = double.tryParse((p['total'] ?? '').toString());
    final resumo = (p['resumo']?.toString() ?? '').trim();
    final latPedido = p['cliente_lat'];
    final lngPedido = p['cliente_lng'];
    final destLat = (latPedido is num && latPedido != 0)
        ? latPedido.toDouble()
        : (estado.entregaDestinoLat ?? -23.5614);
    final destLng = (lngPedido is num && lngPedido != 0)
        ? lngPedido.toDouble()
        : (estado.entregaDestinoLng ?? -46.6559);

    context.pushNamed(
      'RastreioPedido',
      queryParameters: {
        'restauranteLatLng': serializeParam(
          LatLng(-23.5756, -46.6423),
          ParamType.LatLng,
        ),
        'clienteLatLng': serializeParam(
          LatLng(destLat, destLng),
          ParamType.LatLng,
        ),
        'pedidoCriadoEm': serializeParam(
          criadoDt,
          ParamType.DateTime,
        ),
        'tempoEstimadoMinutos': serializeParam(
          tempoEst,
          ParamType.int,
        ),
        if (numero.isNotEmpty)
          'pedidoId': serializeParam(
            numero,
            ParamType.String,
          ),
        'status': serializeParam(
          statusReal,
          ParamType.String,
        ),
        'isEntregue': serializeParam(
          !ativo,
          ParamType.bool,
        ),
        'isPedidoAtivo': serializeParam(
          ativo,
          ParamType.bool,
        ),
        if (dataHora.isNotEmpty)
          'dataHora': serializeParam(
            dataHora,
            ParamType.String,
          ),
        if (totalDouble != null && totalDouble > 0)
          'valorTotal': serializeParam(
            totalDouble,
            ParamType.double,
          ),
        if (resumo.isNotEmpty)
          'resumoItens': serializeParam(
            resumo,
            ParamType.String,
          ),
      }.withoutNulls,
    );
  }

  Widget _cabecalhoGrupo(String titulo, {bool ativo = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Row(
        children: [
          if (ativo) ...[
            Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: _verdeSucesso,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
          ],
          Text(
            titulo,
            style: TextStyle(
              color: ativo ? _verde : _terracota,
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardPedido(
    BuildContext context,
    FFAppState estado,
    Map<String, dynamic> p,
  ) {
    final ativo = p['ativo'] == true;
    final status = p['status'] as String;
    final resumo = p['resumo'] as String;
    final forma = p['forma'] as String;
    final data = p['data'] as String;
    final codigoEntrega = (p['codigo_entrega']?.toString() ?? '').trim();
    final previsaoLinha = (p['previsao_linha']?.toString() ?? '').trim();
    final int? etapaAtiva = p['etapa_ativa'] as int?;
    final double? progressoAtivo = p['progresso_rota'] is num
        ? (p['progresso_rota'] as num).toDouble()
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _abrirMapaPedido(context, p),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Linha topo: número do pedido + pílula discreta de status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pedido ${p['numero']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _texto,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ativo
                            ? _dourado.withValues(alpha: 0.16)
                            : const Color(0xFFECFDF3),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            ativo
                                ? Icons.two_wheeler_rounded
                                : Icons.check_circle_rounded,
                            size: 13,
                            color: ativo ? _verde : _verdeSucesso,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            status,
                            style: TextStyle(
                              color: ativo ? _verde : _verdeSucesso,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Nomes reais dos pratos pedidos
                Text(
                  resumo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _texto,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.32,
                  ),
                ),
                if (ativo &&
                    (codigoEntrega.isNotEmpty ||
                        previsaoLinha.isNotEmpty)) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (previsaoLinha.isNotEmpty)
                        Expanded(
                          child: Text(
                            previsaoLinha,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _verde,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      if (codigoEntrega.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _dourado.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _dourado.withValues(alpha: 0.55),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.vpn_key_rounded,
                                size: 12,
                                color: _verde,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Cód. $codigoEntrega',
                                style: const TextStyle(
                                  color: _verde,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                if (ativo && etapaAtiva != null) ...[
                  const SizedBox(height: 10),
                  BarraProgressoEntregaKeeta(
                    etapaAtual: etapaAtiva,
                    progressoEmRota: progressoAtivo ?? 0.0,
                    sobreFundoEscuro: false,
                    mostrarRotulos: true,
                    alturaBarra: 4.5,
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1, color: _borda),
                const SizedBox(height: 12),
                // Rodapé: data + total à esquerda e APENAS 1 botão compacto à direita
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _valor(p['total']),
                            style: const TextStyle(
                              color: _texto,
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          if (data.isNotEmpty || forma.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (data.isNotEmpty) data,
                                if (forma.isNotEmpty) forma,
                              ].join(' • '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _textoSuave,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 38,
                      child: FilledButton(
                        onPressed: ativo
                            ? () => _abrirMapaPedido(context, p)
                            : () => _pedirNovamente(context, estado, p),
                        style: FilledButton.styleFrom(
                          backgroundColor: _verde,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          ativo ? 'Acompanhar entrega' : 'Pedir novamente',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Ver detalhes e mapa',
                      style: TextStyle(
                        color: _verde,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: _verde,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return SafeArea(
      top: widget.mostrarCabecalho,
      bottom: widget.mostrarCabecalho,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          widget.mostrarCabecalho ? 12 : 4,
          16,
          widget.mostrarCabecalho ? 12 : 0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.mostrarCabecalho)
              Row(
                children: [
                  IconButton(
                    tooltip: 'Voltar',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back, color: _verde),
                  ),
                  Expanded(
                    child: Text('Meus pedidos',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: _verde,
                              fontWeight: FontWeight.w800,
                            )),
                  ),
                  IconButton(
                    tooltip: 'Atualizar',
                    onPressed: _atualizar,
                    icon: const Icon(Icons.refresh, color: _verde),
                  ),
                ],
              ),
            Expanded(
              child: AnimatedBuilder(
                animation: estado,
                builder: (context, _) {
                  final uidAtual = currentUserUid.trim();
                  bool pertenceAoUsuario(Map item) {
                    if (uidAtual.isEmpty) return false;
                    final dono =
                        (item['user_uid'] ?? item['userUid'] ?? '')
                            .toString()
                            .trim();
                    if (dono.isEmpty) {
                      return estado.usuarioEscopoUid == uidAtual;
                    }
                    return dono == uidAtual;
                  }

                  final locais = estado.pedidosUsuario
                      .whereType<Map>()
                      .where(pertenceAoUsuario)
                      .toList();
                  return FutureBuilder<Map<String, dynamic>>(
                    future: _dados,
                    builder: (context, snapshot) {
                      final loading =
                          snapshot.connectionState != ConnectionState.done;
                      final resposta = snapshot.data ?? {};
                      final pedidos = resposta['pedidos'];
                      final registros =
                          pedidos is Map ? pedidos['items'] : pedidos;
                      final remotos = registros is List
                          ? registros.whereType<Map>().toList()
                          : <Map>[];
                      if (remotos.isNotEmpty && !estado.jaFezPrimeiraCompra) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          FFAppState().jaFezPrimeiraCompra = true;
                        });
                      }
                      final estados = resposta['status'];
                      final nomes = <String, String>{};
                      if (estados is List) {
                        for (final e in estados.whereType<Map>()) {
                          nomes[e['id'].toString()] =
                              e['status']?.toString() ?? '';
                        }
                      }

                      final ativosListaEstado = estado.pedidosAtivos
                          .where(pertenceAoUsuario)
                          .toList();
                      if (loading &&
                          locais.isEmpty &&
                          ativosListaEstado.isEmpty) {
                        return ListView.separated(
                          padding: const EdgeInsets.only(top: 6, bottom: 16),
                          itemCount: 3,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, __) => Container(
                            height: 132,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE5E7EB),
                              borderRadius: BorderRadius.circular(18),
                            ),
                          )
                              .animate(onPlay: (c) => c.repeat())
                              .shimmer(
                                duration: 1050.ms,
                                color: Colors.white70,
                              ),
                        );
                      }

                      if (locais.isEmpty &&
                          remotos.isEmpty &&
                          ativosListaEstado.isEmpty) {
                        final ehContaGoogle = uidAtual.startsWith('google_');
                        final msgErro = (!ehContaGoogle &&
                                snapshot.hasError &&
                                snapshot.error is _FalhaCheckout)
                            ? (snapshot.error as _FalhaCheckout).mensagem
                            : 'Você ainda não realizou nenhum pedido por aqui.';
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 90),
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.receipt_long_outlined,
                                    size: 44,
                                    color: _terracota,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Nenhum pedido ainda',
                                    style: TextStyle(
                                      color: _verde,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    msgErro,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: _textoSuave,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: () =>
                                        context.goNamed('cardapio'),
                                    icon: const Icon(
                                      Icons.restaurant_menu_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Explorar cardápio'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      final combinados = <Map<String, dynamic>>[];
                      final idsVistos = <String>{};

                      // Mapa auxiliar para recuperar itens detalhados de pedidosUsuario
                      final locaisPorNorm = <String, Map<String, dynamic>>{};
                      for (final raw in locais) {
                        final numRaw =
                            (raw['numero'] ?? raw['id'] ?? '').toString().trim();
                        final k = FFAppState.normalizarNumeroPedido(numRaw);
                        if (k.isNotEmpty) {
                          locaisPorNorm[k] = Map<String, dynamic>.from(raw);
                        }
                      }

                      // 1. Todos os pedidos ativos simultâneos (sincronizados pelo relógio real)
                      for (final ativoItem in ativosListaEstado) {
                        final rawNum = (ativoItem['id'] ??
                                ativoItem['pedidoId'] ??
                                '')
                            .toString()
                            .trim();
                        if (rawNum.isEmpty) continue;
                        final numero =
                            rawNum.startsWith('#') ? rawNum : '#$rawNum';
                        final chaveNorm =
                            FFAppState.normalizarNumeroPedido(numero);
                        if (!idsVistos.add(chaveNorm)) continue;

                        final crono = estado.calcularCronometroDoMapa(ativoItem);
                        final localMatch = locaisPorNorm[chaveNorm];
                        final createdMs = FFAppState.parseDataHoraPedidoMs(
                          ativoItem['timestamp'] ??
                              ativoItem['timestampInicio'],
                        );
                        final totalVal = double.tryParse(
                              (ativoItem['valorTotal'] ??
                                      ativoItem['total'] ??
                                      localMatch?['total'] ??
                                      '0')
                                  .toString(),
                            ) ??
                            0.0;
                        final dataFmt =
                            (ativoItem['dataHora']?.toString().trim() ?? '');
                        final forma = (ativoItem['metodoPagamento'] ??
                                localMatch?['forma_pagamento'] ??
                                '')
                            .toString()
                            .trim();
                        final previsaoLinha = crono.aguardandoCodigo
                            ? 'Entregador chegou • Informe o código'
                            : 'Previsão: ${crono.previsaoHoraTexto} • Faltam ${crono.minutosRestantes} min';

                        combinados.add({
                          'numero': numero,
                          'status': crono.tituloStatus,
                          'ativo': !crono.entregue,
                          'codigo_entrega': crono.codigoEntrega,
                          'previsao_linha': previsaoLinha,
                          'etapa_ativa': crono.etapa,
                          'progresso_rota': crono.progressoRota,
                          'data': dataFmt.isNotEmpty ? dataFmt : _data(createdMs),
                          'created_at_ms': createdMs,
                          'tempo_estimado_minutos':
                              (ativoItem['tempoEstimadoMinutos'] is num)
                                  ? (ativoItem['tempoEstimadoMinutos'] as num)
                                      .toInt()
                                  : estado.entregaTempoMinutos,
                          'total': totalVal,
                          'forma': forma,
                          'resumo': _extrairResumoItens(
                            localMatch ?? ativoItem,
                          ),
                          'itens': localMatch?['itens'],
                          'cliente_lat': ativoItem['clienteLat'] ??
                              localMatch?['cliente_lat'],
                          'cliente_lng': ativoItem['clienteLng'] ??
                              localMatch?['cliente_lng'],
                        });
                      }

                      // 2. Histórico salvo localmente em pedidosUsuario
                      for (final p in locais) {
                        final rawNum =
                            (p['numero'] ?? p['id'] ?? '').toString().trim();
                        if (rawNum.isEmpty) continue;
                        final numero =
                            rawNum.startsWith('#') ? rawNum : '#$rawNum';
                        final chaveNorm =
                            FFAppState.normalizarNumeroPedido(numero);
                        if (chaveNorm.isNotEmpty && !idsVistos.add(chaveNorm)) {
                          continue;
                        }
                        final dataFmt =
                            (p['data_formatada']?.toString().trim() ?? '');
                        final createdMs = _parseTimestampMs(p['created_at']) > 0
                            ? _parseTimestampMs(p['created_at'])
                            : _parseTimestampMs(dataFmt);
                        final totalVal =
                            double.tryParse((p['total'] ?? '0').toString()) ??
                                0.0;
                        final rawSt = (p['status']?.toString() ?? '').trim();
                        final ehCancelado =
                            rawSt.toLowerCase().contains('cancel');

                        combinados.add({
                          'numero': numero,
                          'status': ehCancelado ? 'Cancelado' : 'Entregue',
                          'ativo': false,
                          'codigo_entrega': '',
                          'previsao_linha': '',
                          'data': dataFmt.isNotEmpty ? dataFmt : _data(createdMs),
                          'created_at_ms': createdMs,
                          'tempo_estimado_minutos':
                              (p['tempo_estimado_minutos'] as int?) ??
                                  estado.entregaTempoMinutos,
                          'total': totalVal,
                          'forma': p['forma_pagamento']?.toString() ?? '',
                          'resumo': _extrairResumoItens(p),
                          'itens': p['itens'],
                          'cliente_lat': p['cliente_lat'],
                          'cliente_lng': p['cliente_lng'],
                        });
                      }

                      // 3. Histórico remoto Xano (GET /orders)
                      final xanoIdsLocais = <String>{};
                      final asaasIdsLocais = <String>{};
                      for (final p in locais) {
                        final xid = (p['xano_order_id'] ?? '').toString().trim();
                        if (xid.isNotEmpty) xanoIdsLocais.add(xid);
                        final aid =
                            (p['asaas_payment_id'] ?? '').toString().trim();
                        if (aid.isNotEmpty) asaasIdsLocais.add(aid);
                      }
                      for (final p in ativosListaEstado) {
                        final xid = (p['xano_order_id'] ?? '').toString().trim();
                        if (xid.isNotEmpty) xanoIdsLocais.add(xid);
                        final aid =
                            (p['asaas_payment_id'] ?? '').toString().trim();
                        if (aid.isNotEmpty) asaasIdsLocais.add(aid);
                      }

                      for (final p in remotos) {
                        final rawId = (p['id'] ?? '').toString().trim();
                        if (rawId.isEmpty) continue;
                        final asaasId =
                            (p['asaas_payment_id'] ?? '').toString().trim();
                        if (xanoIdsLocais.contains(rawId)) continue;
                        if (asaasId.isNotEmpty &&
                            asaasIdsLocais.contains(asaasId)) {
                          continue;
                        }
                        final numero = '#SM-$rawId';
                        final chaveNorm =
                            FFAppState.normalizarNumeroPedido(numero);
                        final chaveRaw =
                            FFAppState.normalizarNumeroPedido('#$rawId');
                        if (chaveNorm.isNotEmpty &&
                            (!idsVistos.add(chaveNorm) ||
                                idsVistos.contains(chaveRaw))) {
                          continue;
                        }
                        final rawSt = (p['status'] ??
                                nomes[p['status_pedido_id'].toString()] ??
                                'Confirmado')
                            .toString()
                            .trim();
                        final createdMs = _parseTimestampMs(p['created_at']);
                        final totalVal = double.tryParse(
                              (p['total'] ?? '0').toString().replaceAll(',', '.'),
                            ) ??
                            0.0;
                        final itensDecodificados = _decodificarItensPedido(
                          p['items_json'] ?? p['itens'] ?? p['items'],
                        );
                        final formaPgto =
                            (p['payment_method'] ?? p['forma_pagamento'] ?? '')
                                .toString()
                                .trim();
                        final statusLabel =
                            rawSt.isNotEmpty ? rawSt : 'Confirmado';

                        combinados.add({
                          'numero': numero,
                          'status': statusLabel,
                          'ativo': false,
                          'data': _data(createdMs),
                          'created_at_ms': createdMs,
                          'tempo_estimado_minutos': estado.entregaTempoMinutos,
                          'total': totalVal,
                          'forma': formaPgto,
                          'resumo': _extrairResumoItens(p),
                          'itens': itensDecodificados,
                        });
                      }

                      combinados.sort((a, b) => ((b['created_at_ms'] as int?) ?? 0)
                          .compareTo((a['created_at_ms'] as int?) ?? 0));

                      final ativos = combinados
                          .where((e) => e['ativo'] == true)
                          .toList();
                      final historico = combinados
                          .where((e) => e['ativo'] != true)
                          .toList();

                      return RefreshIndicator(
                        color: _verde,
                        onRefresh: () async {
                          _atualizar();
                          await _dados;
                        },
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: EdgeInsets.only(
                            top: 4,
                            bottom: widget.mostrarCabecalho
                                ? 24
                                : 120 + MediaQuery.paddingOf(context).bottom,
                          ),
                          children: [
                            if (ativos.isNotEmpty) ...[
                              _cabecalhoGrupo(
                                ativos.length > 1
                                    ? 'Pedidos em andamento (${ativos.length})'
                                    : 'Pedidos em andamento',
                                ativo: true,
                              ),
                              ...ativos.map(
                                (p) => _cardPedido(context, estado, p),
                              ),
                            ],
                            if (historico.isNotEmpty) ...[
                              _cabecalhoGrupo('Histórico de pedidos'),
                              ...historico.map(
                                (p) => _cardPedido(context, estado, p),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutSaborMineiroWidget extends StatefulWidget {
  const _CheckoutSaborMineiroWidget({
    required this.reais,
    required this.cuponsDisponiveis,
    required this.melhorCupom,
    required this.onAbrirSeletorCupons,
  });

  final String Function(int) reais;
  final List<Map<String, dynamic>> Function() cuponsDisponiveis;
  final Map<String, dynamic>? Function(int subtotalCentavos) melhorCupom;
  final Future<void> Function(BuildContext context, int subtotalCentavos)
      onAbrirSeletorCupons;

  @override
  State<_CheckoutSaborMineiroWidget> createState() =>
      _CheckoutSaborMineiroWidgetState();
}

class _CheckoutSaborMineiroWidgetState
    extends State<_CheckoutSaborMineiroWidget> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _avisoDouradoBg = Color(0xFFFFF8EB);
  static const Color _terracota = Color(0xFF1B3B1A);
  static const Color _creme = Color(0xFFF6F7F9);
  static const Color _cremeSurface = Color(0xFFF6F7F9);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  final TextEditingController _trocoController = TextEditingController();
  bool _semTroco = true;
  bool _retirada = false;
  bool _processandoPagamento = false;
  int _gorjetaCentavos = 0;
  bool _gorjetaOutrosAtiva = false;
  bool _incluirTalheres = true;
  String _cpfNota = '';

  @override
  void initState() {
    super.initState();
    if (FFAppState().enderecosSalvos.isEmpty) {
      sincronizarEnderecoUsuario().then((_) {
        EntregaCalculator.calcularParaEnderecoAtivo();
      });
    } else {
      EntregaCalculator.calcularParaEnderecoAtivo();
    }
    _carregarCartoesSalvosXano();
  }

  @override
  void dispose() {
    _trocoController.dispose();
    super.dispose();
  }

  int? _userIdNumerico() => int.tryParse(currentUserUid.trim());

  Future<void> _carregarCartoesSalvosXano() async {
    final userId = await PerfilUsuarioService.resolverUserIdLogado();
    final uidAtual = currentUserUid.trim().isNotEmpty
        ? currentUserUid.trim()
        : (userId?.toString() ?? '');
    if (userId == null || uidAtual.isEmpty) return;
    try {
      final resp = await GetSavedCardsCall.call(userId: userId);
      if (!mounted || !resp.succeeded) return;
      final raw = resp.jsonBody;
      final List listaBruta = raw is List
          ? raw
          : (raw is Map && raw['items'] is List
              ? raw['items'] as List
              : (raw is Map && raw['cards'] is List
                  ? raw['cards'] as List
                  : const []));
      final normalizados = <Map<String, dynamic>>[];
      for (final m in listaBruta.whereType<Map>()) {
        final id = (m['id'] ?? m['card_id'] ?? '').toString().trim();
        final last4Raw = (m['last4'] ??
                m['last_4'] ??
                m['last_digits'] ??
                m['credit_card_number'] ??
                m['ultimos4'] ??
                '')
            .toString()
            .replaceAll(RegExp(r'\D'), '');
        final ult4 = last4Raw.length >= 4
            ? last4Raw.substring(last4Raw.length - 4)
            : (last4Raw.isNotEmpty ? last4Raw : '0000');
        final band = (m['brand'] ??
                m['credit_card_brand'] ??
                m['bandeira'] ??
                'CARTÃO')
            .toString()
            .trim()
            .toUpperCase();
        final titular = (m['holder_name'] ?? m['titular'] ?? 'TITULAR')
            .toString()
            .trim()
            .toUpperCase();
        final token = (m['credit_card_token'] ??
                m['token'] ??
                m['card_token'] ??
                '')
            .toString()
            .trim();
        final mes = (m['expiry_month'] ?? '').toString().trim();
        final ano = (m['expiry_year'] ?? '').toString().trim();
        final anoCurto = ano.length >= 2 ? ano.substring(ano.length - 2) : ano;
        final valSalva = (m['validade'] ?? '').toString().trim();
        final validade = valSalva.isNotEmpty
            ? valSalva
            : (mes.isNotEmpty && anoCurto.isNotEmpty ? '$mes/$anoCurto' : '');
        normalizados.add({
          'id': id.isNotEmpty ? id : 'card_$ult4',
          'user_uid': uidAtual,
          'ultimos4': ult4,
          'titular': titular,
          'validade': validade,
          'bandeira': band.isNotEmpty ? band : 'CARTÃO',
          'modalidade':
              (m['modalidade'] ?? 'CRÉDITO').toString().trim().toUpperCase(),
          if (token.isNotEmpty) 'credit_card_token': token,
        });
      }
      final estado = FFAppState();
      estado.update(() {
        estado.cartoesSalvos = normalizados;
      });
    } catch (_) {}
  }

  bool _temEnderecoValido(FFAppState estado) {
    final lista = _enderecos(estado);
    if (lista.isEmpty) return false;
    final idx = _indiceEnderecoAtivo(lista);
    final ativo = lista[idx];
    final rua = (ativo['rua'] ?? ativo['logradouro'] ?? '').toString().trim();
    final bairro = (ativo['bairro'] ?? '').toString().trim();
    final cidade = (ativo['cidade'] ?? '').toString().trim();
    final cep = (ativo['cep'] ?? '').toString().trim();
    return rua.isNotEmpty ||
        bairro.isNotEmpty ||
        cidade.isNotEmpty ||
        cep.isNotEmpty;
  }

  void _mostrarAlertaVermelho(BuildContext context, String mensagem) {
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFD9381E),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 3600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  mensagem,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  String _extrairMensagemErroApi(ApiCallResponse resp, String padrao) {
    String extrairDeMapa(Map m) {
      if (m['errors'] is List && (m['errors'] as List).isNotEmpty) {
        final first = (m['errors'] as List).first;
        if (first is Map) {
          final desc = (first['description'] ?? first['message'] ?? '')
              .toString()
              .trim();
          if (desc.isNotEmpty) return desc;
        } else if (first != null && first.toString().trim().isNotEmpty) {
          return first.toString().trim();
        }
      }
      for (final chave in ['message', 'mensagem', 'error', 'detail', 'details']) {
        final v = m[chave];
        if (v is String &&
            v.trim().isNotEmpty &&
            v.trim().toLowerCase() != 'null') {
          return v.trim();
        }
        if (v is Map) {
          final sub = extrairDeMapa(v);
          if (sub.isNotEmpty) return sub;
        }
      }
      for (final subChave in ['payload', 'response', 'result', 'data']) {
        final v = m[subChave];
        if (v is String &&
            v.trim().isNotEmpty &&
            v.trim().toLowerCase() != 'null') {
          return v.trim();
        }
        if (v is Map) {
          final sub = extrairDeMapa(v);
          if (sub.isNotEmpty) return sub;
        }
      }
      return '';
    }

    final body = resp.jsonBody;
    if (body is Map) {
      final msg = extrairDeMapa(body);
      if (msg.isNotEmpty) return msg;
    } else if (body is String && body.trim().isNotEmpty) {
      try {
        final dec = jsonDecode(body);
        if (dec is Map) {
          final msg = extrairDeMapa(dec);
          if (msg.isNotEmpty) return msg;
        }
      } catch (_) {}
      return body.trim();
    }
    final rawText = resp.bodyText.trim();
    if (rawText.isNotEmpty &&
        !rawText.startsWith('<!DOCTYPE') &&
        !rawText.startsWith('<html')) {
      try {
        final dec = jsonDecode(rawText);
        if (dec is Map) {
          final msg = extrairDeMapa(dec);
          if (msg.isNotEmpty) return msg;
        }
      } catch (_) {}
      if (rawText.length <= 240) {
        return rawText;
      }
    }
    return padrao;
  }

  String _buscarCampoPix(Map<String, dynamic> root, List<String> chaves) {
    final candidatos = <Map<String, dynamic>>[root];
    for (final nestedKey in ['qrCode', 'qr_code', 'pix', 'data', 'result', 'response']) {
      final v = root[nestedKey];
      if (v is Map) {
        final m = Map<String, dynamic>.from(v);
        candidatos.add(m);
        for (final deepKey in ['qrCode', 'qr_code', 'pix', 'data', 'result']) {
          final dv = m[deepKey];
          if (dv is Map) {
            candidatos.add(Map<String, dynamic>.from(dv));
          }
        }
      }
    }
    for (final m in candidatos) {
      for (final k in chaves) {
        final val = m[k];
        if (val != null) {
          final s = val.toString().trim();
          if (s.isNotEmpty && s.toLowerCase() != 'null') {
            return s;
          }
        }
      }
    }
    return '';
  }

  Uint8List? _decodificarBase64Qr(String? encoded) {
    if (encoded == null) return null;
    var limpo = encoded.trim();
    if (limpo.isEmpty) return null;
    limpo = limpo.replaceFirst(
      RegExp(r'^data:image\/[^;]+;base64,', caseSensitive: false),
      '',
    );
    final idxVirgula = limpo.indexOf(',');
    if (limpo.startsWith('data:') && idxVirgula != -1) {
      limpo = limpo.substring(idxVirgula + 1);
    }
    limpo = limpo.replaceAll(RegExp(r'\s+'), '');
    try {
      return base64Decode(limpo);
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> _enderecos(FFAppState estado) {
    return estado.enderecosSalvos
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  int _indiceEnderecoAtivo(List<Map<String, dynamic>> lista) {
    if (lista.isEmpty) return 0;
    final idx = lista.indexWhere((e) => e['padrao'] == true);
    return idx >= 0 ? idx : 0;
  }

  String _formatarEndereco(Map<String, dynamic> end) {
    final rua = (end['rua'] ?? end['logradouro'] ?? '').toString().trim();
    final num = (end['numero'] ?? '').toString().trim();
    final bairro = (end['bairro'] ?? '').toString().trim();
    final cidade = (end['cidade'] ?? '').toString().trim();
    final uf = (end['uf'] ?? '').toString().trim();
    final cep = (end['cep'] ?? '').toString().trim();
    final comp = (end['complemento'] ?? '').toString().trim();
    final linha1 = [rua, if (num.isNotEmpty) num].join(', ');
    final cidadeUf =
        cidade.isNotEmpty ? (uf.isNotEmpty ? '$cidade/$uf' : cidade) : '';
    final partes = [
      if (linha1.isNotEmpty) linha1,
      if (bairro.isNotEmpty) bairro,
      if (cidadeUf.isNotEmpty) cidadeUf,
      if (cep.isNotEmpty) 'CEP $cep',
      if (comp.isNotEmpty) comp,
    ];
    return partes.isNotEmpty
        ? partes.join(' • ')
        : 'Nenhum endereço cadastrado';
  }

  Future<void> _abrirSeletorEndereco(
    BuildContext context,
    FFAppState estado,
  ) async {
    final lista = _enderecos(estado);
    final idxAtivo = _indiceEnderecoAtivo(lista);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => Container(
        decoration: const BoxDecoration(
          color: _creme,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          18,
          16,
          18,
          MediaQuery.of(sheetCtx).padding.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on_rounded, color: _verde, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Endereço de entrega',
                        style: TextStyle(
                          color: _verde,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    icon: const Icon(Icons.close, color: _textoSuave),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (lista.isEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _borda),
                  ),
                  child: const Text(
                    'Você ainda não tem endereços cadastrados. Cadastre um endereço de entrega para continuar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _textoSuave, fontSize: 13),
                  ),
                )
              else
                ...List.generate(lista.length, (i) {
                  final end = lista[i];
                  final ativo = i == idxAtivo;
                  return InkWell(
                    onTap: () {
                      definirEnderecoPadraoAppState(i);
                      Navigator.of(sheetCtx).pop();
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: ativo ? const Color(0xFFEAF2E9) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: ativo ? _verde : _borda,
                          width: ativo ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.home_rounded,
                            color: ativo ? _verde : _terracota,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _formatarEndereco(end),
                              style: const TextStyle(
                                color: _texto,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (ativo)
                            const Icon(Icons.check_circle_rounded,
                                color: _verde, size: 20),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  context.pushNamed('CadastroEnderecoPage');
                },
                icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
                label: const Text('Cadastrar ou editar endereço'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _modoPagamentoAtivo(FFAppState estado, List<Map> cartoes) {
    final raw = estado.formaPagamentoPadrao.trim();
    if (raw == 'pix' || raw == 'entrega_cartao' || raw == 'entrega_dinheiro') {
      return raw;
    }
    if (cartoes.isNotEmpty) return 'cartao';
    return 'pix';
  }

  Map<String, dynamic>? _cartaoAtivo(FFAppState estado, List<Map> cartoes) {
    final modo = _modoPagamentoAtivo(estado, cartoes);
    if (modo != 'cartao' || cartoes.isEmpty) return null;
    final salvoId = estado.cartaoPadraoId.trim();
    if (salvoId.isNotEmpty) {
      for (final c in cartoes) {
        if (c['id']?.toString() == salvoId) {
          return Map<String, dynamic>.from(c);
        }
      }
    }
    return Map<String, dynamic>.from(cartoes.first);
  }

  String _formaPagamentoEfetiva(FFAppState estado, List<Map> cartoes) {
    final modo = _modoPagamentoAtivo(estado, cartoes);
    if (modo == 'pix') return 'Pix • Aprovação instantânea';
    if (modo == 'entrega_cartao') return 'Cartão na entrega (maquininha)';
    if (modo == 'entrega_dinheiro') {
      final trocoTxt = _trocoController.text.trim();
      if (!_semTroco && trocoTxt.isNotEmpty) {
        return 'Dinheiro na entrega (troco p/ R\$ $trocoTxt)';
      }
      return 'Dinheiro na entrega (sem troco)';
    }
    final ativo = _cartaoAtivo(estado, cartoes);
    if (ativo == null) return 'Pix • Aprovação instantânea';
    final mod = (ativo['modalidade']?.toString() ?? 'CRÉDITO').toUpperCase();
    final ult4 = ativo['ultimos4']?.toString() ?? '0000';
    return mod == 'DÉBITO'
        ? 'Cartão de Débito (•••• $ult4)'
        : 'Cartão de Crédito (•••• $ult4)';
  }

  Widget _iconeBandeiraCartao(String bandeira) {
    final upper = bandeira.toUpperCase();
    if (upper.contains('MASTER')) {
      return Container(
        width: 44,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFF1F1D1A),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: SizedBox(
            width: 26,
            height: 16,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEB001B),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF79E1B).withOpacity(0.92),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (upper.contains('VISA')) {
      return Container(
        width: 44,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FB),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: _borda),
        ),
        child: const Center(
          child: Text(
            'VISA',
            style: TextStyle(
              color: Color(0xFF1A1F71),
              fontSize: 11,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.4,
            ),
          ),
        ),
      );
    }
    if (upper.contains('ELO')) {
      return Container(
        width: 44,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFF201D1A),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Center(
          child: Text(
            'elo',
            style: TextStyle(
              color: Color(0xFFFFCA00),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }
    return Container(
      width: 44,
      height: 28,
      decoration: BoxDecoration(
        color: _verde.withOpacity(0.10),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _verde.withOpacity(0.25)),
      ),
      child: const Icon(Icons.credit_card_rounded, color: _verde, size: 18),
    );
  }

  Future<void> _pagarPedido({
    required BuildContext context,
    required FFAppState estado,
    required List<Map<String, dynamic>> itens,
    required int totalFinalCentavos,
    required String enderecoFormatado,
    required String cupomAplicado,
  }) async {
    if (_processandoPagamento) return;

    // 1. Bloqueio obrigatório: impedir finalização sem endereço de entrega válido
    if (!_retirada && !_temEnderecoValido(estado)) {
      _mostrarAlertaVermelho(
        context,
        'Selecione ou cadastre um endereço de entrega antes de finalizar o pedido.',
      );
      return;
    }

    // 2. Bloqueio fora da área de entrega
    if (!_retirada && estado.entregaForaDeArea) {
      _mostrarAlertaVermelho(
        context,
        'Endereço fora da área de entrega (${estado.entregaDistanciaTexto} • Máx. 25 km). Selecione outro endereço.',
      );
      _abrirSeletorEndereco(context, estado);
      return;
    }

    final cartoes = estado.cartoesSalvos.whereType<Map>().toList();
    final modo = _modoPagamentoAtivo(estado, cartoes);
    final formaSelecionada = _formaPagamentoEfetiva(estado, cartoes);
    final totalReais =
        double.parse((totalFinalCentavos / 100.0).toStringAsFixed(2));
    final resumoItens =
        itens.map((i) => '${i['quantidade']}x ${i['nome']}').join(', ');
    final descricaoPedido = resumoItens.length > 90
        ? 'Pedido Sabor Local - ${resumoItens.substring(0, 87)}...'
        : 'Pedido Sabor Local - $resumoItens';
    final enderecoFinal = _retirada
        ? 'Retirada na loja • Rua Cubatão, 726 - Vila Mariana, São Paulo/SP'
        : enderecoFormatado;
    final itemsJsonStr = jsonEncode(
      itens.map((e) => Map<String, dynamic>.from(e)).toList(),
    );
    final userId = await PerfilUsuarioService.resolverUserIdLogado();
    if (!mounted) return;

    // 3. Fluxo PIX REAL via Asaas (CreateAsaasPixCall -> Modal QR Code -> ConfirmAsaasPixCall -> CreateOrderCall)
    if (modo == 'pix') {
      final emailUsuario = estado.usuarioEmail.trim().toLowerCase();
      final nomeUsuario = estado.nomeCompletoReal.isNotEmpty
          ? estado.nomeCompletoReal
          : 'Cliente Sabor Local';
      if (userId == null && emailUsuario.isEmpty) {
        _mostrarAlertaVermelho(
          context,
          'Não foi possível identificar sua conta. Faça login novamente para pagar com Pix.',
        );
        return;
      }

      setState(() => _processandoPagamento = true);
      try {
        final pixResp = await CreateAsaasPixCall.call(
          userId: userId ?? 0,
          email: emailUsuario,
          name: nomeUsuario,
          value: totalReais,
          description: descricaoPedido,
        );
        if (!mounted) return;
        setState(() => _processandoPagamento = false);

        if (!pixResp.succeeded) {
          _mostrarAlertaVermelho(
            context,
            _extrairMensagemErroApi(
              pixResp,
              'Erro ao gerar cobrança Pix no Xano (HTTP ${pixResp.statusCode}).',
            ),
          );
          return;
        }

        dynamic raw = pixResp.jsonBody;
        if (raw is String && raw.trim().isNotEmpty) {
          try {
            raw = jsonDecode(raw);
          } catch (_) {}
        }
        final Map<String, dynamic> map =
            raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

        final bool respostaTemErro = (map['code']
                    ?.toString()
                    .toUpperCase()
                    .startsWith('ERROR') ??
                false) ||
            map['error'] != null;

        final paymentId = _buscarCampoPix(
          map,
          ['payment_id', 'id', 'paymentId', 'asaas_payment_id'],
        );
        final encodedImage = _buscarCampoPix(
          map,
          [
            'encodedImage',
            'encoded_image',
            'qrCodeImage',
            'qr_code_image',
            'image',
          ],
        );
        final payload = _buscarCampoPix(
          map,
          [
            'payload',
            'copyPaste',
            'copy_paste',
            'pixCopyPaste',
            'pix_copy_paste',
            'brCode',
            'brcode',
          ],
        );

        final bool temDadosPix = !respostaTemErro &&
            (paymentId.isNotEmpty ||
                encodedImage.isNotEmpty ||
                payload.isNotEmpty);

        if (!temDadosPix) {
          final erroBackend = _extrairMensagemErroApi(
            pixResp,
            'O servidor não retornou os dados da cobrança Pix (HTTP ${pixResp.statusCode}).',
          );
          _mostrarAlertaVermelho(context, erroBackend);
          return;
        }

        const String payloadSimulado =
            '00020126580014br.gov.bcb.pix0136saborlocal-pix-simulado5204000053039865802BR5911SABOR LOCAL6009SAO PAULO62070503***63049A1B';
        final String payloadFinal =
            payload.isNotEmpty ? payload : payloadSimulado;

        await _abrirModalPixAsaas(
          context: context,
          estado: estado,
          userId: userId ?? 0,
          paymentId: paymentId,
          encodedImage: encodedImage,
          payload: payloadFinal,
          itens: itens,
          itemsJsonStr: itemsJsonStr,
          totalFinalCentavos: totalFinalCentavos,
          totalReais: totalReais,
          enderecoFinal: enderecoFinal,
          formaSelecionada: formaSelecionada,
          cupomAplicado: cupomAplicado,
        );
      } catch (_) {
        if (mounted) {
          setState(() => _processandoPagamento = false);
          _mostrarAlertaVermelho(
            context,
            'Sem conexão ao gerar o Pix. Verifique sua internet e tente novamente.',
          );
        }
      }
      return;
    }

    // 4. Fluxo CARTÃO DE CRÉDITO REAL via Asaas (PayWithAsaasCardCall -> CreateOrderCall)
    if (modo == 'cartao') {
      if (userId == null) {
        _mostrarAlertaVermelho(
          context,
          'Faça login com sua conta Sabor Local para pagar com cartão.',
        );
        return;
      }
      final ativo = _cartaoAtivo(estado, cartoes);
      final token = (ativo?['credit_card_token'] ?? ativo?['token'] ?? '')
          .toString()
          .trim();
      if (ativo == null || token.isEmpty) {
        _mostrarAlertaVermelho(
          context,
          'Cadastre ou selecione um cartão salvo válido para pagar via Asaas.',
        );
        return;
      }

      setState(() => _processandoPagamento = true);
      try {
        final payResp = await PayWithAsaasCardCall.call(
          userId: userId,
          creditCardToken: token,
          value: totalReais,
          description: descricaoPedido,
        );
        if (!mounted) return;

        if (!payResp.succeeded) {
          setState(() => _processandoPagamento = false);
          _mostrarAlertaVermelho(
            context,
            _extrairMensagemErroApi(
              payResp,
              'Pagamento no cartão não autorizado pelo Asaas. Tente outro cartão.',
            ),
          );
          return;
        }

        final payRaw = payResp.jsonBody;
        final asaasPaymentId = payRaw is Map
            ? (payRaw['payment_id'] ??
                    payRaw['id'] ??
                    payRaw['asaas_payment_id'] ??
                    '')
                .toString()
                .trim()
            : '';

        final orderResp = await CreateOrderCall.call(
          userId: userId,
          itemsJson: itemsJsonStr,
          total: totalReais,
          address: enderecoFinal,
          paymentMethod: formaSelecionada,
          status: 'Pago',
          asaasPaymentId: asaasPaymentId,
        );
        if (!mounted) return;
        setState(() => _processandoPagamento = false);

        if (!orderResp.succeeded) {
          _mostrarAlertaVermelho(
            context,
            _extrairMensagemErroApi(
              orderResp,
              'Pagamento aprovado, mas houve falha ao registrar o pedido. Tente novamente.',
            ),
          );
          return;
        }

        final xanoOrderId = orderResp.jsonBody is Map
            ? (orderResp.jsonBody['id'] ?? '').toString().trim()
            : '';

        _concluirPedidoLocalENavegar(
          context: context,
          estado: estado,
          itens: itens,
          totalFinalCentavos: totalFinalCentavos,
          enderecoFinal: enderecoFinal,
          formaSelecionada: formaSelecionada,
          cupomAplicado: cupomAplicado,
          asaasPaymentId: asaasPaymentId,
          xanoOrderId: xanoOrderId,
          statusPedido: 'Pago',
        );
      } catch (_) {
        if (mounted) {
          setState(() => _processandoPagamento = false);
          _mostrarAlertaVermelho(
            context,
            'Sem conexão ao processar o cartão. Tente novamente em instantes.',
          );
        }
      }
      return;
    }

    // 5. Fluxo DINHEIRO / PAGAMENTO NA ENTREGA (CreateAsaasCashPaymentCall -> CreateOrderCall -> finalizar)
    final emailUsuarioEntrega = estado.usuarioEmail.trim().toLowerCase();
    final nomeUsuarioEntrega = estado.nomeCompletoReal.isNotEmpty
        ? estado.nomeCompletoReal
        : 'Cliente Sabor Local';
    setState(() => _processandoPagamento = true);
    try {
      final cashResp = await CreateAsaasCashPaymentCall.call(
        userId: userId ?? 0,
        email: emailUsuarioEntrega,
        name: nomeUsuarioEntrega,
        value: totalReais,
        description: descricaoPedido,
      );
      if (!mounted) return;

      dynamic cashRaw = cashResp.jsonBody;
      if (cashRaw is String && cashRaw.trim().isNotEmpty) {
        try {
          cashRaw = jsonDecode(cashRaw);
        } catch (_) {}
      }
      final Map<String, dynamic> cashMap = cashRaw is Map
          ? Map<String, dynamic>.from(cashRaw)
          : <String, dynamic>{};
      final bool cashTemErro = (cashMap['code']
                  ?.toString()
                  .toUpperCase()
                  .startsWith('ERROR') ??
              false) ||
          cashMap['error'] != null;

      if (!cashResp.succeeded || cashTemErro) {
        setState(() => _processandoPagamento = false);
        _mostrarAlertaVermelho(
          context,
          _extrairMensagemErroApi(
            cashResp,
            'Não foi possível registrar o pagamento na entrega no Asaas (HTTP ${cashResp.statusCode}).',
          ),
        );
        return;
      }

      final asaasPaymentId = _buscarCampoPix(
        cashMap,
        ['payment_id', 'id', 'paymentId', 'asaas_payment_id'],
      );

      String xanoOrderId = '';
      if (userId != null) {
        final orderResp = await CreateOrderCall.call(
          userId: userId,
          itemsJson: itemsJsonStr,
          total: totalReais,
          address: enderecoFinal,
          paymentMethod: formaSelecionada,
          status: 'Confirmado',
          asaasPaymentId: asaasPaymentId,
        );
        if (!mounted) return;
        if (!orderResp.succeeded) {
          setState(() => _processandoPagamento = false);
          _mostrarAlertaVermelho(
            context,
            _extrairMensagemErroApi(
              orderResp,
              'Não foi possível salvar seu pedido agora. Tente novamente.',
            ),
          );
          return;
        }
        if (orderResp.jsonBody is Map) {
          xanoOrderId = (orderResp.jsonBody['id'] ?? '').toString().trim();
        }
      }
      if (!mounted) return;
      setState(() => _processandoPagamento = false);

      _concluirPedidoLocalENavegar(
        context: context,
        estado: estado,
        itens: itens,
        totalFinalCentavos: totalFinalCentavos,
        enderecoFinal: enderecoFinal,
        formaSelecionada: formaSelecionada,
        cupomAplicado: cupomAplicado,
        asaasPaymentId: asaasPaymentId,
        xanoOrderId: xanoOrderId,
        statusPedido: 'Confirmado',
      );
    } catch (_) {
      if (mounted) {
        setState(() => _processandoPagamento = false);
        _mostrarAlertaVermelho(
          context,
          'Sem conexão ao finalizar o pedido. Tente novamente em instantes.',
        );
      }
    }
  }

  Future<void> _abrirModalPixAsaas({
    required BuildContext context,
    required FFAppState estado,
    required int userId,
    required String paymentId,
    required String encodedImage,
    required String payload,
    required List<Map<String, dynamic>> itens,
    required String itemsJsonStr,
    required int totalFinalCentavos,
    required double totalReais,
    required String enderecoFinal,
    required String formaSelecionada,
    required String cupomAplicado,
  }) async {
    final Uint8List? qrBytes = _decodificarBase64Qr(encodedImage);
    bool copiado = false;
    bool confirmando = false;
    String? erroModal;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final safeBottom = MediaQuery.of(sheetCtx).padding.bottom;
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetCtx).size.height * 0.90,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: EdgeInsets.fromLTRB(20, 12, 20, safeBottom + 20),
                child: SingleChildScrollView(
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
                            decoration: const BoxDecoration(
                              color: Color(0xFFCCFBF1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.pix_rounded,
                              color: Color(0xFF0D9488),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Pagamento via Pix',
                                  style: TextStyle(
                                    color: _texto,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Total: ${widget.reais(totalFinalCentavos)} • Asaas',
                                  style: const TextStyle(
                                    color: _textoSuave,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: confirmando
                                ? null
                                : () => Navigator.of(sheetCtx).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: _textoSuave,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // QR Code Real Base64 do Asaas
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _borda, width: 1.2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: qrBytes != null
                              ? Image.memory(
                                  qrBytes,
                                  width: 210,
                                  height: 210,
                                  fit: BoxFit.contain,
                                )
                              : SizedBox(
                                  width: 210,
                                  height: 210,
                                  child: CustomPaint(
                                    size: const Size(210, 210),
                                    painter: _QrCodeSimuladoPainter(
                                      seed: '$paymentId|$payload',
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Pix Copia e Cola (payload real do Asaas)
                      if (payload.isNotEmpty) ...[
                        const Text(
                          'Pix Copia e Cola',
                          style: TextStyle(
                            color: _texto,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _creme,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _borda),
                          ),
                          child: Text(
                            payload,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textoSuave,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: payload));
                              HapticFeedback.lightImpact();
                              setSheetState(() => copiado = true);
                              Future.delayed(const Duration(seconds: 2), () {
                                if (sheetCtx.mounted) {
                                  setSheetState(() => copiado = false);
                                }
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  copiado ? _verdeSucesso : _verde,
                              side: BorderSide(
                                color: copiado
                                    ? _verdeSucesso
                                    : _verde.withValues(alpha: 0.4),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: Icon(
                              copiado
                                  ? Icons.check_rounded
                                  : Icons.copy_rounded,
                              size: 17,
                            ),
                            label: Text(
                              copiado ? 'Código copiado!' : 'Copiar código',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],

                      if (erroModal != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: Color(0xFFD9381E),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  erroModal!,
                                  style: const TextStyle(
                                    color: Color(0xFF991B1B),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                      SizedBox(
                        height: 52,
                        child: FilledButton(
                          onPressed: confirmando
                              ? null
                              : () async {
                                  HapticFeedback.mediumImpact();
                                  setSheetState(() {
                                    confirmando = true;
                                    erroModal = null;
                                  });
                                  try {
                                    final confirmResp =
                                        await ConfirmAsaasPixCall.call(
                                      paymentId: paymentId,
                                    );
                                    if (!sheetCtx.mounted) return;
                                    if (!confirmResp.succeeded) {
                                      setSheetState(() {
                                        confirmando = false;
                                        erroModal = _extrairMensagemErroApi(
                                          confirmResp,
                                          'Não foi possível confirmar o Pix no Asaas. Tente novamente.',
                                        );
                                      });
                                      return;
                                    }

                                    final orderResp =
                                        await CreateOrderCall.call(
                                      userId: userId,
                                      itemsJson: itemsJsonStr,
                                      total: totalReais,
                                      address: enderecoFinal,
                                      paymentMethod: 'Pix',
                                      status: 'Pago',
                                      asaasPaymentId: paymentId,
                                    );
                                    if (!sheetCtx.mounted) return;
                                    if (!orderResp.succeeded) {
                                      setSheetState(() {
                                        confirmando = false;
                                        erroModal = _extrairMensagemErroApi(
                                          orderResp,
                                          'Pix confirmado, mas houve erro ao salvar o pedido. Tente novamente.',
                                        );
                                      });
                                      return;
                                    }

                                    final xanoOrderId = orderResp.jsonBody
                                            is Map
                                        ? (orderResp.jsonBody['id'] ?? '')
                                            .toString()
                                            .trim()
                                        : '';

                                    Navigator.of(sheetCtx).pop();
                                    if (!mounted) return;
                                    _concluirPedidoLocalENavegar(
                                      context: context,
                                      estado: estado,
                                      itens: itens,
                                      totalFinalCentavos: totalFinalCentavos,
                                      enderecoFinal: enderecoFinal,
                                      formaSelecionada: formaSelecionada,
                                      cupomAplicado: cupomAplicado,
                                      asaasPaymentId: paymentId,
                                      xanoOrderId: xanoOrderId,
                                      statusPedido: 'Pago',
                                    );
                                  } catch (_) {
                                    if (!sheetCtx.mounted) return;
                                    setSheetState(() {
                                      confirmando = false;
                                      erroModal =
                                          'Sem conexão ao confirmar o pagamento. Tente novamente.';
                                    });
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: _verde,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          child: confirmando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Confirmar pagamento',
                                  style: TextStyle(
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
          },
        );
      },
    );
  }

  void _concluirPedidoLocalENavegar({
    required BuildContext context,
    required FFAppState estado,
    required List<Map<String, dynamic>> itens,
    required int totalFinalCentavos,
    required String enderecoFinal,
    required String formaSelecionada,
    required String cupomAplicado,
    required String asaasPaymentId,
    required String xanoOrderId,
    required String statusPedido,
  }) {
    final agora = DateTime.now();
    final numero = xanoOrderId.isNotEmpty
        ? '#SM-$xanoOrderId'
        : '#SM-${(1000 + (agora.millisecondsSinceEpoch % 9000)).toString()}';
    final codigoEntrega = estado.gerarCodigoEntregaDoUsuario();
    final resumoItens =
        itens.map((i) => '${i['quantidade']}x ${i['nome']}').join(', ');
    final qtdTotalItens = itens.fold<int>(
      0,
      (soma, item) => soma + ((item['quantidade'] as int?) ?? 1),
    );

    final int confirmSeg = EntregaCalculator.segundosConfirmacaoLoja;
    final int preparoSeg =
        EntregaCalculator.calcularSegundosPreparo(qtdTotalItens);
    final int durBaseTrajetoSeg = estado.entregaDuracaoTrajetoBaseSegundos;
    final int durTransTrajetoSeg = estado.entregaDuracaoTrajetoTransitoSegundos;
    final int duracaoTotalSeg = confirmSeg + preparoSeg + durTransTrajetoSeg;
    final int tempoEstimadoMinutos =
        (duracaoTotalSeg / 60.0).ceil().clamp(10, 120);
    final bool transitoIntenso = estado.entregaTransitoIntenso ||
        (durBaseTrajetoSeg > 0 &&
            durTransTrajetoSeg > (durBaseTrajetoSeg * 1.15));

    final restauranteLatLng = LatLng(-23.5756, -46.6423);
    final clienteLatLng = LatLng(
      estado.entregaDestinoLat ?? -23.5614,
      estado.entregaDestinoLng ?? -46.6559,
    );

    final uidAtual = currentUserUid.trim();
    final novoPedido = {
      'id': xanoOrderId.isNotEmpty
          ? xanoOrderId
          : agora.millisecondsSinceEpoch.toString(),
      if (xanoOrderId.isNotEmpty) 'xano_order_id': xanoOrderId,
      if (asaasPaymentId.isNotEmpty) 'asaas_payment_id': asaasPaymentId,
      'user_uid': uidAtual,
      'numero': numero,
      'codigo_entrega': codigoEntrega,
      'created_at': agora.millisecondsSinceEpoch,
      'data_formatada': dateTimeFormat('dd/MM/yyyy HH:mm', agora),
      'tempo_estimado_minutos': tempoEstimadoMinutos,
      'distancia_km': estado.entregaDistanciaKm,
      'duracao_segundos': duracaoTotalSeg,
      'qtd_itens': qtdTotalItens,
      'restaurante_lat': restauranteLatLng.latitude,
      'restaurante_lng': restauranteLatLng.longitude,
      'cliente_lat': clienteLatLng.latitude,
      'cliente_lng': clienteLatLng.longitude,
      'itens': itens.map((e) => Map<String, dynamic>.from(e)).toList(),
      'resumo_itens': resumoItens,
      'total': totalFinalCentavos / 100.0,
      'forma_pagamento': formaSelecionada,
      'endereco': enderecoFinal,
      'tipo_entrega': _retirada ? 'retirada' : 'entrega',
      'gorjeta': _gorjetaCentavos / 100.0,
      'talheres': _incluirTalheres,
      if (_cpfNota.trim().isNotEmpty) 'cpf_nota': _cpfNota.trim(),
      'cupom_usado': cupomAplicado,
      'status': statusPedido,
    };

    final pedidosAtualizados = [
      novoPedido,
      ...estado.pedidosUsuario.whereType<Map>().map(
            (e) => Map<String, dynamic>.from(e),
          ),
    ];

    final usados = estado.cuponsUtilizados
        .map((c) => c.trim().toUpperCase())
        .where((c) => c.isNotEmpty)
        .toList();
    if (cupomAplicado.isNotEmpty && !usados.contains(cupomAplicado)) {
      usados.add(cupomAplicado);
    }

    final horarioPrevisto = dateTimeFormat(
      'HH:mm',
      agora.add(Duration(seconds: duracaoTotalSeg)),
    );

    estado.update(() {
      estado.pedidosUsuario = pedidosAtualizados;
      estado.cuponsUtilizados = usados;
      estado.jaFezPrimeiraCompra = true;
      estado.cupomCodigo = '';
      estado.cupomPercentual = 0.0;
      estado.carrinhoItens = [];
    });
    estado.adicionarPedidoAtivo({
      'id': numero,
      if (xanoOrderId.isNotEmpty) 'xano_order_id': xanoOrderId,
      if (asaasPaymentId.isNotEmpty) 'asaas_payment_id': asaasPaymentId,
      'user_uid': uidAtual,
      'pedidoId': numero,
      'status': 'Confirmado',
      'codigoEntrega': codigoEntrega,
      'distanciaKm': estado.entregaDistanciaKm,
      'qtdItens': qtdTotalItens,
      'confirmacaoSegundos': confirmSeg,
      'preparoSegundos': preparoSeg,
      'duracaoBaseTrajetoSegundos': durBaseTrajetoSeg,
      'duracaoTransitoTrajetoSegundos': durTransTrajetoSeg,
      'duracaoSegundos': duracaoTotalSeg,
      'transitoIntenso': transitoIntenso,
      'horarioPrevisto': horarioPrevisto,
      'itensResumo': resumoItens,
      'enderecoEntrega': enderecoFinal,
      'clienteLat': clienteLatLng.latitude,
      'clienteLng': clienteLatLng.longitude,
      'metodoPagamento': formaSelecionada,
      'timestamp': agora.millisecondsSinceEpoch,
      'timestampInicio': agora.millisecondsSinceEpoch,
      'tempoEstimadoMinutos': tempoEstimadoMinutos,
      'valorTotal': totalFinalCentavos / 100.0,
      'total': totalFinalCentavos / 100.0,
      'dataHora': dateTimeFormat('dd/MM/yyyy HH:mm', agora),
      'progressoRota': 0.0,
    });

    unawaited(
      OrderNotificationService.instance.agendarNotificacoesPedido(
        pedidoId: numero,
        codigoEntrega: codigoEntrega,
        createdAt: agora,
      ),
    );

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    context.goNamed('HomePage');
    context.pushNamed(
      'ConfirmacaoPagamento',
      queryParameters: {
        'metodoPagamento': serializeParam(
          formaSelecionada,
          ParamType.String,
        ),
        'numeroPedido': serializeParam(
          numero,
          ParamType.String,
        ),
        'restauranteLatLng': serializeParam(
          restauranteLatLng,
          ParamType.LatLng,
        ),
        'clienteLatLng': serializeParam(
          clienteLatLng,
          ParamType.LatLng,
        ),
        'pedidoCriadoEm': serializeParam(
          agora,
          ParamType.DateTime,
        ),
        'tempoEstimadoMinutos': serializeParam(
          tempoEstimadoMinutos,
          ParamType.int,
        ),
      }.withoutNulls,
    );
  }

  Widget _cartaoBloco({required Widget child, EdgeInsets? padding}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _radioCirculo(bool selecionado) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selecionado ? _verde : Colors.white,
        border: Border.all(
          color: selecionado ? _verde : const Color(0xFFD1D5DB),
          width: selecionado ? 1.5 : 1.6,
        ),
      ),
      child: selecionado
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
          : null,
    );
  }

  String _formatarCpf(String raw) {
    final d = raw.replaceAll(RegExp(r'\D'), '');
    final lim = d.length > 11 ? d.substring(0, 11) : d;
    if (lim.length <= 3) return lim;
    if (lim.length <= 6) return '${lim.substring(0, 3)}.${lim.substring(3)}';
    if (lim.length <= 9) {
      return '${lim.substring(0, 3)}.${lim.substring(3, 6)}.${lim.substring(6)}';
    }
    return '${lim.substring(0, 3)}.${lim.substring(3, 6)}.${lim.substring(6, 9)}-${lim.substring(9)}';
  }

  Future<void> _abrirModalGorjetaOutros(BuildContext context) async {
    final valorAtual = _gorjetaOutrosAtiva && _gorjetaCentavos > 0
        ? (_gorjetaCentavos / 100.0).toStringAsFixed(2).replaceAll('.', ',')
        : '';
    final ctrl = TextEditingController(text: valorAtual);
    String? erro;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final viewInsets = MediaQuery.of(sheetCtx).viewInsets.bottom;
            final safeBottom = MediaQuery.of(sheetCtx).padding.bottom;
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                viewInsets + safeBottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const Text(
                    'Outro valor de gorjeta',
                    style: TextStyle(
                      color: _texto,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '100% do valor vai direto para o entregador.',
                    style: TextStyle(
                      color: _textoSuave,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      color: _texto,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      prefixText: 'R\$ ',
                      prefixStyle: const TextStyle(
                        color: _verde,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                      hintText: 'Ex.: 7,00',
                      errorText: erro,
                      filled: true,
                      fillColor: _creme,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: _verde, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (_gorjetaCentavos > 0) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _gorjetaCentavos = 0;
                                _gorjetaOutrosAtiva = false;
                              });
                              Navigator.of(sheetCtx).pop();
                            },
                            child: const Text('Sem gorjeta'),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final limpo = ctrl.text
                                .trim()
                                .replaceAll('R\$', '')
                                .replaceAll(' ', '')
                                .replaceAll(',', '.');
                            final numVal = double.tryParse(limpo);
                            if (numVal == null || numVal < 0.50 || numVal > 200) {
                              setSheetState(() {
                                erro = 'Informe um valor entre R\$ 0,50 e R\$ 200,00.';
                              });
                              return;
                            }
                            setState(() {
                              _gorjetaCentavos = (numVal * 100).round();
                              _gorjetaOutrosAtiva = true;
                            });
                            Navigator.of(sheetCtx).pop();
                          },
                          child: const Text('Confirmar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    ctrl.dispose();
  }

  Future<void> _abrirModalCpfNota(BuildContext context) async {
    final ctrl = TextEditingController(text: _cpfNota);
    String? erro;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final viewInsets = MediaQuery.of(sheetCtx).viewInsets.bottom;
            final safeBottom = MediaQuery.of(sheetCtx).padding.bottom;
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                viewInsets + safeBottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1D5DB),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const Text(
                    'CPF na nota',
                    style: TextStyle(
                      color: _texto,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Opcional • Será incluído no cupom fiscal do pedido.',
                    style: TextStyle(
                      color: _textoSuave,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                    onChanged: (v) {
                      final fmt = _formatarCpf(v);
                      if (fmt != ctrl.text) {
                        ctrl.value = TextEditingValue(
                          text: fmt,
                          selection: TextSelection.collapsed(offset: fmt.length),
                        );
                      }
                      if (erro != null) {
                        setSheetState(() => erro = null);
                      }
                    },
                    style: const TextStyle(
                      color: _texto,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      hintText: '000.000.000-00',
                      prefixIcon: const Icon(
                        Icons.badge_outlined,
                        color: _verde,
                        size: 20,
                      ),
                      errorText: erro,
                      filled: true,
                      fillColor: _creme,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: _verde, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (_cpfNota.isNotEmpty) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() => _cpfNota = '');
                              Navigator.of(sheetCtx).pop();
                            },
                            child: const Text('Remover'),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final dig = ctrl.text.replaceAll(RegExp(r'\D'), '');
                            if (dig.isEmpty) {
                              setState(() => _cpfNota = '');
                              Navigator.of(sheetCtx).pop();
                              return;
                            }
                            if (dig.length != 11) {
                              setSheetState(() {
                                erro = 'Digite os 11 números do CPF.';
                              });
                              return;
                            }
                            setState(() => _cpfNota = _formatarCpf(dig));
                            Navigator.of(sheetCtx).pop();
                          },
                          child: const Text('Salvar CPF'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    ctrl.dispose();
  }

  Widget _cardEntregaRetirada({
    required BuildContext context,
    required FFAppState estado,
    required String enderecoFormatado,
    required bool foraArea,
  }) {
    Widget aba(String label, bool ativa, VoidCallback onTap) {
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: ativa ? _verde : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: ativa ? Colors.white : _textoSuave,
                fontSize: 13.5,
                fontWeight: ativa ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return _cartaoBloco(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Abas Entrega | Retirada
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _creme,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                aba(
                  'Entrega',
                  !_retirada,
                  () => setState(() => _retirada = false),
                ),
                aba(
                  'Retirada',
                  _retirada,
                  () => setState(() => _retirada = true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Endereço com seta >
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _retirada
                ? null
                : () => _abrirSeletorEndereco(context, estado),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _verde.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _retirada
                          ? Icons.storefront_rounded
                          : Icons.location_on_rounded,
                      color: _verde,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _retirada ? 'Retirar na cozinha' : 'Entregar em',
                          style: const TextStyle(
                            color: _textoSuave,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _retirada
                              ? 'Sabor Local • Rua Cubatão, 726 - Vila Mariana'
                              : enderecoFormatado,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _texto,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!_retirada) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF9CA3AF),
                      size: 22,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Tempo estimado de chegada
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: _verde,
                size: 16,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  _retirada
                      ? 'Pronto para retirada em 15–20 min • Sem taxa'
                      : (estado.entregaCalculando
                          ? 'Calculando tempo estimado de chegada...'
                          : 'Chegada estimada: ${estado.entregaFaixaTempo} (${estado.entregaDistanciaTexto})'),
                  style: const TextStyle(
                    color: _texto,
                    fontSize: 12.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Aviso interno em dourado suave (#FFF8EB) ou alerta sem endereço / fora de área
          if (!_retirada && !_temEnderecoValido(estado))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: Color(0xFFD9381E),
                    size: 17,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Selecione ou cadastre um endereço de entrega antes de finalizar o pedido.',
                      style: TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (!_retirada && foraArea)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_off_rounded,
                    color: Color(0xFFD9381E),
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Fora da área de entrega (${estado.entregaDistanciaTexto} • Máx. 25 km). Toque no endereço para trocar ou escolha Retirada.',
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: _avisoDouradoBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: _dourado,
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _retirada
                          ? 'Apresente o número do pedido no balcão do Sabor Local para retirar.'
                          : 'Confira o endereço e informe o código de 4 dígitos ao entregador na chegada.',
                      style: const TextStyle(
                        color: Color(0xFF78510B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cardPagamentoResumo({
    required BuildContext context,
    required FFAppState estado,
    required List<Map> cartoes,
    required Map<String, dynamic>? cartaoAtivo,
    required int totalFinalCentavos,
  }) {
    final modo = _modoPagamentoAtivo(estado, cartoes);
    final ehPix = modo == 'pix';
    final ehEntregaDinheiro = modo == 'entrega_dinheiro';

    Widget iconeMetodo;
    String tituloMetodo;
    String subtituloMetodo;

    if (modo == 'pix') {
      iconeMetodo = Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFFCCFBF1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.pix_rounded,
          color: Color(0xFF0D9488),
          size: 20,
        ),
      );
      tituloMetodo = 'Pix';
      subtituloMetodo = 'QR Code gerado ao finalizar';
    } else if (modo == 'entrega_cartao') {
      iconeMetodo = Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _dourado.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.point_of_sale_rounded,
          color: _verde,
          size: 20,
        ),
      );
      tituloMetodo = 'Cartão na entrega';
      subtituloMetodo = 'Maquininha com o entregador';
    } else if (modo == 'entrega_dinheiro') {
      iconeMetodo = Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _dourado.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.payments_outlined,
          color: _verde,
          size: 20,
        ),
      );
      tituloMetodo = 'Dinheiro na entrega';
      subtituloMetodo = 'Pague ao receber seu pedido';
    } else if (cartaoAtivo != null) {
      final band = (cartaoAtivo['bandeira']?.toString() ?? 'CARTÃO');
      final ult4 = (cartaoAtivo['ultimos4']?.toString() ?? '0000');
      final mod =
          (cartaoAtivo['modalidade']?.toString() ?? 'CRÉDITO').toUpperCase();
      iconeMetodo = _iconeBandeiraCartao(band);
      tituloMetodo = '$band •••• $ult4';
      subtituloMetodo =
          mod == 'DÉBITO' ? 'Cartão de débito' : 'Cartão de crédito';
    } else {
      iconeMetodo = Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFFCCFBF1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.pix_rounded,
          color: Color(0xFF0D9488),
          size: 20,
        ),
      );
      tituloMetodo = 'Pix';
      subtituloMetodo = 'QR Code gerado ao finalizar';
    }

    Future<void> abrirMetodos() async {
      HapticFeedback.selectionClick();
      await context.pushNamed(
        'Pagamento',
        queryParameters: {
          'apenasCadastro': serializeParam(true, ParamType.bool),
        }.withoutNulls,
      );
      if (mounted) {
        _carregarCartoesSalvosXano();
      }
    }

    return _cartaoBloco(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pagamento',
                style: TextStyle(
                  color: _texto,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: abrirMetodos,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ver tudo',
                        style: TextStyle(
                          color: _verde,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: _verde,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: abrirMetodos,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: _creme,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  iconeMetodo,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tituloMetodo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _texto,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtituloMetodo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _textoSuave,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _radioCirculo(true),
                ],
              ),
            ),
          ),
          if (cartoes.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'Cartões salvos',
              style: TextStyle(
                color: _textoSuave,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            ...cartoes.map((c) {
              final id = c['id']?.toString() ?? '';
              final band = (c['bandeira']?.toString() ?? 'CARTÃO');
              final ult4 = (c['ultimos4']?.toString() ?? '0000');
              final selecionado =
                  modo == 'cartao' && cartaoAtivo?['id']?.toString() == id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    estado.selecionarFormaPagamento('cartao', cartaoId: id);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: selecionado
                          ? const Color(0xFFF2F7F2)
                          : _creme,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selecionado
                            ? _verde.withValues(alpha: 0.45)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        _iconeBandeiraCartao(band),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$band •••• $ult4',
                            style: const TextStyle(
                              color: _texto,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        Icon(
                          selecionado
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: selecionado
                              ? _verde
                              : const Color(0xFFD1D5DB),
                          size: 19,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
          if (ehPix) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.qr_code_2_rounded,
                    color: _verdeSucesso,
                    size: 17,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ao tocar em Pagar, geramos seu QR Code e Pix Copia e Cola na hora.',
                      style: TextStyle(
                        color: _verde,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (ehEntregaDinheiro) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _trocoController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (v) {
                final vazio = v.trim().isEmpty;
                if (_semTroco != vazio) setState(() => _semTroco = vazio);
              },
              style: const TextStyle(
                color: _texto,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                prefixText: 'Troco p/ R\$ ',
                prefixStyle: const TextStyle(
                  color: _verde,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                hintText: 'Opcional (ex.: 50,00)',
                hintStyle: const TextStyle(color: _textoSuave, fontSize: 12.5),
                filled: true,
                fillColor: _creme,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(11),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cardGorjeta(BuildContext context) {
    Widget chipGorjeta({
      required String label,
      required bool selecionado,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 40,
            decoration: BoxDecoration(
              color: selecionado ? _verde : _creme,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selecionado ? Colors.white : _texto,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      );
    }

    final labelOutros = _gorjetaOutrosAtiva && _gorjetaCentavos > 0
        ? widget.reais(_gorjetaCentavos)
        : 'Outros';

    return _cartaoBloco(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.volunteer_activism_rounded, color: _dourado, size: 19),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Alegre o dia de quem entrega',
                  style: TextStyle(
                    color: _texto,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            '100% da gorjeta vai direto para o entregador parceiro.',
            style: TextStyle(
              color: _textoSuave,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              chipGorjeta(
                label: 'R\$1,00',
                selecionado: !_gorjetaOutrosAtiva && _gorjetaCentavos == 100,
                onTap: () => setState(() {
                  _gorjetaOutrosAtiva = false;
                  _gorjetaCentavos = _gorjetaCentavos == 100 ? 0 : 100;
                }),
              ),
              const SizedBox(width: 8),
              chipGorjeta(
                label: 'R\$3,00',
                selecionado: !_gorjetaOutrosAtiva && _gorjetaCentavos == 300,
                onTap: () => setState(() {
                  _gorjetaOutrosAtiva = false;
                  _gorjetaCentavos = _gorjetaCentavos == 300 ? 0 : 300;
                }),
              ),
              const SizedBox(width: 8),
              chipGorjeta(
                label: 'R\$5,00',
                selecionado: !_gorjetaOutrosAtiva && _gorjetaCentavos == 500,
                onTap: () => setState(() {
                  _gorjetaOutrosAtiva = false;
                  _gorjetaCentavos = _gorjetaCentavos == 500 ? 0 : 500;
                }),
              ),
              const SizedBox(width: 8),
              chipGorjeta(
                label: labelOutros,
                selecionado: _gorjetaOutrosAtiva && _gorjetaCentavos > 0,
                onTap: () => _abrirModalGorjetaOutros(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardInformacoesAdicionais() {
    return _cartaoBloco(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Informações adicionais',
            style: TextStyle(
              color: _texto,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _incluirTalheres = !_incluirTalheres);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _incluirTalheres,
                      activeColor: _verde,
                      checkColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      side: const BorderSide(
                        color: Color(0xFFD1D5DB),
                        width: 1.6,
                      ),
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() => _incluirTalheres = v ?? true);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Talheres',
                          style: TextStyle(
                            color: _texto,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Enviar talheres descartáveis e guardanapos',
                          style: TextStyle(
                            color: _textoSuave,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardCpfNota(BuildContext context) {
    return _cartaoBloco(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.selectionClick();
            _abrirModalCpfNota(context);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _creme,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: _verde,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CPF na nota',
                        style: TextStyle(
                          color: _texto,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        _cpfNota.isEmpty ? 'Opcional' : _cpfNota,
                        style: TextStyle(
                          color: _cpfNota.isEmpty ? _textoSuave : _verde,
                          fontSize: 12,
                          fontWeight: _cpfNota.isEmpty
                              ? FontWeight.w500
                              : FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF9CA3AF),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _secaoPagamentoModerna({
    required BuildContext context,
    required FFAppState estado,
    required List<Map> cartoes,
    required Map<String, dynamic>? cartaoAtivo,
    required int totalFinalCentavos,
  }) {
    final modo = _modoPagamentoAtivo(estado, cartoes);
    final ehPix = modo == 'pix';
    final ehCartao = modo == 'cartao';
    final ehEntrega =
        modo == 'entrega_cartao' || modo == 'entrega_dinheiro';
    final ehEntregaDinheiro = modo == 'entrega_dinheiro';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 10),
          child: Text(
            'Forma de pagamento',
            style: TextStyle(
              color: _texto,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),

        // 1. PIX — Card moderno com selo "Aprovação instantânea" + Copia e Cola
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ehPix ? _verde : Colors.transparent,
              width: ehPix ? 1.5 : 0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: ehPix ? 0.06 : 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                HapticFeedback.selectionClick();
                estado.selecionarFormaPagamento('pix');
              },
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _verde.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.pix_rounded,
                            color: _verde,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Pix',
                                    style: TextStyle(
                                      color: _texto,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECFDF3),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: const Text(
                                        'Aprovação instantânea',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: _verdeSucesso,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Copia e Cola com liberação imediata',
                                style: TextStyle(
                                  color: _textoSuave,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _radioCirculo(ehPix),
                      ],
                    ),
                    if (ehPix) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _creme,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.qr_code_2_rounded,
                              size: 17,
                              color: _verde,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'O QR Code real e o Pix Copia e Cola serão gerados ao tocar em Pagar.',
                                style: TextStyle(
                                  color: _textoSuave,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        // 2. CARTÃO DE CRÉDITO / DÉBITO — Lista limpa de cartões salvos + adição rápida
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ehCartao ? _verde : Colors.transparent,
              width: ehCartao ? 1.5 : 0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: ehCartao ? 0.06 : 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    if (cartoes.isNotEmpty) {
                      final primeiroId =
                          (cartaoAtivo?['id'] ?? cartoes.first['id'])
                              ?.toString();
                      estado.selecionarFormaPagamento(
                        'cartao',
                        cartaoId: primeiroId,
                      );
                    } else {
                      context.pushNamed(
                        'Pagamento',
                        queryParameters: {
                          'apenasCadastro':
                              serializeParam(true, ParamType.bool),
                        }.withoutNulls,
                      );
                    }
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _verde.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.credit_card_rounded,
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
                              'Cartão de Crédito / Débito',
                              style: TextStyle(
                                color: _texto,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              cartoes.isEmpty
                                  ? 'Adicione um cartão para pagar pelo app'
                                  : '${cartoes.length} ${cartoes.length == 1 ? 'cartão salvo' : 'cartões salvos'}',
                              style: const TextStyle(
                                color: _textoSuave,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _radioCirculo(ehCartao && cartoes.isNotEmpty),
                    ],
                  ),
                ),
                if (cartoes.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...cartoes.map((c) {
                    final id = c['id']?.toString() ?? '';
                    final mod =
                        (c['modalidade']?.toString() ?? 'CRÉDITO').toUpperCase();
                    final etiquetaMod = mod == 'DÉBITO' ? 'Débito' : 'Crédito';
                    final band = c['bandeira']?.toString() ?? 'CARTÃO';
                    final ult4 = c['ultimos4']?.toString() ?? '0000';
                    final selecionado =
                        ehCartao && cartaoAtivo?['id']?.toString() == id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          estado.selecionarFormaPagamento(
                            'cartao',
                            cartaoId: id,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: selecionado
                                ? const Color(0xFFF2F7F2)
                                : _creme,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selecionado
                                  ? _verde.withValues(alpha: 0.45)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              _iconeBandeiraCartao(band),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      '•••• $ult4',
                                      style: const TextStyle(
                                        color: _texto,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.3,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        etiquetaMod,
                                        style: const TextStyle(
                                          color: _textoSuave,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selecionado
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: selecionado
                                    ? _verde
                                    : const Color(0xFFD1D5DB),
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ] else
                  const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.pushNamed(
                      'Pagamento',
                      queryParameters: {
                        'apenasCadastro': serializeParam(true, ParamType.bool),
                      }.withoutNulls,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _creme,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_card_rounded,
                          color: _verde,
                          size: 17,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Adicionar novo cartão',
                          style: TextStyle(
                            color: _verde,
                            fontSize: 13,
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
        ),

        // 3. PAGAMENTO NA ENTREGA — Cartão (maquininha) ou Dinheiro com campo de troco opcional
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ehEntrega ? _verde : Colors.transparent,
              width: ehEntrega ? 1.5 : 0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: ehEntrega ? 0.06 : 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                HapticFeedback.selectionClick();
                if (!ehEntrega) {
                  estado.selecionarFormaPagamento('entrega_cartao');
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _dourado.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.point_of_sale_rounded,
                            color: _verde,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pagamento na entrega',
                                style: TextStyle(
                                  color: _texto,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Cartão (maquininha) ou Dinheiro',
                                style: TextStyle(
                                  color: _textoSuave,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _radioCirculo(ehEntrega),
                      ],
                    ),
                    if (ehEntrega) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                estado.selecionarFormaPagamento(
                                  'entrega_cartao',
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: !ehEntregaDinheiro
                                      ? _verde
                                      : _creme,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.point_of_sale_rounded,
                                      size: 16,
                                      color: !ehEntregaDinheiro
                                          ? Colors.white
                                          : _texto,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Maquininha',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: !ehEntregaDinheiro
                                              ? Colors.white
                                              : _texto,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                estado.selecionarFormaPagamento(
                                  'entrega_dinheiro',
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: ehEntregaDinheiro ? _verde : _creme,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.payments_outlined,
                                      size: 16,
                                      color: ehEntregaDinheiro
                                          ? Colors.white
                                          : _texto,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Dinheiro',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: ehEntregaDinheiro
                                              ? Colors.white
                                              : _texto,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (ehEntregaDinheiro) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Precisa de troco para quanto?',
                          style: TextStyle(
                            color: _texto,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _trocoController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (v) {
                            final vazio = v.trim().isEmpty;
                            if (_semTroco != vazio) {
                              setState(() => _semTroco = vazio);
                            }
                          },
                          style: const TextStyle(
                            color: _texto,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            prefixText: 'R\$ ',
                            prefixStyle: const TextStyle(
                              color: _verde,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                            hintText: 'Ex.: 50,00 ou 100,00 (opcional)',
                            hintStyle: const TextStyle(
                              color: _textoSuave,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                            filled: true,
                            fillColor: _creme,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 11,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(11),
                              borderSide: const BorderSide(
                                color: _verde,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _semTroco = true;
                                _trocoController.clear();
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _semTroco
                                    ? _verde.withValues(alpha: 0.10)
                                    : _creme,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _semTroco
                                        ? Icons.check_circle_rounded
                                        : Icons.circle_outlined,
                                    size: 14,
                                    color: _semTroco ? _verde : _textoSuave,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Não preciso de troco',
                                    style: TextStyle(
                                      color: _semTroco ? _verde : _textoSuave,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return AnimatedBuilder(
      animation: estado,
      builder: (context, _) {
        final itens =
            estado.carrinhoItens.whereType<Map<String, dynamic>>().toList();
        if (itens.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _borda),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_bag_outlined,
                        size: 42, color: _terracota),
                    const SizedBox(height: 10),
                    const Text(
                      'Seu carrinho está vazio.',
                      style: TextStyle(
                        color: _textoSuave,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Escolha pratos e bebidas artesanais para continuar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF6B655D),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.pushNamed('cardapio'),
                      icon: const Icon(Icons.restaurant_menu_rounded, size: 18),
                      label: const Text('Ir para o cardápio'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => context.goNamed('HomePage'),
                      child: const Text('Voltar à Home'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final subtotal = itens.fold<int>(
          0,
          (soma, item) =>
              soma +
              ((item['precoCentavos'] as int?) ?? 0) *
                  ((item['quantidade'] as int?) ?? 1),
        );
        final totalQtdItens = itens.fold<int>(
          0,
          (soma, item) => soma + ((item['quantidade'] as int?) ?? 1),
        );
        final foraArea = !_retirada && estado.entregaForaDeArea;
        final freteBaseCentavos = estado.entregaTaxaBaseCentavos;
        final freteCentavos = _retirada
            ? 0
            : estado.taxaEntregaCentavosParaSubtotal(subtotal);
        final economiaFrete =
            (!_retirada && !foraArea && freteCentavos == 0)
                ? freteBaseCentavos
                : 0;
        final usados =
            estado.cuponsUtilizados.map((c) => c.trim().toUpperCase()).toSet();
        final cupomAtual = estado.cupomCodigo.trim().toUpperCase();
        final bloqueadoPrimeiraCompra =
            cupomAtual == 'BEMVINDO50' && estado.jaFezPrimeiraCompra;
        final cupomAtivo = cupomAtual.isNotEmpty &&
            !usados.contains(cupomAtual) &&
            !bloqueadoPrimeiraCompra;
        final pctCupom =
            cupomAtivo ? estado.cupomPercentual.clamp(0.0, 100.0) : 0.0;
        final descontoCentavos = (subtotal * (pctCupom / 100.0)).round();
        final economiaTotal = descontoCentavos + economiaFrete;
        final totalFinalCentavos =
            (subtotal - descontoCentavos).clamp(0, 999999999) +
                freteCentavos +
                _gorjetaCentavos;

        final melhor = widget.melhorCupom(subtotal);
        final melhorCod = melhor?['codigo']?.toString() ?? '';
        final melhorPct = (melhor?['percentual'] as double?) ?? 0.0;
        final melhorEconomia = (subtotal * (melhorPct / 100.0)).round();

        final enderecosLista = _enderecos(estado);
        final idxSegura = _indiceEnderecoAtivo(enderecosLista);
        final enderecoFormatado = enderecosLista.isEmpty
            ? 'Nenhum endereço cadastrado — toque para adicionar'
            : _formatarEndereco(enderecosLista[idxSegura]);

        final cartoes = estado.cartoesSalvos.whereType<Map>().toList();
        final cartaoAtivo = _cartaoAtivo(estado, cartoes);

        return LayoutBuilder(
          builder: (context, constraints) {
            final media = MediaQuery.sizeOf(context);
            final bottomInset = MediaQuery.paddingOf(context).bottom;
            final largura =
                constraints.maxWidth.isFinite && constraints.maxWidth > 0
                    ? constraints.maxWidth
                    : media.width;
            final alturaBruta =
                constraints.maxHeight.isFinite && constraints.maxHeight > 0
                    ? constraints.maxHeight
                    : (media.height - 96);
            final alturaTotal = alturaBruta < 300.0 ? 300.0 : alturaBruta;
            final double alturaRodape = 76.0 + bottomInset;
            final alturaScroll = (alturaTotal - alturaRodape) < 180.0
                ? 180.0
                : (alturaTotal - alturaRodape);

            return SizedBox(
              width: largura,
              height: alturaTotal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: largura,
                    height: alturaScroll,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Card 1 — Entrega / Retirada
                          _cardEntregaRetirada(
                            context: context,
                            estado: estado,
                            enderecoFormatado: enderecoFormatado,
                            foraArea: foraArea,
                          ),

                          // Card 2 — Pagamento (Ver tudo > + método selecionado com radio ativo)
                          _cardPagamentoResumo(
                            context: context,
                            estado: estado,
                            cartoes: cartoes,
                            cartaoAtivo: cartaoAtivo,
                            totalFinalCentavos: totalFinalCentavos,
                          ),

                          // Card 3 — Resumo do pedido + Economize hoje + Detalhes das taxas
                          _cartaoBloco(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Resumo do pedido',
                                      style: TextStyle(
                                        color: _verde,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      '$totalQtdItens ${totalQtdItens == 1 ? 'item' : 'itens'}',
                                      style: const TextStyle(
                                        color: _terracota,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  itemCount: itens.length,
                                  separatorBuilder: (_, __) =>
                                      const Divider(height: 14, color: _borda),
                                  itemBuilder: (_, idx) {
                                    final item = itens[idx];
                                    final qtd =
                                        (item['quantidade'] as int?) ?? 1;
                                    final precoUnit =
                                        (item['precoCentavos'] as int?) ?? 0;
                                    final img =
                                        item['url_imagem']?.toString() ?? '';
                                    final obs =
                                        item['observacao']?.toString().trim() ??
                                            '';
                                    return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          child: img.isNotEmpty
                                              ? CachedNetworkImage(
                                                  imageUrl: img,
                                                  width: 52,
                                                  height: 52,
                                                  fit: BoxFit.cover,
                                                  errorWidget: (_, __, ___) =>
                                                      Container(
                                                    width: 52,
                                                    height: 52,
                                                    color: _cremeSurface,
                                                    child: const Icon(
                                                      Icons.restaurant,
                                                      color: _terracota,
                                                      size: 22,
                                                    ),
                                                  ),
                                                )
                                              : Container(
                                                  width: 52,
                                                  height: 52,
                                                  color: _cremeSurface,
                                                  child: const Icon(
                                                    Icons.restaurant,
                                                    color: _terracota,
                                                    size: 22,
                                                  ),
                                                ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${qtd}x ${item['nome']}',
                                                style: const TextStyle(
                                                  color: _verde,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              if (obs.isNotEmpty) ...[
                                                const SizedBox(height: 3),
                                                Text(
                                                  obs,
                                                  style: const TextStyle(
                                                    color: _textoSuave,
                                                    fontSize: 11.5,
                                                    height: 1.25,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          widget.reais(precoUnit * qtd),
                                          style: const TextStyle(
                                            color: _terracota,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const Divider(height: 24, color: _borda),

                                // Economize hoje (Cupons de desconto + botão dourado Aplicar)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Economize hoje',
                                      style: TextStyle(
                                        color: _texto,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    if (melhor != null &&
                                        (!cupomAtivo ||
                                            cupomAtual == melhorCod))
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _avisoDouradoBg,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.auto_awesome_rounded,
                                              color: _dourado,
                                              size: 12,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Melhor desconto',
                                              style: TextStyle(
                                                color: Color(0xFF9A6108),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _cremeSurface,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: _dourado.withValues(
                                              alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: const Icon(
                                          Icons.confirmation_number_rounded,
                                          color: _dourado,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: cupomAtivo
                                            ? Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '$cupomAtual • ${pctCupom.toInt()}% OFF',
                                                    style: const TextStyle(
                                                      color: _verde,
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                  Text(
                                                    'Economia de -${widget.reais(descontoCentavos)}',
                                                    style: const TextStyle(
                                                      color: _verdeSucesso,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                    'Cupons de desconto',
                                                    style: TextStyle(
                                                      color: _texto,
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                  Text(
                                                    melhor != null
                                                        ? '$melhorCod • Economize ${widget.reais(melhorEconomia)}'
                                                        : 'Toque para escolher ou digitar',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: _textoSuave,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        height: 34,
                                        child: FilledButton(
                                          onPressed: () =>
                                              widget.onAbrirSeletorCupons(
                                                  context, subtotal),
                                          style: FilledButton.styleFrom(
                                            backgroundColor: _dourado,
                                            foregroundColor: Colors.white,
                                            minimumSize: const Size(0, 34),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                          ),
                                          child: Text(
                                            cupomAtivo ? 'Trocar' : 'Aplicar',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const Divider(height: 24, color: _borda),

                                // Detalhes das taxas
                                const Text(
                                  'Detalhes das taxas',
                                  style: TextStyle(
                                    color: _texto,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Subtotal ($totalQtdItens ${totalQtdItens == 1 ? 'item' : 'itens'})',
                                      style: const TextStyle(
                                        color: _textoSuave,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      widget.reais(subtotal),
                                      style: const TextStyle(
                                        color: _texto,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (descontoCentavos > 0) ...[
                                  const SizedBox(height: 7),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Desconto ($cupomAtual)',
                                        style: const TextStyle(
                                          color: _verdeSucesso,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '- ${widget.reais(descontoCentavos)}',
                                        style: const TextStyle(
                                          color: _verdeSucesso,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 7),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _retirada
                                            ? 'Taxa de entrega (Retirada)'
                                            : (foraArea
                                                ? 'Taxa de entrega (Fora da área)'
                                                : 'Taxa de entrega (${estado.entregaDistanciaTexto})'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: _textoSuave,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    foraArea
                                        ? const Text(
                                            'Indisponível',
                                            style: TextStyle(
                                              color: Color(0xFFD9381E),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          )
                                        : (freteCentavos == 0
                                            ? Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (!_retirada) ...[
                                                    Text(
                                                      widget.reais(
                                                          freteBaseCentavos),
                                                      style: const TextStyle(
                                                        color:
                                                            Color(0xFF9CA3AF),
                                                        fontSize: 11.5,
                                                        decoration:
                                                            TextDecoration
                                                                .lineThrough,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                  ],
                                                  const Text(
                                                    'Grátis',
                                                    style: TextStyle(
                                                      color: _verdeSucesso,
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Text(
                                                widget.reais(freteCentavos),
                                                style: const TextStyle(
                                                  color: _texto,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  fontFeatures: [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              )),
                                  ],
                                ),
                                if (_gorjetaCentavos > 0) ...[
                                  const SizedBox(height: 7),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Gorjeta ao entregador',
                                        style: TextStyle(
                                          color: _textoSuave,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        widget.reais(_gorjetaCentavos),
                                        style: const TextStyle(
                                          color: _texto,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),

                          // Card 4 — Gorjeta (Alegre o dia de quem entrega)
                          _cardGorjeta(context),

                          // Card 5 — Informações adicionais (Checkbox Talheres marcado por padrão)
                          _cardInformacoesAdicionais(),

                          // Card 6 — CPF na nota (opcional)
                          _cardCpfNota(context),
                        ],
                      ),
                    ),
                  ),

                  // Barra fixa inferior Sabor Mineiro
                  SizedBox(
                    width: largura,
                    height: alturaRodape,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        12,
                        18,
                        bottomInset + 10,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: _borda)),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 14,
                            offset: Offset(0, -3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  widget.reais(totalFinalCentavos),
                                  style: const TextStyle(
                                    color: _texto,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  economiaTotal > 0
                                      ? 'Economizou ${widget.reais(economiaTotal)}'
                                      : 'Total do pedido',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: economiaTotal > 0
                                        ? _verdeSucesso
                                        : _textoSuave,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            height: 50,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: foraArea
                                    ? const Color(0xFF9CA3AF)
                                    : _verde,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(156, 50),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 28),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                              ),
                              onPressed: _processandoPagamento
                                  ? null
                                  : () => _pagarPedido(
                                        context: context,
                                        estado: estado,
                                        itens: itens,
                                        totalFinalCentavos: totalFinalCentavos,
                                        enderecoFormatado: enderecoFormatado,
                                        cupomAplicado:
                                            cupomAtivo ? cupomAtual : '',
                                      ),
                              child: _processandoPagamento
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.3,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      foraArea ? 'Trocar endereço' : 'Pagar',
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _AdicionalItem {
  const _AdicionalItem({
    required this.id,
    required this.nome,
    required this.precoCentavos,
    required this.icone,
    this.subtitulo,
    this.maxQtd = 3,
  });

  final String id;
  final String nome;
  final int precoCentavos;
  final IconData icone;
  final String? subtitulo;
  final int maxQtd;
}

enum _TipoProdutoPersonalizacao {
  bebidaIndustrializada,
  bebidaCafe,
  bebidaSucoNatural,
  sobremesa,
  porcao,
  feijoada,
  tropeiro,
  tutu,
  frangoQuiabo,
  vacaAtoladaCarne,
  bambaCaldo,
  combo,
  pratoGenerico,
}

class _ConfigPersonalizacaoPrato {
  const _ConfigPersonalizacaoPrato({
    required this.tipo,
    required this.preparoObrigatorio,
    required this.adicionais,
    required this.remover,
    required this.rotuloPorcao,
    required this.iconePorcao,
    required this.tituloSobre,
    this.tituloPreparo = 'Preparo',
    this.tituloAdicionar = 'Adicionar',
  });

  final _TipoProdutoPersonalizacao tipo;
  final List<_AdicionalItem> preparoObrigatorio;
  final List<_AdicionalItem> adicionais;
  final List<_AdicionalItem> remover;
  final String rotuloPorcao;
  final IconData iconePorcao;
  final String tituloSobre;
  final String tituloPreparo;
  final String tituloAdicionar;
}

class _MotorPersonalizacaoPrato {
  static String _norm(String s) {
    return s
        .toLowerCase()
        .replaceAll(RegExp(r'[áàâãä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[íìîï]'), 'i')
        .replaceAll(RegExp(r'[óòôõö]'), 'o')
        .replaceAll(RegExp(r'[úùûü]'), 'u')
        .replaceAll('ç', 'c');
  }

  static _TipoProdutoPersonalizacao classificar({
    required String nome,
    required String descricao,
    required String categoria,
  }) {
    final n = _norm(nome);
    final d = _norm(descricao);
    final c = _norm(categoria);
    final tudo = '$c $n $d';

    // 1. Bebidas industrializadas (refrigerantes, latas, águas, cervejas)
    const termosInd = [
      'refrigerante',
      'lata',
      'guarana',
      'coca',
      'pepsi',
      'fanta',
      'sprite',
      'agua',
      'cerveja',
      'long neck',
      'soda',
      'tonica',
      'h2oh',
      'energetico',
    ];
    if (termosInd.any((t) => n.contains(t) || c.contains(t))) {
      return _TipoProdutoPersonalizacao.bebidaIndustrializada;
    }

    // 2. Cafés
    const termosCafe = [
      'cafe',
      'cappuccino',
      'espresso',
      'expresso',
      'pingado',
      'chocolate quente',
    ];
    if (termosCafe.any((t) => n.contains(t) || c.contains(t))) {
      return _TipoProdutoPersonalizacao.bebidaCafe;
    }

    // 3. Sucos naturais, limonadas, vitaminas e chás
    const termosSuco = [
      'suco',
      'limonada',
      'vitamina',
      'cha ',
      'cha-',
      'mate',
      'drink',
      'bebida',
    ];
    if (c.contains('bebida') ||
        termosSuco.any((t) => n.contains(t) || c.contains(t))) {
      return _TipoProdutoPersonalizacao.bebidaSucoNatural;
    }

    // 4. Sobremesas e doces mineiros
    const termosDoce = [
      'sobremesa',
      'doce',
      'romeu',
      'julieta',
      'goiabada',
      'pudim',
      'brigadeiro',
      'bolo',
      'torta',
      'pave',
      'mousse',
      'sorvete',
      'cocada',
      'ambrosia',
    ];
    if (c.contains('sobrem') ||
        c.contains('doce') ||
        termosDoce.any((t) => n.contains(t))) {
      return _TipoProdutoPersonalizacao.sobremesa;
    }

    // 5. Combos
    if (c.contains('combo') || n.contains('combo')) {
      return _TipoProdutoPersonalizacao.combo;
    }

    // 6. Porções e petiscos
    const termosPorcao = [
      'porcao',
      'porcoes',
      'petisco',
      'entrada',
      'pao de queijo',
      'cesta',
      'bolinho',
      'batata frita',
      'mandioca frita',
      'dadinho',
      'pastel',
    ];
    if (c.contains('porc') ||
        c.contains('petisco') ||
        c.contains('entrada') ||
        termosPorcao.any((t) => n.contains(t))) {
      return _TipoProdutoPersonalizacao.porcao;
    }

    // 7. Pratos clássicos específicos
    if (n.contains('feijoada') || tudo.contains('feijoada')) {
      return _TipoProdutoPersonalizacao.feijoada;
    }
    if (n.contains('tropeiro')) {
      return _TipoProdutoPersonalizacao.tropeiro;
    }
    if (n.contains('tutu')) {
      return _TipoProdutoPersonalizacao.tutu;
    }
    if (n.contains('frango') ||
        n.contains('quiabo') ||
        n.contains('galinhada')) {
      return _TipoProdutoPersonalizacao.frangoQuiabo;
    }
    if (n.contains('vaca atolada') ||
        n.contains('atolada') ||
        n.contains('costela') ||
        n.contains('picanha') ||
        n.contains('bisteca') ||
        n.contains('lombo') ||
        n.contains('pernil') ||
        n.contains('carne') ||
        n.contains('cupim') ||
        n.contains('rabada')) {
      return _TipoProdutoPersonalizacao.vacaAtoladaCarne;
    }
    if (n.contains('bamba') ||
        n.contains('caldo') ||
        n.contains('sopa') ||
        n.contains('canjiquinha')) {
      return _TipoProdutoPersonalizacao.bambaCaldo;
    }

    return _TipoProdutoPersonalizacao.pratoGenerico;
  }

  static List<_AdicionalItem> _extrairRemoviveis({
    required _TipoProdutoPersonalizacao tipo,
    required String nome,
    required String descricao,
  }) {
    // Bebidas industrializadas e cafés não têm seção "Remover"
    if (tipo == _TipoProdutoPersonalizacao.bebidaIndustrializada ||
        tipo == _TipoProdutoPersonalizacao.bebidaCafe) {
      return const [];
    }

    final n = _norm(nome);
    final d = _norm(descricao);
    final texto = '$n $d';

    // Sucos naturais: oculta "Remover" (exceto se contiver leite condensado na descrição)
    if (tipo == _TipoProdutoPersonalizacao.bebidaSucoNatural) {
      if (d.contains('leite condensado')) {
        return const [
          _AdicionalItem(
            id: 'sem_leite_condensado',
            nome: 'Sem leite condensado',
            precoCentavos: 0,
            icone: Icons.remove_circle_outline_rounded,
            maxQtd: 1,
          ),
        ];
      }
      return const [];
    }

    // Sobremesas: oculta "Remover" quando não há ingrediente removível opcional
    if (tipo == _TipoProdutoPersonalizacao.sobremesa) {
      if (n.contains('romeu')) {
        return const [];
      }
      final itensDoce = <_AdicionalItem>[];
      if (texto.contains('queijo')) {
        itensDoce.add(const _AdicionalItem(
          id: 'sem_queijo',
          nome: 'Sem lascas de queijo',
          precoCentavos: 0,
          icone: Icons.no_food_outlined,
          maxQtd: 1,
        ));
      }
      if (texto.contains('canela')) {
        itensDoce.add(const _AdicionalItem(
          id: 'sem_canela',
          nome: 'Sem canela',
          precoCentavos: 0,
          icone: Icons.do_not_disturb_on_outlined,
          maxQtd: 1,
        ));
      }
      if (texto.contains('castanha') || texto.contains('amendoim')) {
        itensDoce.add(const _AdicionalItem(
          id: 'sem_castanha',
          nome: 'Sem castanhas',
          precoCentavos: 0,
          icone: Icons.remove_circle_outline_rounded,
          maxQtd: 1,
        ));
      }
      return itensDoce;
    }

    final lista = <_AdicionalItem>[];
    final idsUsados = <String>{};

    void adicionarSePresente(
      List<String> termos,
      String id,
      String rotulo,
      IconData icone, {
      bool bloquearSeNoNome = false,
    }) {
      if (idsUsados.contains(id)) return;
      if (bloquearSeNoNome && termos.any(n.contains)) return;
      if (termos.any(texto.contains)) {
        idsUsados.add(id);
        lista.add(_AdicionalItem(
          id: id,
          nome: rotulo,
          precoCentavos: 0,
          icone: icone,
          maxQtd: 1,
        ));
      }
    }

    void adicionarExtra(String id, String rotulo, IconData icone) {
      if (idsUsados.contains(id)) return;
      idsUsados.add(id);
      lista.add(_AdicionalItem(
        id: id,
        nome: rotulo,
        precoCentavos: 0,
        icone: icone,
        maxQtd: 1,
      ));
    }

    // Extração dinâmica real a partir de nome + descrição do produto da API
    adicionarSePresente(
      ['quiabo'],
      'sem_quiabo',
      'Sem quiabo',
      Icons.no_food_outlined,
    );
    adicionarSePresente(
      ['couve'],
      'sem_couve',
      'Sem couve',
      Icons.eco_outlined,
    );
    adicionarSePresente(
      ['torresmo'],
      'sem_torresmo',
      'Sem torresmo',
      Icons.no_food_outlined,
      bloquearSeNoNome: tipo == _TipoProdutoPersonalizacao.porcao,
    );
    adicionarSePresente(
      ['bacon'],
      'sem_bacon',
      'Sem bacon',
      Icons.remove_circle_outline_rounded,
    );
    adicionarSePresente(
      ['linguica', 'calabresa'],
      'sem_linguica',
      'Sem linguiça',
      Icons.remove_circle_outline_rounded,
    );
    adicionarSePresente(
      ['ovo', 'ovos'],
      'sem_ovo',
      'Sem ovo',
      Icons.egg_alt_outlined,
    );
    adicionarSePresente(
      ['farofa'],
      'sem_farofa',
      'Sem farofa',
      Icons.rice_bowl_outlined,
    );
    adicionarSePresente(
      ['laranja'],
      'sem_laranja',
      'Sem laranja',
      Icons.do_not_disturb_on_outlined,
    );
    adicionarSePresente(
      ['angu', 'polenta'],
      'sem_angu',
      'Sem angu',
      Icons.soup_kitchen_outlined,
    );
    adicionarSePresente(
      ['mandioca', 'aipim'],
      'sem_mandioca',
      'Sem mandioca',
      Icons.no_food_outlined,
    );
    adicionarSePresente(
      ['manteiga'],
      'sem_manteiga',
      'Sem manteiga de garrafa',
      Icons.remove_circle_outline_rounded,
    );
    adicionarSePresente(
      ['limao'],
      'sem_limao',
      'Sem limão',
      Icons.spa_outlined,
    );
    adicionarSePresente(
      ['requeijao'],
      'sem_requeijao',
      'Sem requeijão',
      Icons.remove_circle_outline_rounded,
    );
    adicionarSePresente(
      ['queijo'],
      'sem_queijo',
      'Sem queijo',
      Icons.no_food_outlined,
      bloquearSeNoNome: true,
    );
    adicionarSePresente(
      ['cheiro-verde', 'cheiro verde', 'salsinha', 'cebolinha'],
      'sem_cheiro_verde',
      'Sem cheiro-verde',
      Icons.eco_outlined,
    );
    adicionarSePresente(
      ['ervas'],
      'sem_ervas',
      'Sem ervas frescas',
      Icons.eco_outlined,
    );
    adicionarSePresente(
      ['coentro'],
      'sem_coentro',
      'Sem coentro',
      Icons.eco_outlined,
    );
    adicionarSePresente(
      ['vinagrete'],
      'sem_vinagrete',
      'Sem vinagrete',
      Icons.no_food_outlined,
    );
    adicionarSePresente(
      ['tomate'],
      'sem_tomate',
      'Sem tomate',
      Icons.no_food_outlined,
    );
    adicionarSePresente(
      ['azeitona'],
      'sem_azeitona',
      'Sem azeitona',
      Icons.remove_circle_outline_rounded,
    );
    adicionarSePresente(
      ['cebola'],
      'sem_cebola',
      'Sem cebola',
      Icons.no_food_outlined,
    );
    adicionarSePresente(
      ['alho'],
      'sem_alho',
      'Sem alho',
      Icons.remove_circle_outline_rounded,
    );
    adicionarSePresente(
      ['pimenta'],
      'sem_pimenta',
      'Sem pimenta',
      Icons.do_not_disturb_on_outlined,
    );
    adicionarSePresente(
      ['suina', 'porco'],
      'sem_cortes_gordos',
      'Sem cortes suínos gordos',
      Icons.remove_circle_outline_rounded,
    );
    adicionarSePresente(
      ['arroz'],
      'sem_arroz',
      'Sem arroz',
      Icons.rice_bowl_outlined,
    );

    // Complemento de temperos clássicos variando a quantidade conforme a complexidade do prato
    switch (tipo) {
      case _TipoProdutoPersonalizacao.feijoada:
        adicionarExtra('sem_cebola', 'Sem cebola', Icons.no_food_outlined);
        adicionarExtra(
            'sem_pimenta', 'Sem pimenta', Icons.do_not_disturb_on_outlined);
        break;
      case _TipoProdutoPersonalizacao.tropeiro:
        adicionarExtra('sem_cebola', 'Sem cebola', Icons.no_food_outlined);
        adicionarExtra(
            'sem_cheiro_verde', 'Sem cheiro-verde', Icons.eco_outlined);
        break;
      case _TipoProdutoPersonalizacao.tutu:
        adicionarExtra('sem_cebola', 'Sem cebola', Icons.no_food_outlined);
        adicionarExtra(
            'sem_alho', 'Sem alho', Icons.remove_circle_outline_rounded);
        break;
      case _TipoProdutoPersonalizacao.frangoQuiabo:
        adicionarExtra(
            'sem_cheiro_verde', 'Sem cheiro-verde', Icons.eco_outlined);
        adicionarExtra('sem_cebola', 'Sem cebola', Icons.no_food_outlined);
        break;
      case _TipoProdutoPersonalizacao.vacaAtoladaCarne:
        adicionarExtra('sem_cebola', 'Sem cebola', Icons.no_food_outlined);
        adicionarExtra(
            'sem_alho', 'Sem alho', Icons.remove_circle_outline_rounded);
        break;
      case _TipoProdutoPersonalizacao.bambaCaldo:
        adicionarExtra(
            'sem_alho', 'Sem alho', Icons.remove_circle_outline_rounded);
        break;
      case _TipoProdutoPersonalizacao.combo:
        adicionarExtra('sem_couve', 'Sem couve', Icons.eco_outlined);
        adicionarExtra('sem_cebola', 'Sem cebola', Icons.no_food_outlined);
        adicionarExtra(
            'sem_cheiro_verde', 'Sem cheiro-verde', Icons.eco_outlined);
        adicionarExtra(
            'sem_pimenta', 'Sem pimenta', Icons.do_not_disturb_on_outlined);
        break;
      case _TipoProdutoPersonalizacao.porcao:
        // Porções simples mantêm apenas 1 a 4 itens reais da descrição (sem inflar)
        break;
      case _TipoProdutoPersonalizacao.pratoGenerico:
        if (lista.length < 3) {
          adicionarExtra('sem_cebola', 'Sem cebola', Icons.no_food_outlined);
          adicionarExtra(
              'sem_alho', 'Sem alho', Icons.remove_circle_outline_rounded);
          adicionarExtra(
              'sem_cheiro_verde', 'Sem cheiro-verde', Icons.eco_outlined);
        }
        break;
      default:
        break;
    }

    return lista;
  }

  static _ConfigPersonalizacaoPrato construir({
    required String nome,
    required String descricao,
    required String categoria,
  }) {
    final tipo = classificar(
      nome: nome,
      descricao: descricao,
      categoria: categoria,
    );
    final remover = _extrairRemoviveis(
      tipo: tipo,
      nome: nome,
      descricao: descricao,
    );

    switch (tipo) {
      case _TipoProdutoPersonalizacao.feijoada:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Serve 1 a 2 pessoas',
          iconePorcao: Icons.people_alt_outlined,
          tituloSobre: 'Sobre o prato',
          adicionais: const [
            _AdicionalItem(
              id: 'torresmo_pururuca',
              nome: 'Torresmo à Pururuca',
              subtitulo: 'Porção crocante feita na hora',
              precoCentavos: 650,
              icone: Icons.restaurant_rounded,
            ),
            _AdicionalItem(
              id: 'couve_refogada_alho',
              nome: 'Couve Refogada no Alho',
              subtitulo: 'Fatiada fininha na manteiga',
              precoCentavos: 450,
              icone: Icons.eco_rounded,
            ),
            _AdicionalItem(
              id: 'farofa_bacon_crocante',
              nome: 'Farofa de Bacon Crocante',
              subtitulo: 'Farinha torrada artesanal',
              precoCentavos: 400,
              icone: Icons.rice_bowl_outlined,
            ),
            _AdicionalItem(
              id: 'laranja_fatiada',
              nome: 'Laranja Fatiada',
              subtitulo: 'Porção fresca descascada',
              precoCentavos: 300,
              icone: Icons.spa_outlined,
            ),
            _AdicionalItem(
              id: 'bisteca_suina_grelhada',
              nome: 'Bisteca Suína Grelhada',
              subtitulo: 'Suculenta na chapa de ferro',
              precoCentavos: 990,
              icone: Icons.outdoor_grill_rounded,
            ),
            _AdicionalItem(
              id: 'linguica_calabresa_extra',
              nome: 'Linguiça Calabresa Extra',
              subtitulo: 'Fatiada e dourada na chapa',
              precoCentavos: 750,
              icone: Icons.local_dining_rounded,
            ),
            _AdicionalItem(
              id: 'arroz_branco_extra',
              nome: 'Arroz Branco Extra',
              subtitulo: 'Porção adicional soltinha',
              precoCentavos: 450,
              icone: Icons.rice_bowl_rounded,
            ),
            _AdicionalItem(
              id: 'molho_pimenta_artesanal',
              nome: 'Molho de Pimenta Artesanal',
              subtitulo: 'Receita mineira da fazenda',
              precoCentavos: 250,
              icone: Icons.local_fire_department_rounded,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.tropeiro:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Serve 1 pessoa',
          iconePorcao: Icons.people_alt_outlined,
          tituloSobre: 'Sobre o prato',
          adicionais: const [
            _AdicionalItem(
              id: 'ovo_frito_caipira',
              nome: 'Ovo Frito Caipira',
              subtitulo: 'Gema cremosa na chapa',
              precoCentavos: 350,
              icone: Icons.egg_alt_outlined,
            ),
            _AdicionalItem(
              id: 'torresmo_crocante',
              nome: 'Torresmo Crocante',
              subtitulo: 'Porção extra pururucada',
              precoCentavos: 600,
              icone: Icons.restaurant_rounded,
            ),
            _AdicionalItem(
              id: 'couve_mineira',
              nome: 'Couve Mineira',
              subtitulo: 'Refogada no alho dourado',
              precoCentavos: 400,
              icone: Icons.eco_rounded,
            ),
            _AdicionalItem(
              id: 'linguica_artesanal',
              nome: 'Linguiça Artesanal',
              subtitulo: 'Fatiada na chapa de ferro',
              precoCentavos: 750,
              icone: Icons.local_dining_rounded,
            ),
            _AdicionalItem(
              id: 'banana_milanesa',
              nome: 'Banana à Milanesa',
              subtitulo: 'Empanada douradinha (2 un.)',
              precoCentavos: 550,
              icone: Icons.bakery_dining_rounded,
            ),
            _AdicionalItem(
              id: 'queijo_minas_grelhado',
              nome: 'Queijo Minas Grelhado',
              subtitulo: 'Fatia dourada na chapa',
              precoCentavos: 500,
              icone: Icons.breakfast_dining_rounded,
            ),
            _AdicionalItem(
              id: 'molho_pimenta_casa',
              nome: 'Molho de Pimenta da Casa',
              subtitulo: 'Receita suave da fazenda',
              precoCentavos: 250,
              icone: Icons.local_fire_department_rounded,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.tutu:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Serve 1 pessoa',
          iconePorcao: Icons.people_alt_outlined,
          tituloSobre: 'Sobre o prato',
          adicionais: const [
            _AdicionalItem(
              id: 'ovo_frito_caipira',
              nome: 'Ovo Frito Caipira',
              subtitulo: 'Gema cremosa na chapa',
              precoCentavos: 350,
              icone: Icons.egg_alt_outlined,
            ),
            _AdicionalItem(
              id: 'torresmo_crocante',
              nome: 'Torresmo Crocante',
              subtitulo: 'Porção extra pururucada',
              precoCentavos: 600,
              icone: Icons.restaurant_rounded,
            ),
            _AdicionalItem(
              id: 'couve_mineira',
              nome: 'Couve Mineira',
              subtitulo: 'Refogada na manteiga e alho',
              precoCentavos: 400,
              icone: Icons.eco_rounded,
            ),
            _AdicionalItem(
              id: 'linguica_artesanal',
              nome: 'Linguiça Artesanal',
              subtitulo: 'Fatiada na chapa',
              precoCentavos: 750,
              icone: Icons.local_dining_rounded,
            ),
            _AdicionalItem(
              id: 'banana_milanesa',
              nome: 'Banana à Milanesa',
              subtitulo: 'Empanada douradinha (2 un.)',
              precoCentavos: 550,
              icone: Icons.bakery_dining_rounded,
            ),
            _AdicionalItem(
              id: 'queijo_minas_grelhado',
              nome: 'Queijo Minas Grelhado',
              subtitulo: 'Fatia dourada na chapa',
              precoCentavos: 500,
              icone: Icons.breakfast_dining_rounded,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.frangoQuiabo:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Serve 1 pessoa',
          iconePorcao: Icons.people_alt_outlined,
          tituloSobre: 'Sobre o prato',
          adicionais: const [
            _AdicionalItem(
              id: 'angu_cremoso_extra',
              nome: 'Angu Cremoso Extra',
              subtitulo: 'Feito com fubá de moinho',
              precoCentavos: 450,
              icone: Icons.soup_kitchen_rounded,
            ),
            _AdicionalItem(
              id: 'quiabo_refogado_sem_baba',
              nome: 'Quiabo Refogado sem Baba',
              subtitulo: 'Porção fresquinha salteada',
              precoCentavos: 500,
              icone: Icons.spa_outlined,
            ),
            _AdicionalItem(
              id: 'sobrecoxa_extra',
              nome: 'Sobrecoxa Extra',
              subtitulo: 'Cozida no molho caipira',
              precoCentavos: 950,
              icone: Icons.restaurant_rounded,
            ),
            _AdicionalItem(
              id: 'arroz_branco_soltinho',
              nome: 'Arroz Branco Soltinho',
              subtitulo: 'Porção adicional',
              precoCentavos: 450,
              icone: Icons.rice_bowl_outlined,
            ),
            _AdicionalItem(
              id: 'farofa_temperada',
              nome: 'Farofa Temperada',
              subtitulo: 'Farinha de milho crocante',
              precoCentavos: 350,
              icone: Icons.bakery_dining_rounded,
            ),
            _AdicionalItem(
              id: 'molho_pimenta_casa',
              nome: 'Molho de Pimenta da Casa',
              subtitulo: 'Receita suave artesanal',
              precoCentavos: 250,
              icone: Icons.local_fire_department_rounded,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.vacaAtoladaCarne:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Serve 1 pessoa',
          iconePorcao: Icons.people_alt_outlined,
          tituloSobre: 'Sobre o prato',
          adicionais: const [
            _AdicionalItem(
              id: 'mandioca_manteiga',
              nome: 'Mandioca Cozida na Manteiga',
              subtitulo: 'Macia na manteiga de garrafa',
              precoCentavos: 600,
              icone: Icons.soup_kitchen_rounded,
            ),
            _AdicionalItem(
              id: 'vinagrete_casa',
              nome: 'Vinagrete da Casa',
              subtitulo: 'Tomate, cebola e cheiro-verde',
              precoCentavos: 350,
              icone: Icons.eco_rounded,
            ),
            _AdicionalItem(
              id: 'farofa_alho',
              nome: 'Farofa de Alho',
              subtitulo: 'Torrada na manteiga',
              precoCentavos: 400,
              icone: Icons.rice_bowl_outlined,
            ),
            _AdicionalItem(
              id: 'arroz_branco_extra',
              nome: 'Arroz Branco Extra',
              subtitulo: 'Porção adicional soltinha',
              precoCentavos: 450,
              icone: Icons.rice_bowl_rounded,
            ),
            _AdicionalItem(
              id: 'queijo_minas_grelhado',
              nome: 'Queijo Minas Grelhado',
              subtitulo: 'Fatia dourada na chapa',
              precoCentavos: 500,
              icone: Icons.bakery_dining_rounded,
            ),
            _AdicionalItem(
              id: 'pimenta_artesanal',
              nome: 'Pimenta Artesanal',
              subtitulo: 'Curtida no azeite',
              precoCentavos: 250,
              icone: Icons.local_fire_department_rounded,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.bambaCaldo:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Serve 1 pessoa',
          iconePorcao: Icons.soup_kitchen_outlined,
          tituloSobre: 'Sobre o prato',
          adicionais: const [
            _AdicionalItem(
              id: 'torresmo_extra_caldo',
              nome: 'Torresmo Pururucado Extra',
              subtitulo: 'Bem sequinho por cima',
              precoCentavos: 550,
              icone: Icons.restaurant_rounded,
            ),
            _AdicionalItem(
              id: 'linguica_frita_extra',
              nome: 'Linguiça Frita Extra',
              subtitulo: 'Fatiada douradinha',
              precoCentavos: 650,
              icone: Icons.local_dining_rounded,
            ),
            _AdicionalItem(
              id: 'couve_manteiga_caldo',
              nome: 'Couve Refogada na Manteiga',
              subtitulo: 'Porção extra fininha',
              precoCentavos: 400,
              icone: Icons.eco_rounded,
            ),
            _AdicionalItem(
              id: 'queijo_canastra_ralado',
              nome: 'Queijo Minas Ralado',
              subtitulo: 'Curado da Serra da Canastra',
              precoCentavos: 450,
              icone: Icons.bakery_dining_rounded,
            ),
            _AdicionalItem(
              id: 'molho_pimenta_caldo',
              nome: 'Molho de Pimenta da Casa',
              subtitulo: 'Receita suave da fazenda',
              precoCentavos: 250,
              icone: Icons.local_fire_department_rounded,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.combo:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Serve 2 pessoas',
          iconePorcao: Icons.groups_outlined,
          tituloSobre: 'Sobre o combo',
          adicionais: const [
            _AdicionalItem(
              id: 'torresmo_combo',
              nome: 'Torresmo à Pururuca',
              subtitulo: 'Porção extra para dividir',
              precoCentavos: 650,
              icone: Icons.restaurant_rounded,
            ),
            _AdicionalItem(
              id: 'couve_combo',
              nome: 'Couve Refogada no Alho',
              subtitulo: 'Porção dupla na manteiga',
              precoCentavos: 500,
              icone: Icons.eco_rounded,
            ),
            _AdicionalItem(
              id: 'farofa_combo',
              nome: 'Farofa de Bacon Crocante',
              subtitulo: 'Farinha torrada artesanal',
              precoCentavos: 450,
              icone: Icons.rice_bowl_outlined,
            ),
            _AdicionalItem(
              id: 'ovo_combo',
              nome: 'Ovo Frito Caipira',
              subtitulo: 'Unidade adicional na chapa',
              precoCentavos: 350,
              icone: Icons.egg_alt_outlined,
            ),
            _AdicionalItem(
              id: 'queijo_combo',
              nome: 'Queijo Minas Grelhado',
              subtitulo: '2 fatias douradas na chapa',
              precoCentavos: 750,
              icone: Icons.bakery_dining_rounded,
            ),
            _AdicionalItem(
              id: 'arroz_combo',
              nome: 'Arroz Branco Extra',
              subtitulo: 'Porção família soltinha',
              precoCentavos: 550,
              icone: Icons.rice_bowl_rounded,
            ),
            _AdicionalItem(
              id: 'pimenta_combo',
              nome: 'Molho de Pimenta Artesanal',
              subtitulo: 'Receita mineira da casa',
              precoCentavos: 250,
              icone: Icons.local_fire_department_rounded,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.porcao:
        final ehPaoQueijo = _norm(nome).contains('pao de queijo');
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Ideal para dividir',
          iconePorcao: Icons.tapas_outlined,
          tituloSobre: 'Sobre a porção',
          tituloAdicionar: 'Molhos e extras',
          adicionais: [
            const _AdicionalItem(
              id: 'molho_alho_casa',
              nome: 'Molho de Alho da Casa',
              subtitulo: 'Cremoso artesanal',
              precoCentavos: 300,
              icone: Icons.local_dining_rounded,
            ),
            const _AdicionalItem(
              id: 'molho_barbecue_mineiro',
              nome: 'Molho Barbecue Mineiro',
              subtitulo: 'Levemente defumado com rapadura',
              precoCentavos: 350,
              icone: Icons.outdoor_grill_rounded,
            ),
            const _AdicionalItem(
              id: 'pimenta_artesanal',
              nome: 'Pimenta Artesanal',
              subtitulo: 'Curtida no azeite da roça',
              precoCentavos: 250,
              icone: Icons.local_fire_department_rounded,
            ),
            const _AdicionalItem(
              id: 'cobertura_queijo_derretido',
              nome: 'Cobertura de Queijo Derretido',
              subtitulo: 'Creme quente de queijo meia-cura',
              precoCentavos: 650,
              icone: Icons.bakery_dining_rounded,
            ),
            if (!ehPaoQueijo)
              const _AdicionalItem(
                id: 'bacon_crocante',
                nome: 'Bacon Crocante',
                subtitulo: 'Cubinhos fritos na hora',
                precoCentavos: 550,
                icone: Icons.restaurant_rounded,
              ),
          ],
        );

      case _TipoProdutoPersonalizacao.sobremesa:
        final jaTemDoceLeite = _norm(nome).contains('doce de leite');
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Doce artesanal',
          iconePorcao: Icons.icecream_outlined,
          tituloSobre: 'Sobre a sobremesa',
          adicionais: [
            const _AdicionalItem(
              id: 'fatia_queijo_frescal',
              nome: 'Fatia de Queijo Minas Frescal',
              subtitulo: 'Queijo artesanal da fazenda',
              precoCentavos: 450,
              icone: Icons.bakery_dining_rounded,
            ),
            const _AdicionalItem(
              id: 'bola_sorvete_creme',
              nome: 'Bola de Sorvete de Creme',
              subtitulo: 'Sorvete cremoso de baunilha',
              precoCentavos: 600,
              icone: Icons.icecream_rounded,
            ),
            if (!jaTemDoceLeite)
              const _AdicionalItem(
                id: 'calda_doce_leite',
                nome: 'Calda Extra de Doce de Leite',
                subtitulo: 'Doce de leite mineiro morno',
                precoCentavos: 400,
                icone: Icons.local_cafe_rounded,
              ),
            const _AdicionalItem(
              id: 'canela_polvilhada',
              nome: 'Canela Polvilhada',
              subtitulo: 'Toque aromático na hora',
              precoCentavos: 0,
              icone: Icons.spa_outlined,
              maxQtd: 1,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.bebidaSucoNatural:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          remover: remover,
          rotuloPorcao: 'Gelada na hora',
          iconePorcao: Icons.ac_unit_rounded,
          tituloSobre: 'Sobre a bebida',
          tituloPreparo: 'Preparo',
          tituloAdicionar: 'Extras da bebida',
          preparoObrigatorio: const [
            _AdicionalItem(
              id: 'com_acucar',
              nome: 'Com açúcar',
              precoCentavos: 0,
              icone: Icons.local_cafe_outlined,
              maxQtd: 1,
            ),
            _AdicionalItem(
              id: 'sem_acucar',
              nome: 'Sem açúcar',
              precoCentavos: 0,
              icone: Icons.water_drop_outlined,
              maxQtd: 1,
            ),
            _AdicionalItem(
              id: 'com_adocante',
              nome: 'Com adoçante',
              precoCentavos: 0,
              icone: Icons.hive_outlined,
              maxQtd: 1,
            ),
          ],
          adicionais: const [
            _AdicionalItem(
              id: 'gelo_e_limao',
              nome: 'Gelo e limão',
              subtitulo: 'Cubos de gelo com rodela de limão',
              precoCentavos: 0,
              icone: Icons.ac_unit_rounded,
              maxQtd: 1,
            ),
            _AdicionalItem(
              id: 'hortela_fresca',
              nome: 'Hortelã fresca',
              subtitulo: 'Folhas frescas aromáticas',
              precoCentavos: 150,
              icone: Icons.eco_rounded,
              maxQtd: 2,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.bebidaIndustrializada:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: const [],
          rotuloPorcao: 'Bem gelada',
          iconePorcao: Icons.ac_unit_rounded,
          tituloSobre: 'Sobre a bebida',
          tituloAdicionar: 'Acompanhamento',
          adicionais: const [
            _AdicionalItem(
              id: 'copo_com_gelo',
              nome: 'Copo com gelo',
              subtitulo: 'Copo descartável com cubos de gelo',
              precoCentavos: 0,
              icone: Icons.ac_unit_rounded,
              maxQtd: 2,
            ),
            _AdicionalItem(
              id: 'copo_gelo_limao',
              nome: 'Copo com gelo e limão',
              subtitulo: 'Gelo e rodelas frescas de limão',
              precoCentavos: 0,
              icone: Icons.spa_outlined,
              maxQtd: 2,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.bebidaCafe:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          remover: const [],
          rotuloPorcao: 'Quentinho na hora',
          iconePorcao: Icons.local_cafe_rounded,
          tituloSobre: 'Sobre a bebida',
          tituloPreparo: 'Preparo',
          tituloAdicionar: 'Extras',
          preparoObrigatorio: const [
            _AdicionalItem(
              id: 'cafe_com_acucar',
              nome: 'Com açúcar',
              precoCentavos: 0,
              icone: Icons.local_cafe_outlined,
              maxQtd: 1,
            ),
            _AdicionalItem(
              id: 'cafe_sem_acucar',
              nome: 'Sem açúcar',
              precoCentavos: 0,
              icone: Icons.water_drop_outlined,
              maxQtd: 1,
            ),
            _AdicionalItem(
              id: 'cafe_leite_quente',
              nome: 'Com leite quente',
              subtitulo: 'Pingado mineiro cremoso',
              precoCentavos: 0,
              icone: Icons.coffee_rounded,
              maxQtd: 1,
            ),
          ],
          adicionais: const [
            _AdicionalItem(
              id: 'canela_cafe',
              nome: 'Canela polvilhada',
              subtitulo: 'Toque aromático por cima',
              precoCentavos: 0,
              icone: Icons.spa_outlined,
              maxQtd: 1,
            ),
          ],
        );

      case _TipoProdutoPersonalizacao.pratoGenerico:
        return _ConfigPersonalizacaoPrato(
          tipo: tipo,
          preparoObrigatorio: const [],
          remover: remover,
          rotuloPorcao: 'Serve 1 pessoa',
          iconePorcao: Icons.people_alt_outlined,
          tituloSobre: 'Sobre o prato',
          adicionais: const [
            _AdicionalItem(
              id: 'queijo_minas_grelhado',
              nome: 'Queijo Minas Grelhado',
              subtitulo: 'Fatia grelhada na chapa',
              precoCentavos: 500,
              icone: Icons.bakery_dining_rounded,
            ),
            _AdicionalItem(
              id: 'torresmo_crocante',
              nome: 'Torresmo Crocante',
              subtitulo: 'Porção extra pururucada',
              precoCentavos: 600,
              icone: Icons.restaurant_rounded,
            ),
            _AdicionalItem(
              id: 'ovo_frito_caipira',
              nome: 'Ovo Frito Caipira',
              subtitulo: 'Gema cremosa na chapa',
              precoCentavos: 350,
              icone: Icons.egg_alt_outlined,
            ),
            _AdicionalItem(
              id: 'arroz_branco_extra',
              nome: 'Arroz Branco Soltinho Extra',
              subtitulo: 'Porção adicional',
              precoCentavos: 450,
              icone: Icons.rice_bowl_outlined,
            ),
            _AdicionalItem(
              id: 'molho_pimenta_casa',
              nome: 'Molho de Pimenta da Casa',
              subtitulo: 'Toque artesanal mineiro',
              precoCentavos: 250,
              icone: Icons.local_fire_department_rounded,
            ),
          ],
        );
    }
  }
}

class _AdicionarPersonalizadoWidget extends StatefulWidget {
  const _AdicionarPersonalizadoWidget({
    required this.item,
    required this.rawProduto,
    required this.reais,
    required this.onAdicionar,
  });

  final Map<String, dynamic>? item;
  final dynamic rawProduto;
  final String Function(int) reais;
  final void Function(
    int quantidade,
    int precoUnitarioCentavos,
    String observacao,
  ) onAdicionar;

  @override
  State<_AdicionarPersonalizadoWidget> createState() =>
      _AdicionarPersonalizadoWidgetState();
}

class _AdicionarPersonalizadoWidgetState
    extends State<_AdicionarPersonalizadoWidget> {
  static const _verde = Color(0xFF1B3B1A);
  static const _terracota = Color(0xFF1B3B1A);
  static const _cremeInput = Color(0xFFF6F7F9);
  static const _borda = Color(0xFFECEEF2);
  static const _textoEscuro = Color(0xFF111827);
  static const _textoSuave = Color(0xFF6B7280);
  static const _dourado = Color(0xFFE89B25);
  static const _cremeBg = Color(0xFFF6F7F9);
  static const _verdeSucesso = Color(0xFF1F7A3A);
  static const int _limiteOpcoesRecolhidas = 5;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _obsController = TextEditingController();
  final Map<String, int> _qtdAdicionais = {};
  final Set<String> _removidosSelecionados = {};
  String _preparoSelecionadoId = '';
  bool _adicionaisExpandidos = false;
  bool _removerExpandidos = false;
  bool _cabecalhoColapsado = false;
  int _quantidade = 1;

  late _ConfigPersonalizacaoPrato _config;

  @override
  void initState() {
    super.initState();
    _recalcularConfig(resetarSelecoes: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant _AdicionarPersonalizadoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = oldWidget.item?['id']?.toString() ?? '';
    final newId = widget.item?['id']?.toString() ?? '';
    final oldNome = oldWidget.item?['nome']?.toString() ?? '';
    final newNome = widget.item?['nome']?.toString() ?? '';
    if (oldId != newId || oldNome != newNome) {
      _recalcularConfig(resetarSelecoes: true);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final colapsado = _scrollController.offset > 165;
    if (colapsado != _cabecalhoColapsado && mounted) {
      setState(() => _cabecalhoColapsado = colapsado);
    }
  }

  void _recalcularConfig({bool resetarSelecoes = false}) {
    final mapa = widget.rawProduto is Map ? widget.rawProduto as Map : const {};
    final nome = (widget.item?['nome'] ?? mapa['nome'] ?? '').toString();
    final descricao =
        (widget.item?['descricao'] ?? mapa['descricao'] ?? '').toString();
    final categoria =
        (widget.item?['categoria'] ?? mapa['categoria'] ?? mapa['tipo'] ?? '')
            .toString();

    _config = _MotorPersonalizacaoPrato.construir(
      nome: nome,
      descricao: descricao,
      categoria: categoria,
    );

    if (resetarSelecoes) {
      _qtdAdicionais.clear();
      _removidosSelecionados.clear();
      _adicionaisExpandidos = false;
      _removerExpandidos = false;
      _preparoSelecionadoId = _config.preparoObrigatorio.isNotEmpty
          ? _config.preparoObrigatorio.first.id
          : '';
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _obsController.dispose();
    super.dispose();
  }

  int get _somaAdicionaisCentavos {
    int soma = 0;
    for (final prep in _config.preparoObrigatorio) {
      if (prep.id == _preparoSelecionadoId) {
        soma += prep.precoCentavos;
      }
    }
    for (final item in _config.adicionais) {
      final qtd = _qtdAdicionais[item.id] ?? 0;
      soma += item.precoCentavos * qtd;
    }
    return soma;
  }

  String _formatarAcrescimo(int centavos) {
    if (centavos <= 0) return 'Grátis';
    return '+ ${widget.reais(centavos)}';
  }

  Widget _badgeGrupo(String texto, {bool obrigatorio = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: obrigatorio
            ? _terracota.withOpacity(0.12)
            : _verde.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: obrigatorio ? _terracota : _verde,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _cardGrupo({
    required String titulo,
    required String badge,
    required bool obrigatorio,
    required int totalCount,
    required Widget Function(BuildContext, int, bool ultimo) itemBuilder,
    bool expandido = false,
    VoidCallback? onAlternarExpandir,
  }) {
    final bool podeExpandir =
        onAlternarExpandir != null && totalCount > _limiteOpcoesRecolhidas;
    final int visibleCount = (podeExpandir && !expandido)
        ? _limiteOpcoesRecolhidas
        : totalCount;
    final int restantes = totalCount - _limiteOpcoesRecolhidas;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: _borda)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      color: _textoEscuro,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _badgeGrupo(badge, obrigatorio: obrigatorio),
              ],
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: visibleCount,
            itemBuilder: (ctx, i) => itemBuilder(
              ctx,
              i,
              i == visibleCount - 1 && !podeExpandir,
            ),
          ),
          if (podeExpandir)
            Material(
              color: _cremeInput.withValues(alpha: 0.72),
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onAlternarExpandir();
                },
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    expandido
                        ? 'Mostrar menos ▴'
                        : 'Ver mais $restantes ${restantes == 1 ? 'opção' : 'opções'} ▾',
                    style: const TextStyle(
                      color: _terracota,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _linhaAdicionalComQtd(_AdicionalItem item, {bool ultimo = false}) {
    final qtd = _qtdAdicionais[item.id] ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: ultimo ? null : const Border(bottom: BorderSide(color: _borda)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _cremeInput,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _borda),
            ),
            child: Icon(
              item.icone,
              color: qtd > 0 ? _verde : _terracota,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nome,
                  style: const TextStyle(
                    color: _textoEscuro,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (item.subtitulo != null)
                  Text(
                    item.subtitulo!,
                    style: const TextStyle(
                      color: _textoSuave,
                      fontSize: 11.5,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  _formatarAcrescimo(item.precoCentavos),
                  style: TextStyle(
                    color: item.precoCentavos > 0 ? _terracota : _verde,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: qtd > 0 ? _verde.withOpacity(0.08) : _cremeInput,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: qtd > 0 ? _verde : _borda),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: qtd > 0
                      ? () {
                          HapticFeedback.selectionClick();
                          setState(() => _qtdAdicionais[item.id] = qtd - 1);
                        }
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.remove_rounded,
                      size: 16,
                      color: qtd > 0 ? _verde : const Color(0xFFB7B0A2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    '$qtd',
                    style: TextStyle(
                      color: qtd > 0 ? _verde : _textoSuave,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: qtd < item.maxQtd
                      ? () {
                          HapticFeedback.selectionClick();
                          setState(() => _qtdAdicionais[item.id] = qtd + 1);
                        }
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color:
                          qtd < item.maxQtd ? _verde : const Color(0xFFB7B0A2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _linhaCirculoSeletor(
    _AdicionalItem item, {
    required bool selecionado,
    required VoidCallback onTap,
    bool ultimo = false,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border:
              ultimo ? null : const Border(bottom: BorderSide(color: _borda)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _cremeInput,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _borda),
              ),
              child: Icon(
                item.icone,
                color: selecionado ? _verde : _textoSuave,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nome,
                    style: const TextStyle(
                      color: _textoEscuro,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (item.subtitulo != null && item.subtitulo!.isNotEmpty)
                    Text(
                      item.subtitulo!,
                      style: const TextStyle(
                        color: _textoSuave,
                        fontSize: 11.5,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    _formatarAcrescimo(item.precoCentavos),
                    style: TextStyle(
                      color: item.precoCentavos > 0 ? _terracota : _verde,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selecionado ? _verde : Colors.white,
                border: Border.all(
                  color: selecionado ? _verde : const Color(0xFFB7B0A2),
                  width: 1.8,
                ),
              ),
              child: selecionado
                  ? const Icon(Icons.check_rounded,
                      color: Colors.white, size: 15)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  void _confirmar() {
    final precoBase = (widget.item?['precoCentavos'] as int?) ?? 0;
    final precoUnitario = precoBase + _somaAdicionaisCentavos;
    final partes = <String>[];

    for (final prep in _config.preparoObrigatorio) {
      if (prep.id == _preparoSelecionadoId) {
        partes.add(
          prep.precoCentavos > 0
              ? '${prep.nome} (+${widget.reais(prep.precoCentavos)})'
              : prep.nome,
        );
      }
    }
    for (final add in _config.adicionais) {
      final qtd = _qtdAdicionais[add.id] ?? 0;
      if (qtd > 0) {
        if (add.precoCentavos > 0) {
          partes.add(
            '${qtd}x ${add.nome} (+${widget.reais(add.precoCentavos * qtd)})',
          );
        } else {
          partes.add(qtd > 1 ? '${qtd}x ${add.nome}' : add.nome);
        }
      }
    }
    for (final rem in _config.remover) {
      if (_removidosSelecionados.contains(rem.id)) {
        partes.add(rem.nome);
      }
    }

    if (_obsController.text.trim().isNotEmpty) {
      partes.add(_obsController.text.trim());
    }
    widget.onAdicionar(_quantidade, precoUnitario, partes.join(' | '));
  }

  static const List<Map<String, dynamic>> _pecaJuntoItens = [
    {
      'id': 'beb_suco_laranja_500',
      'nome': 'Suco de Laranja 500ml',
      'subtitulo': 'Natural espremido na hora',
      'precoCentavos': 1190,
      'url_imagem': '',
      'icone': 'drink',
    },
    {
      'id': 'beb_guarana_lata',
      'nome': 'Guaraná Lata 350ml',
      'subtitulo': 'Bem gelado',
      'precoCentavos': 690,
      'url_imagem': '',
      'icone': 'drink',
    },
    {
      'id': 'sob_doce_leite_tacho',
      'nome': 'Doce de Leite c/ Queijo',
      'subtitulo': 'Tacho mineiro artesanal',
      'precoCentavos': 1590,
      'url_imagem': '',
      'icone': 'cake',
    },
    {
      'id': 'sob_romeu_julieta',
      'nome': 'Romeu & Julieta',
      'subtitulo': 'Goiabada cascão + Minas',
      'precoCentavos': 1690,
      'url_imagem': '',
      'icone': 'cake',
    },
    {
      'id': 'por_pao_queijo_recheado',
      'nome': 'Pão de Queijo (8 un.)',
      'subtitulo': 'Quentinho da fornada',
      'precoCentavos': 1990,
      'url_imagem':
          'https://i.ibb.co/bR2WjrCv/Gemini-Generated-Image-tsl90utsl90utsl9.jpg',
      'icone': 'food',
    },
  ];

  int _qtdNoCarrinho(FFAppState estado, String id) {
    int total = 0;
    for (final raw in estado.carrinhoItens) {
      if (raw is Map && raw['id']?.toString() == id) {
        total += (raw['quantidade'] as int?) ?? 1;
      }
    }
    return total;
  }

  void _ajustarPecaJunto(
    FFAppState estado,
    Map<String, dynamic> sugestao,
    int delta,
  ) {
    final itens = estado.carrinhoItens
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final id = sugestao['id'].toString();
    final idx = itens.indexWhere((e) => e['id']?.toString() == id);
    if (idx < 0) {
      if (delta <= 0) return;
      itens.add({
        'id': id,
        'nome': sugestao['nome'],
        'url_imagem': sugestao['url_imagem'] ?? '',
        'precoCentavos': sugestao['precoCentavos'],
        'quantidade': delta,
      });
    } else {
      final novaQtd = ((itens[idx]['quantidade'] as int?) ?? 1) + delta;
      if (novaQtd <= 0) {
        itens.removeAt(idx);
      } else {
        itens[idx] = {
          ...itens[idx],
          'quantidade': novaQtd,
        };
      }
    }
    estado.update(() => estado.carrinhoItens = itens);
  }

  String _assetPadraoParaTipo() {
    switch (_config.tipo) {
      case _TipoProdutoPersonalizacao.porcao:
        return 'assets/images/cat_porcoes_mineira.jpg';
      case _TipoProdutoPersonalizacao.bebidaIndustrializada:
      case _TipoProdutoPersonalizacao.bebidaSucoNatural:
      case _TipoProdutoPersonalizacao.bebidaCafe:
        return 'assets/images/cat_bebidas_mineira.jpg';
      case _TipoProdutoPersonalizacao.sobremesa:
        return 'assets/images/cat_sobremesas_mineira.jpg';
      default:
        return '';
    }
  }

  Widget _fotoHeroProduto(
    String url,
    double altura, {
    String assetFallback = '',
  }) {
    final fallback = Container(
      height: altura,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF284B26), Color(0xFF1B3B1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_rounded,
        color: Color(0xFFE89B25),
        size: 62,
      ),
    );
    Widget assetOuFallback() {
      final asset = assetFallback.trim().isNotEmpty
          ? assetFallback.trim()
          : _assetPadraoParaTipo();
      if (asset.isEmpty) return fallback;
      return Image.asset(
        asset,
        height: altura,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    if (url.trim().isEmpty) return assetOuFallback();
    return CachedNetworkImage(
      imageUrl: url,
      height: altura,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        height: altura,
        width: double.infinity,
        color: const Color(0xFFE9E2D0),
      )
          .animate(onPlay: (c) => c.repeat())
          .shimmer(duration: 1000.ms, color: Colors.white70),
      errorWidget: (_, __, ___) => assetOuFallback(),
    );
  }

  Widget _secaoPecaJunto(FFAppState estado) {
    final idAtual = widget.item?['id']?.toString() ?? '';
    final lista = _pecaJuntoItens
        .where((s) => s['id']?.toString() != idAtual)
        .toList();
    if (lista.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.local_cafe_rounded,
                  color: _terracota,
                  size: 18,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Peça junto',
                    style: TextStyle(
                      color: _verde,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _dourado.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Combina demais',
                    style: TextStyle(
                      color: _terracota,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 138,
            child: AnimatedBuilder(
              animation: estado,
              builder: (context, _) {
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: lista.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, idx) {
                    final s = lista[idx];
                    final id = s['id'].toString();
                    final qtd = _qtdNoCarrinho(estado, id);
                    final img = s['url_imagem']?.toString() ?? '';
                    final tipo = s['icone']?.toString() ?? 'food';
                    final precoC = (s['precoCentavos'] as int?) ?? 0;
                    final IconData icone = tipo == 'drink'
                        ? Icons.local_bar_rounded
                        : (tipo == 'cake'
                            ? Icons.icecream_rounded
                            : Icons.bakery_dining_rounded);

                    return Container(
                      width: 148,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: qtd > 0
                            ? const Color(0xFFEFF6EE)
                            : _cremeInput,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: qtd > 0 ? _verde : _borda,
                          width: qtd > 0 ? 1.4 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: img.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: img,
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => Container(
                                          width: 40,
                                          height: 40,
                                          color: Colors.white,
                                          child: Icon(
                                            icone,
                                            color: _terracota,
                                            size: 20,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(color: _borda),
                                        ),
                                        child: Icon(
                                          icone,
                                          color: _terracota,
                                          size: 20,
                                        ),
                                      ),
                              ),
                              const Spacer(),
                              Text(
                                widget.reais(precoC),
                                style: const TextStyle(
                                  color: _terracota,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            s['nome'].toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textoEscuro,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          const Spacer(),
                          if (qtd == 0)
                            SizedBox(
                              width: double.infinity,
                              height: 30,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _verde,
                                  side: const BorderSide(color: _verde),
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 30),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                                onPressed: () =>
                                    _ajustarPecaJunto(estado, s, 1),
                                child: const Text(
                                  '+ Adicionar',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            )
                          else
                            Container(
                              height: 30,
                              decoration: BoxDecoration(
                                color: _verde,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  InkWell(
                                    onTap: () =>
                                        _ajustarPecaJunto(estado, s, -1),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      child: Icon(
                                        Icons.remove_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$qtd',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () =>
                                        _ajustarPecaJunto(estado, s, 1),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      child: Icon(
                                        Icons.add_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    try {
      final estado = FFAppState();
      final precoBase = (widget.item?['precoCentavos'] as int?) ?? 0;
      final precoOriginal =
          precoBase > 0 ? (precoBase * 1.14).round() : 0;
      final precoUnitario = precoBase + _somaAdicionaisCentavos;
      final subtotal = precoUnitario * _quantidade;
      final habilitado = widget.item != null;
      final nome = widget.item?['nome']?.toString().trim().isNotEmpty == true
          ? widget.item!['nome'].toString()
          : 'Prato Sabor Local';
      final descricao = widget.item?['descricao']
                  ?.toString()
                  .trim()
                  .isNotEmpty ==
              true
          ? widget.item!['descricao'].toString()
          : 'Receita mineira artesanal preparada na hora com ingredientes selecionados.';
      final urlImagem = widget.item?['url_imagem']?.toString() ?? '';
      final assetImagem = widget.item?['asset_imagem']?.toString() ?? '';
      final topInset = MediaQuery.paddingOf(context).top;
      final bottomInset = MediaQuery.paddingOf(context).bottom;
      const double toolbarAltura = 58.0;
      const double expandedAltura = 248.0;

      return LayoutBuilder(
        builder: (context, constraints) {
          try {
            final mediaSize = MediaQuery.sizeOf(context);
            final largura =
                constraints.maxWidth.isFinite && constraints.maxWidth > 0
                    ? constraints.maxWidth
                    : mediaSize.width;
            final alturaBruta =
                constraints.maxHeight.isFinite && constraints.maxHeight > 0
                    ? constraints.maxHeight
                    : mediaSize.height;
            final alturaDisponivel = alturaBruta < 300.0 ? 300.0 : alturaBruta;
            final double alturaBarra = 78.0 + bottomInset;

            return Container(
              width: largura,
              height: alturaDisponivel,
              color: _cremeBg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        // 1. SliverAppBar fixo com fundo sólido branco (#FFFFFF) cobrindo status bar / Dynamic Island ao rolar
                        SliverAppBar(
                          pinned: true,
                          primary: true,
                          stretch: true,
                          automaticallyImplyLeading: false,
                          backgroundColor: Colors.white,
                          surfaceTintColor: Colors.transparent,
                          elevation: 0,
                          scrolledUnderElevation: 0,
                          toolbarHeight: toolbarAltura,
                          expandedHeight: expandedAltura,
                          systemOverlayStyle: _cabecalhoColapsado
                              ? SystemUiOverlayStyle.dark
                              : SystemUiOverlayStyle.light,
                          flexibleSpace: LayoutBuilder(
                            builder: (ctx, box) {
                              final minH = topInset + toolbarAltura;
                              final maxH = topInset + expandedAltura;
                              final span = (maxH - minH).clamp(1.0, 1000.0);
                              final t = ((maxH - box.maxHeight) / span)
                                  .clamp(0.0, 1.0);
                              final opacidadeFundoSolido =
                                  ((t - 0.52) / 0.42).clamp(0.0, 1.0);
                              final opacidadeTitulo =
                                  ((t - 0.68) / 0.30).clamp(0.0, 1.0);
                              final opacidadeHeroExtras =
                                  (1.0 - (t * 2.1)).clamp(0.0, 1.0);
                              final mostrarFundoSolido =
                                  opacidadeFundoSolido > 0.02;

                              return Stack(
                                fit: StackFit.expand,
                                children: [
                                  // Foto Hero full-bleed
                                  _fotoHeroProduto(
                                    urlImagem,
                                    box.maxHeight,
                                    assetFallback: assetImagem,
                                  ),
                                  // Gradiente superior discreto para leitura dos botões sobre a foto
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    height: topInset + 84,
                                    child: const DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0x70000000),
                                            Color(0x00000000),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Transição curva limpa para o fundo #F6F7F9
                                  if (opacidadeHeroExtras > 0.01)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: -1,
                                      height: 22,
                                      child: Opacity(
                                        opacity: opacidadeHeroExtras,
                                        child: Container(
                                          decoration: const BoxDecoration(
                                            color: _cremeBg,
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(24),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  // Camada sólida branca opaca (#FFFFFF) cobrindo 100% da status bar / Dynamic Island ao colapsar
                                  if (mostrarFundoSolido)
                                    Positioned.fill(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: opacidadeFundoSolido,
                                          ),
                                          border: opacidadeFundoSolido > 0.85
                                              ? const Border(
                                                  bottom: BorderSide(
                                                    color: _borda,
                                                    width: 1,
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  // Barra de navegação fixa (Voltar + Título compacto + Favorito + Sacola) sempre abaixo de topInset
                                  Positioned(
                                    top: topInset,
                                    left: 14,
                                    right: 14,
                                    height: toolbarAltura,
                                    child: Row(
                                      children: [
                                        Material(
                                          color: Colors.white.withOpacity(0.95),
                                          shape: const CircleBorder(),
                                          elevation:
                                              opacidadeFundoSolido > 0.8 ? 0 : 4,
                                          shadowColor: const Color(0x33000000),
                                          child: InkWell(
                                            customBorder: const CircleBorder(),
                                            onTap: () {
                                              if (Navigator.of(context)
                                                  .canPop()) {
                                                Navigator.of(context).pop();
                                              } else {
                                                context.goNamed('HomePage');
                                              }
                                            },
                                            child: Container(
                                              width: 42,
                                              height: 42,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border:
                                                    opacidadeFundoSolido > 0.7
                                                        ? Border.all(
                                                            color: _borda)
                                                        : null,
                                              ),
                                              child: const Icon(
                                                Icons
                                                    .arrow_back_ios_new_rounded,
                                                color: _verde,
                                                size: 19,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Opacity(
                                            opacity: opacidadeTitulo,
                                            child: Text(
                                              nome,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: _verde,
                                                fontSize: 16.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        // Botão Favoritar
                                        AnimatedBuilder(
                                          animation: estado,
                                          builder: (context, _) {
                                            final prodId =
                                                (widget.item?['id'] ?? nome)
                                                    .toString()
                                                    .trim();
                                            final fav =
                                                estado.isFavorito(prodId);
                                            return Material(
                                              color:
                                                  Colors.white.withOpacity(0.95),
                                              shape: const CircleBorder(),
                                              elevation:
                                                  opacidadeFundoSolido > 0.8
                                                      ? 0
                                                      : 4,
                                              shadowColor:
                                                  const Color(0x33000000),
                                              child: InkWell(
                                                customBorder:
                                                    const CircleBorder(),
                                                onTap: () {
                                                  HapticFeedback.lightImpact();
                                                  estado.toggleFavorito(
                                                    prodId,
                                                    produto: widget.item,
                                                  );
                                                  ScaffoldMessenger.of(context)
                                                    ..hideCurrentSnackBar()
                                                    ..showSnackBar(
                                                      SnackBar(
                                                        duration:
                                                            const Duration(
                                                                milliseconds:
                                                                    1400),
                                                        backgroundColor: fav
                                                            ? _textoSuave
                                                            : _verde,
                                                        behavior:
                                                            SnackBarBehavior
                                                                .floating,
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(12),
                                                        ),
                                                        content: Text(
                                                          fav
                                                              ? 'Removido dos seus favoritos'
                                                              : 'Salvo nos seus favoritos!',
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.white,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                },
                                                child: Container(
                                                  width: 42,
                                                  height: 42,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    border:
                                                        opacidadeFundoSolido >
                                                                0.7
                                                            ? Border.all(
                                                                color: _borda)
                                                            : null,
                                                  ),
                                                  child: AnimatedScale(
                                                    scale: fav ? 1.12 : 1.0,
                                                    duration: const Duration(
                                                      milliseconds: 180,
                                                    ),
                                                    curve: Curves.easeOutBack,
                                                    child: Icon(
                                                      fav
                                                          ? Icons
                                                              .favorite_rounded
                                                          : Icons
                                                              .favorite_border_rounded,
                                                      color: fav
                                                          ? const Color(
                                                              0xFFD9381E)
                                                          : _verde,
                                                      size: 20,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        // Botão Sacola com contador reativo
                                        AnimatedBuilder(
                                          animation: estado,
                                          builder: (context, _) {
                                            final totalSacola = estado
                                                .carrinhoItens
                                                .whereType<Map>()
                                                .fold<int>(
                                                  0,
                                                  (s, e) =>
                                                      s +
                                                      ((e['quantidade']
                                                              as int?) ??
                                                          1),
                                                );
                                            return Stack(
                                              clipBehavior: Clip.none,
                                              children: [
                                                Material(
                                                  color: Colors.white
                                                      .withOpacity(0.95),
                                                  shape: const CircleBorder(),
                                                  elevation:
                                                      opacidadeFundoSolido > 0.8
                                                          ? 0
                                                          : 4,
                                                  shadowColor:
                                                      const Color(0x33000000),
                                                  child: InkWell(
                                                    customBorder:
                                                        const CircleBorder(),
                                                    onTap: () => context
                                                        .pushNamed('carrinho'),
                                                    child: Container(
                                                      width: 42,
                                                      height: 42,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border:
                                                            opacidadeFundoSolido >
                                                                    0.7
                                                                ? Border.all(
                                                                    color:
                                                                        _borda)
                                                                : null,
                                                      ),
                                                      child: const Icon(
                                                        Icons
                                                            .shopping_bag_outlined,
                                                        color: _verde,
                                                        size: 19,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                if (totalSacola > 0)
                                                  Positioned(
                                                    top: -3,
                                                    right: -3,
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: _terracota,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        border: Border.all(
                                                          color: Colors.white,
                                                          width: 1.5,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        '$totalSacola',
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        // 2. Conteúdo rolável sempre abaixo do cabeçalho fixo
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              // Card limpo de informações (Referência Details: Título à esquerda + Preço alinhado à direita)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.04),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            nome,
                                            style: const TextStyle(
                                              color: _textoEscuro,
                                              fontSize: 21,
                                              fontWeight: FontWeight.w800,
                                              height: 1.18,
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              widget.reais(precoBase),
                                              style: const TextStyle(
                                                color: _verde,
                                                fontSize: 20,
                                                fontWeight: FontWeight.w900,
                                                height: 1.15,
                                                fontFeatures: [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                            if (precoOriginal > precoBase) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                widget.reais(precoOriginal),
                                                style: const TextStyle(
                                                  color: Color(0xFF9CA3AF),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  decoration: TextDecoration
                                                      .lineThrough,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    // Metadados limpos em linha única (tempo • avaliação • porção)
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.schedule_rounded,
                                          color: _textoSuave,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        const Text(
                                          '25–35 min',
                                          style: TextStyle(
                                            color: _textoSuave,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Text(
                                            '•',
                                            style: TextStyle(
                                              color: _borda,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.star_rounded,
                                          color: _dourado,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 3),
                                        const Text(
                                          '4,9',
                                          style: TextStyle(
                                            color: _textoEscuro,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Text(
                                            '•',
                                            style: TextStyle(
                                              color: _borda,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          _config.iconePorcao,
                                          color: _verdeSucesso,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            _config.rotuloPorcao,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: _textoSuave,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 22, color: _borda),
                                    Text(
                                      _config.tituloSobre,
                                      style: const TextStyle(
                                        color: _textoEscuro,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      descricao,
                                      style: const TextStyle(
                                        color: _textoSuave,
                                        fontSize: 13.5,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // 3. Grupos dinâmicos específicos do prato (Preparo / Adicionar / Remover)
                              if (_config.preparoObrigatorio.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                _cardGrupo(
                                  titulo: _config.tituloPreparo,
                                  badge: 'Obrigatório',
                                  obrigatorio: true,
                                  totalCount: _config.preparoObrigatorio.length,
                                  itemBuilder: (_, i, ultimo) {
                                    final item = _config.preparoObrigatorio[i];
                                    return _linhaCirculoSeletor(
                                      item,
                                      selecionado:
                                          _preparoSelecionadoId == item.id,
                                      ultimo: ultimo,
                                      onTap: () => setState(
                                        () => _preparoSelecionadoId = item.id,
                                      ),
                                    );
                                  },
                                ),
                              ],
                              if (_config.adicionais.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                _cardGrupo(
                                  titulo: _config.tituloAdicionar,
                                  badge: 'Opcional',
                                  obrigatorio: false,
                                  totalCount: _config.adicionais.length,
                                  expandido: _adicionaisExpandidos,
                                  onAlternarExpandir: () => setState(
                                    () => _adicionaisExpandidos =
                                        !_adicionaisExpandidos,
                                  ),
                                  itemBuilder: (_, i, ultimo) =>
                                      _linhaAdicionalComQtd(
                                    _config.adicionais[i],
                                    ultimo: ultimo,
                                  ),
                                ),
                              ],
                              if (_config.remover.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                _cardGrupo(
                                  titulo: 'Remover',
                                  badge: 'Opcional',
                                  obrigatorio: false,
                                  totalCount: _config.remover.length,
                                  expandido: _removerExpandidos,
                                  onAlternarExpandir: () => setState(
                                    () => _removerExpandidos =
                                        !_removerExpandidos,
                                  ),
                                  itemBuilder: (_, i, ultimo) {
                                    final item = _config.remover[i];
                                    final ativo = _removidosSelecionados
                                        .contains(item.id);
                                    return _linhaCirculoSeletor(
                                      item,
                                      selecionado: ativo,
                                      ultimo: ultimo,
                                      onTap: () => setState(() {
                                        if (ativo) {
                                          _removidosSelecionados
                                              .remove(item.id);
                                        } else {
                                          _removidosSelecionados.add(item.id);
                                        }
                                      }),
                                    );
                                  },
                                ),
                              ],
                              const SizedBox(height: 14),
                              // 4. Seção rápida "Peça junto"
                              _secaoPecaJunto(estado),
                              const SizedBox(height: 14),
                              // 5. Campo de observação limpo sem bordas pesadas
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.04),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Observações para a cozinha',
                                      style: TextStyle(
                                        color: _textoEscuro,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _obsController,
                                      maxLines: 2,
                                      minLines: 1,
                                      style: const TextStyle(
                                        color: _textoEscuro,
                                        fontSize: 13.5,
                                      ),
                                      decoration: InputDecoration(
                                        hintText:
                                            'Alguma observação especial para a cozinha?',
                                        hintStyle: const TextStyle(
                                          color: _textoSuave,
                                          fontSize: 13,
                                        ),
                                        filled: true,
                                        fillColor: _cremeInput,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: BorderSide.none,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: _verde,
                                            width: 1.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 6. Barra inferior fixa minimalista respeitando SafeArea inferior
                  SizedBox(
                    width: largura,
                    height: alturaBarra,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        12,
                        16,
                        12 + bottomInset,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: const Border(top: BorderSide(color: _borda)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 12,
                            offset: const Offset(0, -3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: _cremeInput,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: _quantidade > 1
                                      ? () => setState(() => _quantidade--)
                                      : null,
                                  icon: const Icon(Icons.remove_rounded,
                                      size: 18),
                                  color: _textoEscuro,
                                  disabledColor: const Color(0xFFB5BAC4),
                                  visualDensity: VisualDensity.compact,
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: Text(
                                    '$_quantidade',
                                    style: const TextStyle(
                                      color: _textoEscuro,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      setState(() => _quantidade++),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  color: _verde,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: _verde,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                                onPressed: habilitado ? _confirmar : null,
                                child: Text(
                                  habilitado
                                      ? 'Adicionar • ${widget.reais(subtotal)}'
                                      : 'Produto indisponível',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          } catch (e, stack) {
            debugPrint('Erro LayoutBuilder produto: $e\n$stack');
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Erro: $e',
                  style: const TextStyle(color: _terracota, fontSize: 13),
                ),
              ),
            );
          }
        },
      );
    } catch (e, stack) {
      debugPrint('Erro build produto: $e\n$stack');
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Erro: $e',
            style: const TextStyle(color: _terracota, fontSize: 13),
          ),
        ),
      );
    }
  }
}

/// Desenha uma matriz visual 21x21 estilo QR Code (com os 3 quadrados de canto
/// característicos, linhas de sincronização e módulos gerados deterministicamente
/// a partir do hash de `payment_id`/`payload`) para quando o Sandbox não retorna
/// `encodedImage`.
class _QrCodeSimuladoPainter extends CustomPainter {
  const _QrCodeSimuladoPainter({required this.seed});

  final String seed;
  static const int _dim = 21;

  int _hashInicial(String s) {
    int h = 0x811C9DC5;
    final texto = s.isEmpty ? 'saborlocal-pix' : s;
    for (final unit in texto.codeUnits) {
      h ^= unit;
      h = (h * 0x01000193) & 0x7FFFFFFF;
    }
    return h == 0 ? 1337 : h;
  }

  bool _ehZonaFinder(int r, int c) {
    final topLeft = r < 8 && c < 8;
    final topRight = r < 8 && c >= _dim - 8;
    final bottomLeft = r >= _dim - 8 && c < 8;
    return topLeft || topRight || bottomLeft;
  }

  void _desenharFinder(
    Canvas canvas,
    double cell,
    int startRow,
    int startCol,
    Paint darkPaint,
    Paint lightPaint,
  ) {
    // 7x7 quadrado externo escuro
    canvas.drawRect(
      Rect.fromLTWH(startCol * cell, startRow * cell, 7 * cell, 7 * cell),
      darkPaint,
    );
    // 5x5 quadrado interno branco
    canvas.drawRect(
      Rect.fromLTWH(
        (startCol + 1) * cell,
        (startRow + 1) * cell,
        5 * cell,
        5 * cell,
      ),
      lightPaint,
    );
    // 3x3 núcleo escuro
    canvas.drawRect(
      Rect.fromLTWH(
        (startCol + 2) * cell,
        (startRow + 2) * cell,
        3 * cell,
        3 * cell,
      ),
      darkPaint,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double side = size.shortestSide;
    final double cell = side / _dim;
    final Paint lightPaint = Paint()..color = Colors.white;
    final Paint darkPaint = Paint()..color = const Color(0xFF111827);

    // Fundo branco
    canvas.drawRect(Rect.fromLTWH(0, 0, side, side), lightPaint);

    // 3 quadrados de canto (finder patterns 7x7)
    _desenharFinder(canvas, cell, 0, 0, darkPaint, lightPaint);
    _desenharFinder(canvas, cell, 0, _dim - 7, darkPaint, lightPaint);
    _desenharFinder(canvas, cell, _dim - 7, 0, darkPaint, lightPaint);

    // Timing patterns (linha 6 e coluna 6)
    for (int i = 8; i < _dim - 8; i++) {
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(i * cell, 6 * cell, cell, cell), darkPaint);
        canvas.drawRect(Rect.fromLTWH(6 * cell, i * cell, cell, cell), darkPaint);
      }
    }

    // Módulo escuro fixo do QR v1
    canvas.drawRect(
      Rect.fromLTWH(8 * cell, (_dim - 8) * cell, cell, cell),
      darkPaint,
    );

    // Módulos determinísticos gerados a partir do hash de payment_id/payload
    int state = _hashInicial(seed);
    for (int r = 0; r < _dim; r++) {
      for (int c = 0; c < _dim; c++) {
        if (_ehZonaFinder(r, c)) continue;
        if (r == 6 || c == 6) continue;
        if (r == _dim - 8 && c == 8) continue;

        state = ((state * 1103515245) + 12345) & 0x7FFFFFFF;
        if (((state >> 16) & 1) == 1) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.3, cell + 0.3),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrCodeSimuladoPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
