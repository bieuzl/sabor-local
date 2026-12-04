import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'cardapio_model.dart';
export 'cardapio_model.dart';

class CardapioWidget extends StatefulWidget {
  const CardapioWidget({
    super.key,
    this.categoriaInicial,
  });

  final String? categoriaInicial;

  static String routeName = 'cardapio';
  static String routePath = '/cardapio';

  @override
  State<CardapioWidget> createState() => _CardapioWidgetState();
}

class _CardapioWidgetState extends State<CardapioWidget> with RouteAware {
  late CardapioModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  late Future<ApiCallResponse> _futureProdutos;

  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _vermelho = Color(0xFFD9381E);
  static const Color _fundoGelo = Color(0xFFF6F7F9);
  static const Color _divisor = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  static const List<Map<String, String>> _categoriasAbas = [
    {'id': 'todos', 'label': 'Todos'},
    {'id': 'pratos', 'label': 'Pratos Feitos'},
    {'id': 'porcoes', 'label': 'Porções'},
    {'id': 'bebidas', 'label': 'Bebidas'},
    {'id': 'sobremesas', 'label': 'Sobremesas'},
    {'id': 'combos', 'label': 'Combos'},
    {'id': 'favoritos', 'label': 'Favoritos'},
  ];

  // Itens complementares Sabor Mineiro caso a API retorne apenas pratos principais
  static const List<Map<String, dynamic>> _complementosCatalogo = [
    {
      'id': 'por_torresmo_barriga',
      'nome': 'Porção de Torresmo de Barriga',
      'descricao':
          'Torresmo pururucado sequinho na hora, acompanhado de mandioca cozida na manteiga de garrafa e limão.',
      'preco': 26.90,
      'categoria': 'porções',
      'em_oferta': true,
      'url_imagem': '',
      'asset_imagem': 'assets/images/cat_porcoes_mineira.jpg',
    },
    {
      'id': 'por_pao_queijo_recheado',
      'nome': 'Cesta Pão de Queijo da Canastra (8 un.)',
      'descricao':
          'Assados na hora com queijo meia-cura artesanal e requeijão de raspa.',
      'preco': 19.90,
      'categoria': 'porções',
      'url_imagem': '',
      'asset_imagem': 'assets/images/cat_porcoes_mineira.jpg',
    },
    {
      'id': 'beb_suco_laranja_500',
      'nome': 'Suco de Laranja Natural 500ml',
      'descricao': 'Espremido na hora, sem conservantes e bem gelado.',
      'preco': 11.90,
      'categoria': 'bebidas',
      'url_imagem': '',
      'asset_imagem': 'assets/images/cat_bebidas_mineira.jpg',
    },
    {
      'id': 'beb_limonada_suica_500',
      'nome': 'Limonada Suíça Cremosa 500ml',
      'descricao': 'Limão taiti batido na hora com toque de leite condensado.',
      'preco': 13.50,
      'categoria': 'bebidas',
      'url_imagem': '',
      'asset_imagem': 'assets/images/cat_bebidas_mineira.jpg',
    },
    {
      'id': 'beb_guarana_lata',
      'nome': 'Guaraná Antarctica Lata 350ml',
      'descricao': 'Refrigerante trincando de gelado.',
      'preco': 6.90,
      'categoria': 'bebidas',
      'url_imagem': '',
      'asset_imagem': 'assets/images/cat_bebidas_mineira.jpg',
    },
    {
      'id': 'sob_romeu_julieta',
      'nome': 'Romeu & Julieta da Fazenda',
      'descricao':
          'Goiabada cascão cremosa morna servida com fatias generosas de queijo Minas.',
      'preco': 16.90,
      'categoria': 'sobremesas',
      'em_oferta': true,
      'url_imagem': '',
      'asset_imagem': 'assets/images/cat_sobremesas_mineira.jpg',
    },
    {
      'id': 'sob_doce_leite_tacho',
      'nome': 'Doce de Leite de Tacho c/ Queijo',
      'descricao':
          'Doce de leite mineiro cozido lentamente no tacho de cobre com lascas de queijo.',
      'preco': 15.90,
      'categoria': 'sobremesas',
      'url_imagem': '',
      'asset_imagem': 'assets/images/cat_sobremesas_mineira.jpg',
    },
    {
      'id': 'cmb_almoco_casal',
      'nome': 'Combo Casal Sabor Local + 2 Bebidas',
      'descricao':
          '2 pratos clássicos à escolha da casa + porção de torresmo crocante + 2 sucos de 500ml.',
      'preco': 68.90,
      'categoria': 'combos',
      'em_oferta': true,
      'url_imagem':
          'https://i.ibb.co/twVnxQnn/Gemini-Generated-Image-4uzvdj4uzvdj4uzv.jpg',
      'asset_imagem': 'assets/images/cat_ofertas_mineira.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CardapioModel());
    _futureProdutos = ListarProdutosCall.call();

    _model.buscaCardapioTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.buscaCardapioFocusNode ??= FocusNode();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _model.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CardapioWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _model.widget = widget;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = DebugModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
    debugLogGlobalProperty(context);
  }

  @override
  void didPopNext() {
    if (mounted && DebugFlutterFlowModelContext.maybeOf(context) == null) {
      setState(() => _model.isRouteVisible = true);
      debugLogWidgetClass(_model);
    }
  }

  @override
  void didPush() {
    if (mounted && DebugFlutterFlowModelContext.maybeOf(context) == null) {
      setState(() => _model.isRouteVisible = true);
      debugLogWidgetClass(_model);
    }
  }

  @override
  void didPop() {
    _model.isRouteVisible = false;
  }

  @override
  void didPushNext() {
    _model.isRouteVisible = false;
  }

  String get _catSelecionada {
    final local = (_model.categoriaAtiva ?? '').trim();
    if (local.isNotEmpty) return local;
    final inicial = (widget.categoriaInicial ?? '').trim();
    return inicial.isNotEmpty ? inicial.toLowerCase() : 'todos';
  }

  double _precoNum(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString().replaceAll(',', '.')) ?? 0.0;
  }

  String _reaisDouble(double v) =>
      'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

  int _descontoPct(dynamic item) {
    final raw = (getJsonField(item, r'''$.id''') ??
            getJsonField(item, r'''$.nome''') ??
            '1')
        .toString()
        .hashCode
        .abs();
    const opcoes = [15, 18, 12, 20, 10];
    return opcoes[raw % opcoes.length];
  }

  bool _temDesconto(dynamic item) {
    if (item is Map && item['em_oferta'] == true) return true;
    final id = (getJsonField(item, r'''$.id''') ?? '').toString().trim();
    return id == '1' || id == '3' || id == '5' || id == 'cmb_almoco_casal';
  }

  String _notaItem(dynamic item) {
    final raw = (getJsonField(item, r'''$.id''') ??
            getJsonField(item, r'''$.nome''') ??
            '1')
        .toString()
        .hashCode
        .abs();
    const notas = ['4,9', '4,8', '5,0', '4,9', '4,7'];
    return notas[raw % notas.length];
  }

  int _qtdNaSacola(FFAppState estado, dynamic produto) {
    final id = getJsonField(produto, r'''$.id''')?.toString().trim() ?? '';
    if (id.isEmpty) return 0;
    int soma = 0;
    for (final e in estado.carrinhoItens.whereType<Map>()) {
      if (e['id']?.toString() == id) {
        soma += (e['quantidade'] as int?) ?? 1;
      }
    }
    return soma;
  }

  void _alterarQtdSacola(dynamic produto, int delta) {
    HapticFeedback.lightImpact();
    final id = getJsonField(produto, r'''$.id''')?.toString().trim() ?? '';
    final nome = getJsonField(produto, r'''$.nome''')?.toString().trim() ?? '';
    if (id.isEmpty || nome.isEmpty) return;
    final preco = _precoNum(getJsonField(produto, r'''$.preco'''));
    final precoCentavos = (preco * 100).round();
    final urlImg =
        getJsonField(produto, r'''$.url_imagem''')?.toString() ?? '';

    final estado = FFAppState();
    final itens = estado.carrinhoItens
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    int idx = itens.indexWhere(
      (linha) =>
          linha['id']?.toString() == id &&
          (linha['observacao']?.toString().trim() ?? '').isEmpty &&
          linha['precoCentavos'] == precoCentavos,
    );
    if (idx < 0 && delta < 0) {
      idx = itens.lastIndexWhere((linha) => linha['id']?.toString() == id);
    }

    if (idx >= 0) {
      final atual = (itens[idx]['quantidade'] as int?) ?? 1;
      final novo = atual + delta;
      if (novo <= 0) {
        itens.removeAt(idx);
      } else {
        itens[idx] = {
          ...itens[idx],
          'quantidade': novo,
        };
      }
    } else if (delta > 0) {
      itens.add({
        'id': id,
        'nome': nome,
        'url_imagem': urlImg,
        'precoCentavos': precoCentavos,
        'quantidade': delta,
      });
    }
    estado.update(() => estado.carrinhoItens = itens);
  }

  void _abrirDetalhe(dynamic produtoItem) {
    context.pushNamed(
      DescricaoWidget.routeName,
      queryParameters: {
        'produto': serializeParam(produtoItem, ParamType.JSON),
      }.withoutNulls,
      extra: <String, dynamic>{'produto': produtoItem},
    );
  }

  IconData _iconeFallback(dynamic item) {
    final cat =
        (getJsonField(item, r'''$.categoria''') ?? '').toString().toLowerCase();
    final nome =
        (getJsonField(item, r'''$.nome''') ?? '').toString().toLowerCase();
    final t = '$cat $nome';
    if (t.contains('bebida') ||
        t.contains('suco') ||
        t.contains('limonada') ||
        t.contains('guaran')) {
      return Icons.local_drink_rounded;
    }
    if (t.contains('sobremesa') ||
        t.contains('doce') ||
        t.contains('romeu')) {
      return Icons.cake_rounded;
    }
    return Icons.restaurant_rounded;
  }

  String _assetFallback(dynamic item) {
    final explicit =
        (getJsonField(item, r'''$.asset_imagem''') ?? '').toString().trim();
    if (explicit.isNotEmpty) return explicit;
    final cat =
        (getJsonField(item, r'''$.categoria''') ?? '').toString().toLowerCase();
    final nome =
        (getJsonField(item, r'''$.nome''') ?? '').toString().toLowerCase();
    final t = '$cat $nome';
    if (t.contains('bebida') ||
        t.contains('suco') ||
        t.contains('limonada') ||
        t.contains('guaran')) {
      return 'assets/images/cat_bebidas_mineira.jpg';
    }
    if (t.contains('sobremesa') ||
        t.contains('doce') ||
        t.contains('romeu')) {
      return 'assets/images/cat_sobremesas_mineira.jpg';
    }
    if (t.contains('porç') || t.contains('porc') || t.contains('pão de queijo')) {
      return 'assets/images/cat_porcoes_mineira.jpg';
    }
    return '';
  }

  Widget _fotoProduto(
    dynamic item, {
    required double width,
    required double height,
    required double radius,
  }) {
    final urlImg =
        (getJsonField(item, r'''$.url_imagem''') ?? '').toString().trim();
    final asset = _assetFallback(item);

    Widget fallbackBox() {
      if (asset.isNotEmpty) {
        return Image.asset(
          asset,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: width,
            height: height,
            color: _fundoGelo,
            child: Icon(_iconeFallback(item), color: _textoSuave, size: 30),
          ),
        );
      }
      return Container(
        width: width,
        height: height,
        color: _fundoGelo,
        child: Icon(_iconeFallback(item), color: _textoSuave, size: 30),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: urlImg.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: urlImg,
              width: width,
              height: height,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                width: width,
                height: height,
                color: const Color(0xFFE5E7EB),
              )
                  .animate(onPlay: (c) => c.repeat())
                  .shimmer(duration: 1000.ms, color: Colors.white70),
              errorWidget: (_, __, ___) => fallbackBox(),
            )
          : fallbackBox(),
    );
  }

  Widget _botaoMaisCompacto(FFAppState estado, dynamic item) {
    final qtd = _qtdNaSacola(estado, item);
    if (qtd <= 0) {
      return Material(
        color: _verde,
        shape: const CircleBorder(),
        elevation: 2,
        shadowColor: _verde.withValues(alpha: 0.28),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _alterarQtdSacola(item, 1),
          child: const SizedBox(
            width: 32,
            height: 32,
            child: Icon(Icons.add_rounded, color: Colors.white, size: 19),
          ),
        ),
      );
    }

    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: _verde,
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: _verde.withValues(alpha: 0.28),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => _alterarQtdSacola(item, -1),
            borderRadius: BorderRadius.circular(99),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                qtd == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
                color: Colors.white,
                size: 13.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '$qtd',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          InkWell(
            onTap: () => _alterarQtdSacola(item, 1),
            borderRadius: BorderRadius.circular(99),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.add_rounded, color: _dourado, size: 14.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _botaoCoracaoSobreFoto(FFAppState estado, dynamic item) {
    final prodId = (getJsonField(item, r'''$.id''') ??
            getJsonField(item, r'''$.nome''') ??
            '')
        .toString()
        .trim();
    final fav = estado.isFavorito(prodId);
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.lightImpact();
          estado.toggleFavorito(
            prodId,
            produto: item is Map ? Map<String, dynamic>.from(item) : null,
          );
        },
        child: SizedBox(
          width: 28,
          height: 28,
          child: Center(
            child: AnimatedScale(
              scale: fav ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: Icon(
                fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 15,
                color: fav ? _vermelho : _textoSuave,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirSkeletonCardapio() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
      itemCount: 5,
      separatorBuilder: (_, __) => const Divider(height: 1, color: _divisor),
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 150,
                    height: 16,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 110,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ],
        )
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1050.ms, color: Colors.white70),
      ),
    );
  }

  List<dynamic> _mesclarCatalogo(List<dynamic>? apiLista) {
    final base = <Map<String, dynamic>>[];
    final ids = <String>{};
    if (apiLista != null) {
      for (final raw in apiLista) {
        if (raw is Map) {
          final m = Map<String, dynamic>.from(raw);
          final id = (m['id'] ?? m['nome'] ?? '').toString();
          ids.add(id);
          base.add(m);
        }
      }
    }
    for (final extra in _complementosCatalogo) {
      if (!ids.contains(extra['id'].toString())) {
        base.add(Map<String, dynamic>.from(extra));
      }
    }
    return base;
  }

  /// Seção horizontal "Mais pedidos" inspirada no cardápio editorial de referência
  Widget _secaoMaisPedidosHorizontal(
    FFAppState estado,
    List<dynamic> catalogo,
  ) {
    final destaques = catalogo.take(5).toList();
    if (destaques.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Text(
            'Mais pedidos',
            style: TextStyle(
              color: _texto,
              fontSize: 17.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: destaques.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final item = destaques[i];
              final nome =
                  (getJsonField(item, r'''$.nome''') ?? 'Prato Sabor Local')
                      .toString();
              final preco = _precoNum(getJsonField(item, r'''$.preco'''));
              final nota = _notaItem(item);
              return GestureDetector(
                onTap: () => _abrirDetalhe(item),
                child: SizedBox(
                  width: 146,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 146,
                        height: 120,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _fotoProduto(
                              item,
                              width: 146,
                              height: 120,
                              radius: 14,
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: _botaoCoracaoSobreFoto(estado, item),
                            ),
                            Positioned(
                              right: 6,
                              bottom: 6,
                              child: _botaoMaisCompacto(estado, item),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        nome,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _texto,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          height: 1.18,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            _reaisDouble(preco),
                            style: const TextStyle(
                              color: _verde,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: _dourado,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            nota,
                            style: const TextStyle(
                              color: _textoSuave,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Container(height: 8, color: _fundoGelo),
      ],
    );
  }

  /// Linha editorial limpa sobre fundo branco (#FFFFFF) com foto 104x104 à direita
  Widget _linhaEditorialPrato(FFAppState estado, dynamic produtoItem) {
    final nome =
        (getJsonField(produtoItem, r'''$.nome''') ?? 'Prato Sabor Local')
            .toString();
    final desc = (getJsonField(produtoItem, r'''$.descricao''') ?? '').toString();
    final preco = _precoNum(getJsonField(produtoItem, r'''$.preco'''));
    final temDesc = _temDesconto(produtoItem);
    final pct = _descontoPct(produtoItem);
    final precoAntigo = preco / (1.0 - (pct / 100.0));
    final nota = _notaItem(produtoItem);

    return InkWell(
      onTap: () => _abrirDetalhe(produtoItem),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Esquerda: título #111827, descrição 2 linhas #6B7280, preço + riscado + ★ 4,9
            Expanded(
              child: SizedBox(
                height: 104,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nome,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _texto,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        if (desc.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            desc,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textoSuave,
                              fontSize: 12.5,
                              height: 1.32,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          _reaisDouble(preco),
                          style: const TextStyle(
                            color: _verde,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (temDesc) ...[
                          const SizedBox(width: 6),
                          Text(
                            _reaisDouble(precoAntigo),
                            style: const TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: _dourado,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          nota,
                          style: const TextStyle(
                            color: _textoSuave,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Direita: foto quadrada 104x104 (radius 14) + coração topo direito + botão "+" verde base direita
            SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _fotoProduto(
                    produtoItem,
                    width: 104,
                    height: 104,
                    radius: 14,
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: _botaoCoracaoSobreFoto(estado, produtoItem),
                  ),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: _botaoMaisCompacto(estado, produtoItem),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DebugFlutterFlowModelContext.maybeOf(context)
        ?.parentModelCallback
        ?.call(_model);

    final estado = FFAppState();
    final termoBusca = (_model.buscaCardapioTextController?.text ?? '').trim();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: Colors.white,
        body: SafeArea(
          top: true,
          bottom: false,
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Cabeçalho editorial branco limpo + busca integrada
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            FlutterFlowIconButton(
                              borderRadius: 12.0,
                              buttonSize: 42.0,
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: _texto,
                                size: 22.0,
                              ),
                              onPressed: () async {
                                if (Navigator.of(context).canPop()) {
                                  context.pop();
                                } else {
                                  context.goNamed('HomePage');
                                }
                              },
                            ),
                            const Expanded(
                              child: Text(
                                'Cardápio',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _texto,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => context.pushNamed('carrinho'),
                              child: SizedBox(
                                width: 42,
                                height: 42,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    const Icon(
                                      Icons.shopping_bag_outlined,
                                      color: _texto,
                                      size: 22,
                                    ),
                                    Positioned(
                                      right: 4,
                                      top: 5,
                                      child: Container(
                                        width: 17,
                                        height: 17,
                                        decoration: const BoxDecoration(
                                          color: _verde,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: const custom_widgets
                                            .CarrinhoSaborLocal(
                                          width: 17,
                                          height: 17,
                                          modo: 'badge',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Barra de busca em cinza-gelo #F6F7F9
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: TextFormField(
                            controller: _model.buscaCardapioTextController,
                            focusNode: _model.buscaCardapioFocusNode,
                            onChanged: (_) => EasyDebounce.debounce(
                              '_model.buscaCardapioTextController',
                              const Duration(milliseconds: 80),
                              () => safeSetState(() {}),
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText:
                                  'Buscar pratos, porções, bebidas ou doces...',
                              hintStyle: const TextStyle(
                                color: _textoSuave,
                                fontSize: 13.5,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: _verde,
                                  width: 1.2,
                                ),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              filled: true,
                              fillColor: _fundoGelo,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: _textoSuave,
                                size: 20,
                              ),
                              suffixIcon: termoBusca.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: _textoSuave,
                                      ),
                                      onPressed: () {
                                        _model.buscaCardapioTextController
                                            ?.clear();
                                        safeSetState(() {});
                                      },
                                    )
                                  : null,
                            ),
                            style: const TextStyle(
                              color: _texto,
                              fontSize: 14,
                            ),
                            cursorColor: _verde,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // ÚNICA barra de categorias com sublinhado verde #1B3B1A
                        Container(
                          height: 40,
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: _divisor, width: 1),
                            ),
                          ),
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            itemCount: _categoriasAbas.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 20),
                            itemBuilder: (context, idx) {
                              final cat = _categoriasAbas[idx];
                              final id = cat['id']!;
                              final ativo = _catSelecionada == id;
                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  _model.categoriaAtiva = id;
                                  safeSetState(() {});
                                },
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 9),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (id == 'favoritos') ...[
                                            Icon(
                                              ativo
                                                  ? Icons.favorite_rounded
                                                  : Icons
                                                      .favorite_border_rounded,
                                              size: 13.5,
                                              color:
                                                  ativo ? _verde : _vermelho,
                                            ),
                                            const SizedBox(width: 4),
                                          ],
                                          Text(
                                            cat['label']!,
                                            style: TextStyle(
                                              color:
                                                  ativo ? _verde : _textoSuave,
                                              fontSize: 13.5,
                                              fontWeight: ativo
                                                  ? FontWeight.w800
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      curve: const Cubic(0.23, 1, 0.32, 1),
                                      height: 2.5,
                                      width: ativo ? 28 : 0,
                                      decoration: BoxDecoration(
                                        color: _verde,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Corpo editorial em fundo branco com Mais pedidos + Lista vertical limpa
                  Expanded(
                    child: FutureBuilder<ApiCallResponse>(
                      future: _futureProdutos,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return _construirSkeletonCardapio();
                        }

                        final apiProdutos = snapshot.hasData
                            ? ListarProdutosCall.produtos(
                                snapshot.data!.jsonBody,
                              )?.toList()
                            : null;
                        final catalogoCompleto = _mesclarCatalogo(apiProdutos);

                        return AnimatedBuilder(
                          animation: estado,
                          builder: (context, _) {
                            final ehFavoritos = _catSelecionada == 'favoritos';
                            var filtrados = functions
                                .filtrarProdutos(
                                  catalogoCompleto,
                                  termoBusca,
                                  ehFavoritos ? 'todos' : _catSelecionada,
                                )
                                .toList();

                            if (ehFavoritos) {
                              filtrados = filtrados
                                  .where(
                                    (p) => estado.isFavorito(
                                      (getJsonField(p, r'''$.id''') ??
                                              getJsonField(p, r'''$.nome''') ??
                                              '')
                                          .toString()
                                          .trim(),
                                    ),
                                  )
                                  .toList();
                            }

                            final mostrarMaisPedidos =
                                termoBusca.isEmpty && _catSelecionada == 'todos';

                            if (filtrados.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    0,
                                    24,
                                    100,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        ehFavoritos
                                            ? Icons.favorite_border_rounded
                                            : Icons.search_off_rounded,
                                        size: 40,
                                        color: _textoSuave,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        ehFavoritos
                                            ? 'Nenhum prato favoritado ainda'
                                            : 'Nenhum item encontrado',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: _texto,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        ehFavoritos
                                            ? 'Toque no coração de qualquer prato para salvar seus favoritos.'
                                            : 'Tente outro termo ou categoria do cardápio.',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: _textoSuave,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      TextButton(
                                        onPressed: () {
                                          _model.categoriaAtiva = 'todos';
                                          _model.buscaCardapioTextController
                                              ?.clear();
                                          safeSetState(() {});
                                        },
                                        child: const Text(
                                          'Ver todos os itens',
                                          style: TextStyle(
                                            color: _verde,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            final temSacola = estado.carrinhoItens.isNotEmpty;
                            final bottomPad = 112.0 +
                                (temSacola ? 94.0 : 0.0) +
                                MediaQuery.paddingOf(context).bottom;

                            String tituloLista() {
                              if (termoBusca.isNotEmpty) {
                                return 'Resultados (${filtrados.length})';
                              }
                              for (final a in _categoriasAbas) {
                                if (a['id'] == _catSelecionada) {
                                  return a['id'] == 'todos'
                                      ? 'Todo o cardápio'
                                      : a['label']!;
                                }
                              }
                              return 'Cardápio';
                            }

                            return RefreshIndicator(
                              color: _verde,
                              onRefresh: () async {
                                setState(() {
                                  _futureProdutos = ListarProdutosCall.call();
                                });
                                await _futureProdutos;
                              },
                              child: CustomScrollView(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                slivers: [
                                  if (mostrarMaisPedidos)
                                    SliverToBoxAdapter(
                                      child: _secaoMaisPedidosHorizontal(
                                        estado,
                                        catalogoCompleto,
                                      ),
                                    ),
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        16,
                                        16,
                                        4,
                                      ),
                                      child: Text(
                                        tituloLista(),
                                        style: const TextStyle(
                                          color: _texto,
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        final item = filtrados[index];
                                        return Column(
                                          children: [
                                            _linhaEditorialPrato(estado, item),
                                            if (index < filtrados.length - 1)
                                              const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                ),
                                                child: Divider(
                                                  height: 1,
                                                  color: _divisor,
                                                ),
                                              ),
                                          ],
                                        );
                                      },
                                      childCount: filtrados.length,
                                    ),
                                  ),
                                  SliverToBoxAdapter(
                                    child: SizedBox(height: bottomPad),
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
              // Sacola flutuante + Barra de Navegação inferior ancorada no rodapé
              const Positioned(
                left: 0.0,
                right: 0.0,
                bottom: 0.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    custom_widgets.SacolaFlutuanteSaborMineiro(
                      width: double.infinity,
                    ),
                    custom_widgets.BarraNavegacaoBolhaSaborLocal(
                      width: double.infinity,
                      abaAtiva: 'cardapio',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
