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

bool ehBebida(dynamic produto) {
  if (produto is! Map) return false;
  final cat = (produto['categoria'] ?? '').toString().toLowerCase();
  final nome = (produto['nome'] ?? '').toString().toLowerCase();
  if (cat.contains('bebida') || cat.contains('drink') || cat.contains('suco')) {
    return true;
  }
  if (cat.contains('prato') ||
      cat.contains('comida') ||
      cat.contains('refei')) {
    return false;
  }
  return nome.contains('suco') ||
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
