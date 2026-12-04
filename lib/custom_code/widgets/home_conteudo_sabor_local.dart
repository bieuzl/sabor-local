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

class HomeConteudoSaborLocal extends StatefulWidget {
  const HomeConteudoSaborLocal({
    super.key,
    this.width,
    this.height,
    this.buscaController,
  });

  final double? width;
  final double? height;
  final TextEditingController? buscaController;

  @override
  State<HomeConteudoSaborLocal> createState() => _HomeConteudoSaborLocalState();
}

class _HomeConteudoSaborLocalState extends State<HomeConteudoSaborLocal> {
  // Sistema visual moderno Sabor Mineiro
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeBannerFim = Color(0xFF295427);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _vermelhoCoracao = Color(0xFFD9381E);
  static const Color _fundoGelo = Color(0xFFF6F7F9);
  static const Color _divisor = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);

  static const String _produtosUrl =
      'https://x8ki-letl-twmt.n7.xano.io/api:H0N82CTu/produto';

  static List<Map<String, dynamic>> _cacheProdutos = [];

  static final List<Map<String, dynamic>> _fallbackProdutos = [
    {
      'id': 1,
      'nome': 'Tutu à Mineira',
      'descricao':
          'Feijão refogado com farinha de mandioca, torresmo crocante, couve, ovo e arroz.',
      'preco': 32.23,
      'categoria': 'prato principal',
      'url_imagem':
          'https://i.ibb.co/JR7dZt9r/Gemini-Generated-Image-qn6o5mqn6o5mqn6o.jpg',
    },
    {
      'id': 2,
      'nome': 'Frango com quiabo',
      'descricao':
          'Coxas e sobrecoxas em molho caseiro com quiabo refogado, angu cremoso e arroz.',
      'preco': 30.32,
      'categoria': 'prato principal',
      'url_imagem':
          'https://i.ibb.co/Lzrw5GDw/Gemini-Generated-Image-40m1hu40m1hu40m1.jpg',
    },
    {
      'id': 3,
      'nome': 'Feijoada Mineira',
      'descricao':
          'Feijoada completa com carnes suínas, linguiça, couve, farofa, laranja e arroz.',
      'preco': 45.0,
      'categoria': 'prato principal',
      'url_imagem':
          'https://i.ibb.co/twVnxQnn/Gemini-Generated-Image-4uzvdj4uzvdj4uzv.jpg',
    },
    {
      'id': 4,
      'nome': 'Vaca Atolada',
      'descricao':
          'Costela bovina cozida lentamente com mandioca macia, ervas, arroz e cheiro-verde.',
      'preco': 38.0,
      'categoria': 'prato principal',
      'url_imagem':
          'https://i.ibb.co/XxbbHF9W/Gemini-Generated-Image-ol36lmol36lmol36.jpg',
    },
    {
      'id': 5,
      'nome': 'Tropeiro',
      'descricao':
          'Feijão tropeiro com linguiça, bacon, torresmo, ovo, farofa, couve e arroz.',
      'preco': 34.0,
      'categoria': 'prato principal',
      'url_imagem':
          'https://i.ibb.co/3YrbVfw2/Gemini-Generated-Image-dfxxzwdfxxzwdfxx.jpg',
    },
    {
      'id': 6,
      'nome': 'Bambá de Couve',
      'descricao':
          'Mingau de milho cremoso com couve refogada, linguiça frita, torresmo e arroz.',
      'preco': 28.0,
      'categoria': 'prato principal',
      'url_imagem':
          'https://i.ibb.co/bR2WjrCv/Gemini-Generated-Image-tsl90utsl90utsl9.jpg',
    },
  ];

  static const List<Map<String, dynamic>> _complementosCatalogoHome = [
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
      'entrega_gratis': true,
      'url_imagem':
          'https://i.ibb.co/twVnxQnn/Gemini-Generated-Image-4uzvdj4uzvdj4uzv.jpg',
      'asset_imagem': 'assets/images/cat_ofertas_mineira.jpg',
    },
  ];

  static const List<Map<String, String>> _abasCategorias = [
    {'id': 'destaques', 'label': 'Destaques'},
    {'id': 'pratos', 'label': 'Pratos Feitos'},
    {'id': 'porcoes', 'label': 'Porções'},
    {'id': 'bebidas', 'label': 'Bebidas'},
    {'id': 'sobremesas', 'label': 'Sobremesas'},
  ];

  TextEditingController? _buscaInterno;
  String _abaSelecionada = 'destaques';
  bool _somenteFavoritos = false;
  bool _carregandoInicial = false;

  final PageController _bannerPageCtrl = PageController(viewportFraction: 1.0);
  int _slideBannerAtual = 0;
  Timer? _bannerTimer;
  static const int _totalSlidesBanner = 4;

  late List<Map<String, dynamic>> _produtos;

  TextEditingController get _buscaCtrl =>
      widget.buscaController ?? (_buscaInterno ??= TextEditingController());

  void _onBuscaChanged() {
    if (mounted) setState(() {});
  }

  List<BoxShadow> get _sombraSuave => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  @override
  void initState() {
    super.initState();
    _buscaCtrl.addListener(_onBuscaChanged);
    if (_cacheProdutos.isNotEmpty) {
      _produtos = List<Map<String, dynamic>>.from(_cacheProdutos);
      _carregandoInicial = false;
    } else {
      _produtos = List<Map<String, dynamic>>.from(_fallbackProdutos);
      _carregandoInicial = true;
    }
    _carregarProdutos();
    _iniciarTimerBanner();
  }

  void _iniciarTimerBanner() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_bannerPageCtrl.hasClients) return;
      final proximo = (_slideBannerAtual + 1) % _totalSlidesBanner;
      _bannerPageCtrl.animateToPage(
        proximo,
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _aplicarCupomFamilia25(FFAppState estado) {
    if (estado.vibracaoESons) {
      HapticFeedback.lightImpact();
    }
    estado.update(() {
      estado.cupomCodigo = 'FAMILIA25';
      estado.cupomPercentual = 25.0;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: _verde,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 2400),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: const Text(
            'Cupom FAMILIA25 (25% OFF) aplicado na sua sacola!',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
  }

  @override
  void didUpdateWidget(covariant HomeConteudoSaborLocal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.buscaController != widget.buscaController) {
      (oldWidget.buscaController ?? _buscaInterno)
          ?.removeListener(_onBuscaChanged);
      _buscaCtrl.addListener(_onBuscaChanged);
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerPageCtrl.dispose();
    _buscaCtrl.removeListener(_onBuscaChanged);
    _buscaInterno?.dispose();
    super.dispose();
  }

  Future<void> _carregarProdutos() async {
    try {
      final resp = await http
          .get(Uri.parse(_produtosUrl))
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final decoded = jsonDecode(resp.body);
        if (decoded is List) {
          final lista = decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .where((e) => (e['nome']?.toString().trim() ?? '').isNotEmpty)
              .toList();
          if (lista.isNotEmpty) {
            _cacheProdutos = lista;
            setState(() {
              _produtos = List<Map<String, dynamic>>.from(lista);
              _carregandoInicial = false;
            });
            return;
          }
        }
      }
    } catch (_) {
      // Mantém lista em cache/fallback
    }
    if (mounted && _carregandoInicial) {
      setState(() => _carregandoInicial = false);
    }
  }

  List<Map<String, dynamic>> _catalogoCompleto() {
    final resultado = <Map<String, dynamic>>[];
    final idsVistos = <String>{};
    final nomesVistos = <String>{};

    void adicionar(Map<String, dynamic> item) {
      final id = (item['id'] ?? '').toString().trim().toLowerCase();
      final nome = (item['nome'] ?? '').toString().trim().toLowerCase();
      if (nome.isEmpty) return;
      if (id.isNotEmpty && idsVistos.contains(id)) return;
      if (nomesVistos.contains(nome)) return;
      if (id.isNotEmpty) idsVistos.add(id);
      nomesVistos.add(nome);
      resultado.add(Map<String, dynamic>.from(item));
    }

    for (final p in _produtos) {
      adicionar(p);
    }
    for (final c in _complementosCatalogoHome) {
      adicionar(c);
    }
    return resultado;
  }

  bool _ehPorcao(Map<String, dynamic> p) {
    final cat = (p['categoria'] ?? '').toString().toLowerCase();
    final nome = (p['nome'] ?? '').toString().toLowerCase();
    return cat.contains('porç') ||
        cat.contains('porc') ||
        cat.contains('petisco') ||
        cat.contains('entrada') ||
        nome.contains('porção') ||
        nome.contains('porcao') ||
        nome.contains('torresmo') ||
        nome.contains('pão de queijo') ||
        nome.contains('pao de queijo') ||
        nome.contains('bolinho');
  }

  bool _ehSobremesa(Map<String, dynamic> p) {
    final cat = (p['categoria'] ?? '').toString().toLowerCase();
    final nome = (p['nome'] ?? '').toString().toLowerCase();
    return cat.contains('sobrem') ||
        cat.contains('doce') ||
        nome.contains('romeu') ||
        nome.contains('doce de leite') ||
        nome.contains('pudim') ||
        nome.contains('goiabada') ||
        nome.contains('brigadeiro');
  }

  bool _ehBebida(Map<String, dynamic> p) {
    final cat = (p['categoria'] ?? '').toString().toLowerCase();
    final nome = (p['nome'] ?? '').toString().toLowerCase();
    if (cat.contains('bebida') ||
        cat.contains('drink') ||
        cat.contains('suco')) {
      return true;
    }
    if (cat.contains('prato') ||
        cat.contains('comida') ||
        cat.contains('refei') ||
        cat.contains('combo')) {
      return false;
    }
    return nome.contains('suco') ||
        nome.contains('limonada') ||
        nome.contains('refrigerante') ||
        nome.contains('coca') ||
        nome.contains('guaran') ||
        nome.contains('agua') ||
        nome.contains('água') ||
        nome.contains('cafe') ||
        nome.contains('café') ||
        nome.contains('cerveja') ||
        nome.contains('drink') ||
        nome.contains('vitamina');
  }

  bool _pertenceCategoria(Map<String, dynamic> item, String aba) {
    switch (aba) {
      case 'pratos':
        return !_ehBebida(item) && !_ehPorcao(item) && !_ehSobremesa(item);
      case 'porcoes':
        return _ehPorcao(item);
      case 'bebidas':
        return _ehBebida(item);
      case 'sobremesas':
        return _ehSobremesa(item);
      case 'destaques':
      default:
        return true;
    }
  }

  double _precoNumero(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString().replaceAll(',', '.')) ?? 0.0;
  }

  String _formatarReais(dynamic v) {
    final valor = _precoNumero(v);
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  int _descontoPct(Map<String, dynamic> item) {
    final id = (item['id'] ?? '').toString().trim();
    switch (id) {
      case '3':
      case 'cmb_almoco_casal':
        return 25;
      case '1':
      case 'por_torresmo_barriga':
        return 18;
      case '5':
      case 'sob_romeu_julieta':
        return 15;
    }
    final raw = (item['id'] ?? item['nome'] ?? '1').toString().hashCode.abs();
    const opcoes = [15, 18, 12, 20, 10];
    return opcoes[raw % opcoes.length];
  }

  String _precoAntigoFormatado(Map<String, dynamic> item) {
    final atual = _precoNumero(item['preco']);
    final pct = _descontoPct(item);
    final antigo = atual / (1.0 - (pct / 100.0));
    return _formatarReais(antigo);
  }

  String _notaPrato(Map<String, dynamic> item) {
    final raw = (item['id'] ?? item['nome'] ?? '1').toString().hashCode.abs();
    const notas = ['4,9', '4,8', '5,0', '4,9', '4,7'];
    return notas[raw % notas.length];
  }

  bool _temOferta(Map<String, dynamic> item) {
    if (item['em_oferta'] == true) return true;
    final id = (item['id'] ?? '').toString().trim();
    if (id == '1' ||
        id == '3' ||
        id == '5' ||
        id == 'por_torresmo_barriga' ||
        id == 'sob_romeu_julieta' ||
        id == 'cmb_almoco_casal') {
      return true;
    }
    final nome = (item['nome'] ?? '').toString().toLowerCase();
    return nome.contains('feijoada') ||
        nome.contains('tutu') ||
        nome.contains('tropeiro') ||
        nome.contains('torresmo') ||
        nome.contains('romeu') ||
        nome.contains('combo');
  }

  int _rankMaisPedido(Map<String, dynamic> item) {
    final id = (item['id'] ?? '').toString().trim();
    final nome = (item['nome'] ?? '').toString().toLowerCase();
    if (id == '3' || nome.contains('feijoada')) return 1;
    if (id == '5' || nome.contains('tropeiro')) return 2;
    if (id == '1' || nome.contains('tutu')) return 3;
    if (id == 'cmb_almoco_casal' || nome.contains('combo casal')) return 4;
    if (id == 'por_torresmo_barriga' || nome.contains('torresmo')) return 5;
    if (id == '4' || nome.contains('vaca atolada')) return 6;
    return 999;
  }

  bool _ehMaisPedido(Map<String, dynamic> item) => _rankMaisPedido(item) < 999;

  void _abrirProduto(Map<String, dynamic> produto) {
    context.pushNamed(
      'descricao',
      queryParameters: {
        'produto': serializeParam(produto, ParamType.JSON),
      }.withoutNulls,
      extra: <String, dynamic>{'produto': produto},
    );
  }

  void _abrirCardapio([String? categoria]) {
    if (categoria == null || categoria.isEmpty) {
      context.goNamed('cardapio');
      return;
    }
    context.pushNamed(
      'cardapio',
      queryParameters: {
        'categoriaInicial': serializeParam(categoria, ParamType.String),
      }.withoutNulls,
    );
  }

  int _qtdNaSacola(FFAppState estado, Map<String, dynamic> produto) {
    final id = produto['id']?.toString().trim() ?? '';
    if (id.isEmpty) return 0;
    int soma = 0;
    for (final e in estado.carrinhoItens.whereType<Map>()) {
      if (e['id']?.toString() == id) {
        soma += (e['quantidade'] as int?) ?? 1;
      }
    }
    return soma;
  }

  void _alterarQtdRapida(Map<String, dynamic> produto, int delta) {
    HapticFeedback.lightImpact();
    final id = produto['id']?.toString().trim() ?? '';
    final nome = produto['nome']?.toString().trim() ?? '';
    if (id.isEmpty || nome.isEmpty) return;
    final precoCentavos = (_precoNumero(produto['preco']) * 100).round();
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
        'url_imagem': produto['url_imagem']?.toString() ?? '',
        'precoCentavos': precoCentavos,
        'quantidade': delta,
      });
    }
    estado.update(() => estado.carrinhoItens = itens);
  }

  Widget _shimmerBox({
    double? width,
    required double height,
    double radius = 16,
  }) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(radius),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 1100.ms, color: Colors.white.withValues(alpha: 0.7));
  }

  Widget _construirSkeletonHome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _shimmerBox(height: 36, radius: 12),
        const SizedBox(height: 12),
        _shimmerBox(height: 146, radius: 18),
        const SizedBox(height: 16),
        _shimmerBox(height: 36, radius: 10),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _shimmerBox(height: 210, radius: 16)),
            const SizedBox(width: 12),
            Expanded(child: _shimmerBox(height: 210, radius: 16)),
          ],
        ),
      ],
    );
  }

  Widget _imagemRede(
    String url, {
    String assetFallback = '',
    double? width,
    double? height,
    double radius = 0,
  }) {
    final placeholder = Container(
      width: width,
      height: height,
      color: _fundoGelo,
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_rounded,
        color: _textoSuave,
        size: 28,
      ),
    );

    Widget assetOuPlaceholder() {
      final asset = assetFallback.trim();
      if (asset.isEmpty) return placeholder;
      return Image.asset(
        asset,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }

    final Widget widgetImg;
    if (url.trim().isEmpty) {
      widgetImg = assetOuPlaceholder();
    } else {
      widgetImg = CachedNetworkImage(
        imageUrl: url,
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
        errorWidget: (_, __, ___) => assetOuPlaceholder(),
      );
    }

    if (radius > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: widgetImg,
      );
    }
    return widgetImg;
  }

  /// Faixa discreta sincronizada com cálculo real de distância, tempo e taxa de entrega
  Widget _faixaInfoDiscreta(FFAppState estado) {
    final foraArea = estado.entregaForaDeArea;
    final calculando = estado.entregaCalculando;
    final faixaTempo = estado.entregaFaixaTempo;
    final distTxt = estado.entregaDistanciaTexto;
    final subtotalCentavos = estado.carrinhoItens.whereType<Map>().fold<int>(
          0,
          (soma, item) =>
              soma +
              ((item['precoCentavos'] as int?) ?? 0) *
                  ((item['quantidade'] as int?) ?? 1),
        );
    final freteGratisAtivo =
        !foraArea && subtotalCentavos >= FFAppState.kMetaFreteGratisCentavos;

    if (foraArea) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.location_off_rounded,
              size: 16,
              color: Color(0xFFD9381E),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Endereço fora da área de entrega ($distTxt • Máx. 25 km)',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFB91C1C),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final textoTaxa = calculando
        ? 'Calculando entrega...'
        : (freteGratisAtivo
            ? 'Entrega grátis'
            : 'Taxa ${estado.entregaTaxaBaseFormatada} • Grátis > R\$ 59,90');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _sombraSuave,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            freteGratisAtivo
                ? Icons.verified_rounded
                : Icons.two_wheeler_rounded,
            size: 15,
            color: freteGratisAtivo ? const Color(0xFF1F7A3A) : _verde,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              textoTaxa,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: freteGratisAtivo ? const Color(0xFF1F7A3A) : _texto,
                fontSize: 11.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '•',
              style: TextStyle(
                color: _textoSuave,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Icon(Icons.schedule_rounded, size: 14, color: _dourado),
          const SizedBox(width: 4),
          Text(
            faixaTempo,
            style: const TextStyle(
              color: _textoSuave,
              fontSize: 11.8,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// Carrossel interativo de promoções/apresentação (4 slides, 5s auto, imagem grande 48% à direita)
  Widget _carrosselPromocoesHome(FFAppState estado) {
    final slides = <Map<String, dynamic>>[
      {
        'badgePrefix': 'Cupom ',
        'badge': 'FAMILIA25',
        'titulo': '25% OFF nos\nCombos',
        'subtitulo': 'Sabor mineiro completo para dividir',
        'cta': 'Usar cupom',
        'img':
            'https://i.ibb.co/twVnxQnn/Gemini-Generated-Image-4uzvdj4uzvdj4uzv.jpg',
        'asset': 'assets/images/cat_ofertas_mineira.jpg',
        'acao': () => _aplicarCupomFamilia25(estado),
      },
      {
        'badgePrefix': '',
        'badge': 'ENTREGA GRÁTIS',
        'titulo': 'Entrega Grátis\nacima de R\$ 59,90',
        'subtitulo': 'Vila Mariana & região da Paulista',
        'cta': 'Ver cardápio',
        'img':
            'https://i.ibb.co/JR7dZt9r/Gemini-Generated-Image-qn6o5mqn6o5mqn6o.jpg',
        'asset': 'assets/images/cat_ofertas_mineira.jpg',
        'acao': () => _abrirCardapio(),
      },
      {
        'badgePrefix': '',
        'badge': 'FOGÃO A LENHA',
        'titulo': 'Cozinha Mineira\nArtesanal',
        'subtitulo': 'Pratos preparados na hora com carinho',
        'cta': 'Explorar pratos',
        'img':
            'https://i.ibb.co/3YrbVfw2/Gemini-Generated-Image-dfxxzwdfxxzwdfxx.jpg',
        'asset': 'assets/images/cat_ofertas_mineira.jpg',
        'acao': () {
          setState(() {
            _somenteFavoritos = false;
            _abaSelecionada = 'pratos';
          });
        },
      },
      {
        'badgePrefix': '',
        'badge': 'ACOMPANHAMENTOS',
        'titulo': 'Porções &\nSobremesas',
        'subtitulo': 'Perfeitos para completar seu pedido',
        'cta': 'Ver opções',
        'img': '',
        'asset': 'assets/images/cat_porcoes_mineira.jpg',
        'acao': () {
          setState(() {
            _somenteFavoritos = false;
            _abaSelecionada = 'porcoes';
          });
        },
      },
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 164,
          child: PageView.builder(
            controller: _bannerPageCtrl,
            itemCount: slides.length,
            onPageChanged: (idx) {
              setState(() => _slideBannerAtual = idx);
              _iniciarTimerBanner();
            },
            itemBuilder: (context, index) {
              final s = slides[index];
              final badgePrefix = s['badgePrefix'] as String;
              final badge = s['badge'] as String;
              final titulo = s['titulo'] as String;
              final subtitulo = s['subtitulo'] as String;
              final cta = s['cta'] as String;
              final imgUrl = s['img'] as String;
              final assetImg = s['asset'] as String;
              final acao = s['acao'] as VoidCallback;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final larguraCard = constraints.maxWidth;
                    final larguraFoto = larguraCard * 0.48;
                    return _ToqueEscalaSuave(
                      escalaPressionado: 0.985,
                      onTap: acao,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: _verde.withValues(alpha: 0.16),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Fundo verde escuro Sabor Mineiro
                              Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [_verde, _verdeBannerFim],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                              ),
                              // Imagem grande sangrada ocupando ~48% à direita
                              Positioned(
                                top: 0,
                                bottom: 0,
                                right: 0,
                                width: larguraFoto,
                                child: _imagemRede(
                                  imgUrl,
                                  assetFallback: assetImg,
                                  width: larguraFoto,
                                  height: 164,
                                ),
                              ),
                              // Transição suave em gradiente do verde escuro sobre a borda esquerda da foto
                              Positioned(
                                top: 0,
                                bottom: 0,
                                right: 0,
                                width: larguraFoto + 28,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      stops: const [0.0, 0.28, 0.62, 1.0],
                                      colors: [
                                        _verde,
                                        _verde.withValues(alpha: 0.88),
                                        _verde.withValues(alpha: 0.22),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // Conteúdo à esquerda com respiro simétrico para nunca cortar na transição
                              Positioned(
                                left: 18,
                                top: 14,
                                bottom: 14,
                                right: larguraFoto * 0.84,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (badgePrefix.isNotEmpty)
                                          Text(
                                            badgePrefix,
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.88),
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              badge,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: _verde,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          titulo,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 17.5,
                                            fontWeight: FontWeight.w900,
                                            height: 1.10,
                                            letterSpacing: -0.25,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          subtitulo,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.86),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 13,
                                        vertical: 5.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _dourado,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        cta,
                                        style: const TextStyle(
                                          color: _verde,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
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
            },
          ),
        ),
        const SizedBox(height: 9),
        // Indicadores de página (dots)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (i) {
            final ativo = i == _slideBannerAtual;
            return GestureDetector(
              onTap: () {
                _bannerPageCtrl.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeOutCubic,
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3.5),
                width: ativo ? 20 : 6.5,
                height: 6.5,
                decoration: BoxDecoration(
                  color: ativo ? _verde : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  /// Barra ÚNICA horizontal de categorias com fade-out suave (ShaderMask) + botão compacto de Favoritos
  Widget _barraUnicaCategorias(FFAppState estado) {
    final qtdFav = estado.favoritosIds.length;
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _divisor, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (Rect bounds) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 0.84, 1.0],
                  colors: [Colors.black, Colors.black, Colors.transparent],
                ).createShader(bounds),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(right: 22),
                  itemCount: _abasCategorias.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 18),
                  itemBuilder: (context, index) {
                    final aba = _abasCategorias[index];
                    final id = aba['id']!;
                    final ativo = !_somenteFavoritos && _abaSelecionada == id;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _somenteFavoritos = false;
                          _abaSelecionada = id;
                        });
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: Text(
                              aba['label']!,
                              style: TextStyle(
                                color: ativo ? _verde : _textoSuave,
                                fontSize: 13.5,
                                fontWeight:
                                    ativo ? FontWeight.w800 : FontWeight.w500,
                                letterSpacing: -0.1,
                              ),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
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
            ),
          ),
          const SizedBox(width: 6),
          // Botão compacto de Favoritos
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Material(
              color: _somenteFavoritos ? _verde : Colors.white,
              borderRadius: BorderRadius.circular(99),
              child: InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _somenteFavoritos = !_somenteFavoritos);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: _somenteFavoritos ? null : _sombraSuave,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _somenteFavoritos
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 14,
                        color: _somenteFavoritos
                            ? _dourado
                            : _vermelhoCoracao,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        qtdFav > 0 ? 'Fav ($qtdFav)' : 'Favoritos',
                        style: TextStyle(
                          color: _somenteFavoritos ? Colors.white : _texto,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _botaoFavorito({
    required FFAppState estado,
    required Map<String, dynamic> item,
  }) {
    final id = (item['id'] ?? item['nome'] ?? '').toString().trim();
    final fav = estado.isFavorito(id);
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.lightImpact();
          estado.toggleFavorito(id, produto: item);
        },
        child: SizedBox(
          width: 30,
          height: 30,
          child: Center(
            child: AnimatedScale(
              scale: fav ? 1.14 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: Icon(
                fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 16,
                color: fav ? _vermelhoCoracao : _textoSuave,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Botão rápido "+" em #1B3B1A que vira stepper "- 1 +" ao adicionar (com feedback tátil de escala)
  Widget _botaoMaisOuStepper({
    required FFAppState estado,
    required Map<String, dynamic> item,
  }) {
    final qtd = _qtdNaSacola(estado, item);

    if (qtd <= 0) {
      return _ToqueEscalaSuave(
        escalaPressionado: 0.88,
        onTap: () => _alterarQtdRapida(item, 1),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: _verde,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: _verde.withValues(alpha: 0.30),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
      );
    }

    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: _verde,
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: _verde.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => _alterarQtdRapida(item, -1),
            borderRadius: BorderRadius.circular(99),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Icon(
                qtd == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
                color: Colors.white,
                size: 14,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              '$qtd',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          InkWell(
            onTap: () => _alterarQtdRapida(item, 1),
            borderRadius: BorderRadius.circular(99),
            child: const Padding(
              padding: EdgeInsets.all(5),
              child: Icon(
                Icons.add_rounded,
                color: _dourado,
                size: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Card horizontal com foco máximo na foto (Referências Home 2 & 3)
  Widget _cartaoHorizontal({
    required FFAppState estado,
    required Map<String, dynamic> item,
  }) {
    final nome = item['nome']?.toString() ?? 'Prato Mineiro';
    final img = item['url_imagem']?.toString() ?? '';
    final assetImg = item['asset_imagem']?.toString() ?? '';
    final nota = _notaPrato(item);
    final mostrarPromo = _temOferta(item);

    return _ToqueEscalaSuave(
      escalaPressionado: 0.96,
      onTap: () => _abrirProduto(item),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 12, bottom: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _sombraSuave,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto protagonista (BorderRadius 16) + coração topo direito + "+" / stepper base direita
            SizedBox(
              width: 180,
              height: 124,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: _imagemRede(
                      img,
                      assetFallback: assetImg,
                      width: 180,
                      height: 124,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _botaoFavorito(estado: estado, item: item),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: _botaoMaisOuStepper(estado: estado, item: item),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _texto,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.18,
                      ),
                    ),
                    Row(
                      children: [
                        // Preço em pílula limpa
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: _verde.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            _formatarReais(item['preco']),
                            style: const TextStyle(
                              color: _verde,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (mostrarPromo)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              _precoAntigoFormatado(item),
                              style: const TextStyle(
                                color: _textoSuave,
                                fontSize: 10,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          )
                        else ...[
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: _dourado,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            nota,
                            style: const TextStyle(
                              color: _texto,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Card vertical limpo em branco puro com foco na foto, sem bordas pesadas
  Widget _cardPratoDaCasa(FFAppState estado, Map<String, dynamic> item) {
    final nome = item['nome']?.toString() ?? 'Prato da Casa';
    final desc = item['descricao']?.toString() ??
        'Receita artesanal mineira preparada na hora.';
    final img = item['url_imagem']?.toString() ?? '';
    final assetImg = item['asset_imagem']?.toString() ?? '';
    final mostrarPromo = _temOferta(item);
    final nota = _notaPrato(item);

    return _ToqueEscalaSuave(
      escalaPressionado: 0.97,
      onTap: () => _abrirProduto(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _sombraSuave,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Foto protagonista à esquerda (104x104, radius 16) com coração discreto no canto superior direito
            SizedBox(
              width: 104,
              height: 104,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _imagemRede(
                    img,
                    assetFallback: assetImg,
                    width: 104,
                    height: 104,
                    radius: 16,
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: _botaoFavorito(estado: estado, item: item),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _texto,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _textoSuave,
                      fontSize: 12.5,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Preço em pílula limpa
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _verde.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          _formatarReais(item['preco']),
                          style: const TextStyle(
                            color: _verde,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      if (mostrarPromo) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _precoAntigoFormatado(item),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textoSuave,
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.star_rounded,
                          size: 13.5,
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
                      const Spacer(),
                      _botaoMaisOuStepper(estado: estado, item: item),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cabecalhoSecao(
    String titulo, {
    String? acao,
    VoidCallback? onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _texto,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (acao != null && onTap != null)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    acao,
                    style: const TextStyle(
                      color: _verde,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: _verde,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _secaoPecaDeNovo(FFAppState estado) {
    final pedidos = estado.pedidosUsuario.whereType<Map>().toList();
    if (pedidos.isEmpty) return const SizedBox.shrink();

    final itensUnicos = <Map<String, dynamic>>[];
    final idsVistos = <String>{};
    for (final p in pedidos) {
      final rawItens = p['itens'];
      if (rawItens is List) {
        for (final raw in rawItens.whereType<Map>()) {
          final id = raw['id']?.toString().trim() ?? '';
          final nome = raw['nome']?.toString().trim() ?? '';
          if (nome.isEmpty || !idsVistos.add(id.isEmpty ? nome : id)) continue;
          final precoC = (raw['precoCentavos'] as int?) ?? 0;
          itensUnicos.add({
            'id': id.isEmpty ? nome : id,
            'nome': nome,
            'url_imagem': raw['url_imagem']?.toString() ?? '',
            'preco': precoC / 100.0,
            'descricao': 'Seu favorito do último pedido',
          });
          if (itensUnicos.length >= 5) break;
        }
      }
      if (itensUnicos.length >= 5) break;
    }
    if (itensUnicos.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cabecalhoSecao(
          'Peça de novo',
          acao: 'Ver pedidos',
          onTap: () => context.goNamed('MeusPedidos'),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: itensUnicos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final item = itensUnicos[idx];
              final img = item['url_imagem']?.toString() ?? '';
              return Container(
                width: 228,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _sombraSuave,
                ),
                child: Row(
                  children: [
                    _imagemRede(img, width: 64, height: 64, radius: 12),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item['nome']?.toString() ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _texto,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatarReais(item['preco']),
                                style: const TextStyle(
                                  color: _verde,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              _botaoMaisOuStepper(estado: estado, item: item),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  List<Map<String, dynamic>> _filtrarCatalogo(
    List<Map<String, dynamic>> catalogo,
    FFAppState estado,
  ) {
    if (_somenteFavoritos) {
      final favs = catalogo
          .where(
            (p) => estado.isFavorito(
              (p['id'] ?? p['nome'] ?? '').toString().trim(),
            ),
          )
          .toList();
      final idsJa = favs
          .map((e) => (e['id'] ?? e['nome'] ?? '').toString().trim())
          .toSet();
      for (final snap in estado.favoritosProdutosList) {
        final sid = (snap['id'] ?? snap['nome'] ?? '').toString().trim();
        if (sid.isEmpty || !estado.isFavorito(sid) || idsJa.contains(sid)) {
          continue;
        }
        favs.add(snap);
        idsJa.add(sid);
      }
      return favs;
    }
    return catalogo
        .where((p) => _pertenceCategoria(p, _abaSelecionada))
        .toList();
  }

  String _tituloAbaAtiva() {
    if (_somenteFavoritos) return 'Meus Favoritos';
    for (final a in _abasCategorias) {
      if (a['id'] == _abaSelecionada) return a['label']!;
    }
    return 'Destaques';
  }

  @override
  Widget build(BuildContext context) {
    if (_carregandoInicial && _cacheProdutos.isEmpty) {
      return _construirSkeletonHome();
    }

    final estado = FFAppState();
    return AnimatedBuilder(
      animation: estado,
      builder: (context, _) {
        final catalogo = _catalogoCompleto();
        final busca = _buscaCtrl.text.trim().toLowerCase();
        final resultadosBusca = busca.isEmpty
            ? const <Map<String, dynamic>>[]
            : catalogo.where((p) {
                final n = p['nome']?.toString().toLowerCase() ?? '';
                final d = p['descricao']?.toString().toLowerCase() ?? '';
                final c = p['categoria']?.toString().toLowerCase() ?? '';
                return n.contains(busca) ||
                    d.contains(busca) ||
                    c.contains(busca);
              }).toList();

        final mostrandoFiltro =
            _somenteFavoritos || _abaSelecionada != 'destaques';
        final itensFiltrados = mostrandoFiltro
            ? _filtrarCatalogo(catalogo, estado)
            : const <Map<String, dynamic>>[];

        final maisPedidos = catalogo.where(_ehMaisPedido).toList()
          ..sort((a, b) => _rankMaisPedido(a).compareTo(_rankMaisPedido(b)));
        final pratosPrincipais =
            _produtos.where((p) => !_ehBebida(p)).toList();
        final pratosDaCasa = (pratosPrincipais.isNotEmpty
                ? pratosPrincipais
                : _produtos)
            .toList();

        return SizedBox(
          width: widget.width ?? double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Faixa discreta de frete e prazo reais
              _faixaInfoDiscreta(estado),

              if (busca.isNotEmpty) ...[
                const SizedBox(height: 4),
                _cabecalhoSecao(
                  'Resultados para "$busca" (${resultadosBusca.length})',
                ),
                const SizedBox(height: 12),
                if (resultadosBusca.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _sombraSuave,
                    ),
                    child: const Text(
                      'Nenhum prato ou bebida encontrado com esse termo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _textoSuave, fontSize: 13.5),
                    ),
                  )
                else
                  ...resultadosBusca.map((e) => _cardPratoDaCasa(estado, e)),
              ] else ...[
                // Carrossel interativo de promoções/apresentação
                _carrosselPromocoesHome(estado),
                const SizedBox(height: 14),

                // Única barra horizontal de categorias + Favoritos compacto
                _barraUnicaCategorias(estado),
                const SizedBox(height: 16),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.03),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: mostrandoFiltro
                      ? Column(
                          key: ValueKey(
                            'home_cat_${_abaSelecionada}_${_somenteFavoritos}_${itensFiltrados.length}',
                          ),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _cabecalhoSecao(
                              '${_tituloAbaAtiva()} (${itensFiltrados.length})',
                              acao: 'Ver destaques',
                              onTap: () => setState(() {
                                _somenteFavoritos = false;
                                _abaSelecionada = 'destaques';
                              }),
                            ),
                            const SizedBox(height: 12),
                            if (itensFiltrados.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: _sombraSuave,
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      _somenteFavoritos
                                          ? Icons.favorite_border_rounded
                                          : Icons.restaurant_menu_rounded,
                                      size: 36,
                                      color: _textoSuave,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      _somenteFavoritos
                                          ? 'Nenhum prato favoritado ainda'
                                          : 'Nenhum item nesta categoria',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: _texto,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _somenteFavoritos
                                          ? 'Toque no coração de qualquer prato para salvar seus favoritos aqui.'
                                          : 'Explore as outras abas do cardápio Sabor Local.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: _textoSuave,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              ...itensFiltrados
                                  .map((e) => _cardPratoDaCasa(estado, e)),
                          ],
                        )
                      : Column(
                          key: const ValueKey('home_destaques_principal'),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Peça de novo (quando o cliente já tem histórico)
                            _secaoPecaDeNovo(estado),

                            // Mais pedidos (carrossel horizontal com foco na foto)
                            _cabecalhoSecao(
                              'Mais pedidos',
                              acao: 'Ver cardápio',
                              onTap: () => _abrirCardapio(),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 214,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                itemCount: maisPedidos.length,
                                itemBuilder: (context, index) =>
                                    _cartaoHorizontal(
                                  estado: estado,
                                  item: maisPedidos[index],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Pratos da Casa
                            _cabecalhoSecao(
                              'Pratos da Casa',
                              acao: 'Ver todos',
                              onTap: () => _abrirCardapio('pratos'),
                            ),
                            const SizedBox(height: 12),
                            ...pratosDaCasa
                                .map((e) => _cardPratoDaCasa(estado, e)),
                          ],
                        ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ToqueEscalaSuave extends StatefulWidget {
  const _ToqueEscalaSuave({
    required this.child,
    required this.onTap,
    this.escalaPressionado = 0.96,
  });

  final Widget child;
  final VoidCallback onTap;
  final double escalaPressionado;

  @override
  State<_ToqueEscalaSuave> createState() => _ToqueEscalaSuaveState();
}

class _ToqueEscalaSuaveState extends State<_ToqueEscalaSuave> {
  bool _pressionado = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressionado = true),
      onTapUp: (_) => setState(() => _pressionado = false),
      onTapCancel: () => setState(() => _pressionado = false),
      onTap: () {
        if (FFAppState().vibracaoESons) {
          HapticFeedback.lightImpact();
        }
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressionado ? widget.escalaPressionado : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
