import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'confirmacao_pagamento_widget.dart' show ConfirmacaoPagamentoWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ConfirmacaoPagamentoModel
    extends FlutterFlowModel<ConfirmacaoPagamentoWidget> {
  final Map<String, DebugDataField> debugGeneratorVariables = {};
  final Map<String, DebugDataField> debugBackendQueries = {};
  final Map<String, FlutterFlowModel> widgetBuilderComponents = {};
  @override
  void initState(BuildContext context) {
    debugLogWidgetClass(this);
  }

  @override
  void dispose() {}

  @override
  WidgetClassDebugData toWidgetClassDebugData() => WidgetClassDebugData(
        widgetParameters: {
          'metodoPagamento': debugSerializeParam(
            widget?.metodoPagamento,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=ConfirmacaoPagamento',
            searchReference:
                'reference=SigKGwoPbWV0b2RvUGFnYW1lbnRvEgh3YmllZDR3dnICCAN6AIoBAggBUAFaD21ldG9kb1BhZ2FtZW50bw==',
            name: 'String',
            nullable: true,
          ),
          'numeroPedido': debugSerializeParam(
            widget?.numeroPedido,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=ConfirmacaoPagamento',
            searchReference:
                'reference=SiUKGAoMbnVtZXJvUGVkaWRvEghnZ2NhdHphOXICCAN6AIoBAggBUAFaDG51bWVyb1BlZGlkbw==',
            name: 'String',
            nullable: true,
          ),
          'restauranteLatLng': debugSerializeParam(
            widget?.restauranteLatLng,
            ParamType.LatLng,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=ConfirmacaoPagamento',
            searchReference:
                'reference=SioKHQoRcmVzdGF1cmFudGVMYXRMbmcSCGt1cWx5NWZpcgIIDnoAigECCAFQAVoRcmVzdGF1cmFudGVMYXRMbmc=',
            name: 'LatLng',
            nullable: true,
          ),
          'clienteLatLng': debugSerializeParam(
            widget?.clienteLatLng,
            ParamType.LatLng,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=ConfirmacaoPagamento',
            searchReference:
                'reference=SiYKGQoNY2xpZW50ZUxhdExuZxIIYmd5NGlldzFyAggOegCKAQIIAVABWg1jbGllbnRlTGF0TG5n',
            name: 'LatLng',
            nullable: true,
          ),
          'pedidoCriadoEm': debugSerializeParam(
            widget?.pedidoCriadoEm,
            ParamType.DateTime,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=ConfirmacaoPagamento',
            searchReference:
                'reference=SicKGgoOcGVkaWRvQ3JpYWRvRW0SCHhjaXplNTN0cgIICHoAigECCAFQAVoOcGVkaWRvQ3JpYWRvRW0=',
            name: 'DateTime',
            nullable: true,
          ),
          'tempoEstimadoMinutos': debugSerializeParam(
            widget?.tempoEstimadoMinutos,
            ParamType.int,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=ConfirmacaoPagamento',
            searchReference:
                'reference=Si0KIAoUdGVtcG9Fc3RpbWFkb01pbnV0b3MSCHJpbjlldnQxcgIIAXoAigECCAFQAVoUdGVtcG9Fc3RpbWFkb01pbnV0b3M=',
            name: 'int',
            nullable: true,
          )
        }.withoutNulls.entries,
        generatorVariables: debugGeneratorVariables.entries,
        backendQueries: debugBackendQueries.entries,
        componentStates: {
          ...widgetBuilderComponents.map(
            (key, value) => MapEntry(
              key,
              value.toWidgetClassDebugData(),
            ),
          ),
        }.withoutNulls.entries,
        link:
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=ConfirmacaoPagamento',
        searchReference:
            'reference=OhRDb25maXJtYWNhb1BhZ2FtZW50b1ABWhRDb25maXJtYWNhb1BhZ2FtZW50bw==',
        widgetClassName: 'ConfirmacaoPagamento',
      );
}
