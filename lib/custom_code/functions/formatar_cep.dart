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

String formatarCep(String? cep) {
  final limpo = (cep ?? '').replaceAll(RegExp(r'\D'), '');
  if (limpo.length == 8) {
    return '${limpo.substring(0, 5)}-${limpo.substring(5)}';
  }
  return cep ?? '';
}
