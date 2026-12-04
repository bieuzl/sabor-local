import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'rastreio_pedido_widget.dart' show RastreioPedidoWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class RastreioPedidoModel extends FlutterFlowModel<RastreioPedidoWidget> {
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
          'restauranteLatLng': debugSerializeParam(
            widget?.restauranteLatLng,
            ParamType.LatLng,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=RastreioPedido',
            searchReference:
                'reference=SioKHQoRcmVzdGF1cmFudGVMYXRMbmcSCG15YzFldjNlcgIIDnoAigECCAFQAVoRcmVzdGF1cmFudGVMYXRMbmc=',
            name: 'LatLng',
            nullable: true,
          ),
          'clienteLatLng': debugSerializeParam(
            widget?.clienteLatLng,
            ParamType.LatLng,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=RastreioPedido',
            searchReference:
                'reference=SiYKGQoNY2xpZW50ZUxhdExuZxIIN2tmb2k1ZmNyAggOegCKAQIIAVABWg1jbGllbnRlTGF0TG5n',
            name: 'LatLng',
            nullable: true,
          ),
          'pedidoCriadoEm': debugSerializeParam(
            widget?.pedidoCriadoEm,
            ParamType.DateTime,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=RastreioPedido',
            searchReference:
                'reference=SicKGgoOcGVkaWRvQ3JpYWRvRW0SCGJhbG9yOXI2cgIICHoAigECCAFQAVoOcGVkaWRvQ3JpYWRvRW0=',
            name: 'DateTime',
            nullable: true,
          ),
          'tempoEstimadoMinutos': debugSerializeParam(
            widget?.tempoEstimadoMinutos,
            ParamType.int,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=RastreioPedido',
            searchReference:
                'reference=Si0KIAoUdGVtcG9Fc3RpbWFkb01pbnV0b3MSCGQ1aWcxeHF3cgIIAXoAigECCAFQAVoUdGVtcG9Fc3RpbWFkb01pbnV0b3M=',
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
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=RastreioPedido',
        searchReference:
            'reference=Og5SYXN0cmVpb1BlZGlkb1ABWg5SYXN0cmVpb1BlZGlkbw==',
        widgetClassName: 'RastreioPedido',
      );
}
