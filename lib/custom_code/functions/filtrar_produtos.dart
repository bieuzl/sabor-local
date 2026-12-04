import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/auth/custom_auth/auth_util.dart';

List<dynamic> filtrarProdutos(
  List<dynamic>? produtos,
  String? busca,
  String? categoria,
) {
  if (produtos == null) return [];
  final q = (busca ?? '').trim().toLowerCase();
  final catFiltro = (categoria ?? 'todos').trim().toLowerCase();

  return produtos.where((item) {
    if (item is! Map) return false;
    final nome = (item['nome'] ?? '').toString().toLowerCase();
    final desc = (item['descricao'] ?? '').toString().toLowerCase();
    final cat = (item['categoria'] ?? '').toString().toLowerCase();
    final tudo = '$nome $desc $cat';

    if (q.isNotEmpty && !tudo.contains(q)) {
      return false;
    }

    if (catFiltro.isEmpty || catFiltro == 'todos') {
      return true;
    }
    if (catFiltro == 'bebidas' || catFiltro == 'bebida') {
      return ehBebida(item);
    }
    if (catFiltro == 'porcoes' || catFiltro == 'porções') {
      return cat.contains('porc') ||
          cat.contains('porç') ||
          cat.contains('petisc') ||
          nome.contains('torresmo') ||
          nome.contains('mandioca') ||
          nome.contains('pão de queijo') ||
          nome.contains('pao de queijo') ||
          nome.contains('porção');
    }
    if (catFiltro == 'sobremesas' || catFiltro == 'sobremesa') {
      return cat.contains('sobremesa') ||
          cat.contains('doce') ||
          nome.contains('doce') ||
          nome.contains('pudim') ||
          nome.contains('romeu') ||
          nome.contains('goiabada') ||
          nome.contains('ambrosia');
    }
    if (catFiltro == 'combos' || catFiltro == 'combo') {
      return cat.contains('combo') ||
          nome.contains('combo') ||
          nome.contains('família') ||
          nome.contains('familia') ||
          tudo.contains('completa');
    }
    if (catFiltro == 'pratos' || catFiltro == 'prato') {
      return !ehBebida(item) &&
          !cat.contains('sobremesa') &&
          !cat.contains('porc') &&
          !cat.contains('porç');
    }
    return true;
  }).toList();
}
