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

List<dynamic> adicionarEnderecoNaLista(
  List<dynamic>? lista,
  String? cep,
  String? rua,
  String? numero,
  String? bairro,
  String? complemento,
  String? referencia,
) {
  final atual = List<dynamic>.from(lista ?? []);
  atual.add({
    'rua': (rua ?? '').trim(),
    'numero': (numero ?? '').trim(),
    'bairro': (bairro ?? '').trim(),
    'cep': formatarCep(cep),
    'complemento': (complemento ?? '').trim(),
    'referencia': (referencia ?? '').trim(),
    'padrao': atual.isEmpty,
  });
  return atual;
}
