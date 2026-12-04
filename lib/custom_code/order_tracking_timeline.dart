import 'dart:math' as math;

/// Definição imutável de cada etapa da linha do tempo do pedido.
class OrderTrackingStageSpec {
  const OrderTrackingStageSpec({
    required this.index,
    required this.startSeconds,
    required this.shortLabel,
    required this.title,
    required this.subtitleTemplate,
  });

  final int index;
  final int startSeconds;
  final String shortLabel;
  final String title;
  final String subtitleTemplate;

  String resolveSubtitle(String codigoEntrega) {
    final codLimpo = codigoEntrega.replaceAll(RegExp(r'\D'), '').trim();
    if (codLimpo.length == 4) {
      return subtitleTemplate.replaceAll('<CODIGO>', codLimpo);
    }
    switch (index) {
      case 2:
        return 'O motoboy está a caminho do seu endereço!';
      case 3:
        return 'O entregador está bem próximo do seu endereço!';
      default:
        return subtitleTemplate;
    }
  }
}

/// Snapshot calculado em tempo real a partir exclusivamente do `createdAt` do pedido.
class OrderTrackingState {
  const OrderTrackingState({
    required this.stageIndex,
    required this.isDelivered,
    required this.isArriving,
    required this.mapProgress,
    required this.elapsedSeconds,
    required this.secondsRemaining,
    required this.minutesRemaining,
    required this.title,
    required this.subtitle,
    required this.shortStatus,
    required this.estimatedArrival,
    required this.codigoEntrega,
  });

  final int stageIndex;
  final bool isDelivered;
  final bool isArriving;
  final double mapProgress;
  final double elapsedSeconds;
  final int secondsRemaining;
  final int minutesRemaining;
  final String title;
  final String subtitle;
  final String shortStatus;
  final DateTime estimatedArrival;
  final String codigoEntrega;

  String get estimatedTimeText =>
      '${estimatedArrival.hour.toString().padLeft(2, '0')}:${estimatedArrival.minute.toString().padLeft(2, '0')}';

  String get estimatedRangeText {
    final minDt = estimatedArrival.subtract(const Duration(minutes: 1));
    final maxDt = estimatedArrival.add(const Duration(minutes: 2));
    String fmt(DateTime dt) =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '${fmt(minDt)} - ${fmt(maxDt)}';
  }
}

/// Fonte única de verdade para etapas, textos, notificações iOS/Android
/// e posição do motoboy no mapa, 100% baseada no `createdAt` do pedido.
class OrderTrackingTimeline {
  OrderTrackingTimeline._();

  static const int stage0StartSeconds = 0;
  static const int stage1StartSeconds = 20;
  static const int stage2StartSeconds = 55;
  static const int stage3StartSeconds = 120;
  static const int arrivalCompleteSeconds = 140;

  static const List<OrderTrackingStageSpec> stages = [
    OrderTrackingStageSpec(
      index: 0,
      startSeconds: stage0StartSeconds,
      shortLabel: 'Confirmado',
      title: 'Pedido confirmado',
      subtitleTemplate: 'A cozinha do Sabor Local já recebeu seu pedido.',
    ),
    OrderTrackingStageSpec(
      index: 1,
      startSeconds: stage1StartSeconds,
      shortLabel: 'Preparo',
      title: 'Em preparo na cozinha',
      subtitleTemplate: 'Seu pedido está sendo preparado na hora.',
    ),
    OrderTrackingStageSpec(
      index: 2,
      startSeconds: stage2StartSeconds,
      shortLabel: 'Em rota',
      title: 'Saiu para entrega',
      subtitleTemplate:
          'O motoboy está a caminho! Código de entrega: <CODIGO>.',
    ),
    OrderTrackingStageSpec(
      index: 3,
      startSeconds: stage3StartSeconds,
      shortLabel: 'Chegando',
      title: 'Pedido chegando',
      subtitleTemplate:
          'O entregador está bem próximo! Informe o código <CODIGO>.',
    ),
  ];

  /// Retorna título e corpo da notificação nativa para uma etapa específica (0..3).
  static ({String title, String body}) notificationContentForStage(
    int stageIndex, {
    required String orderNumber,
    String codigoEntrega = '',
  }) {
    final safeIdx = stageIndex.clamp(0, stages.length - 1);
    final spec = stages[safeIdx];
    final numLimpo = orderNumber.trim();
    final numFmt = numLimpo.isEmpty
        ? ''
        : (numLimpo.startsWith('#') ? numLimpo : '#$numLimpo');
    final tituloNotif = (safeIdx == 0 && numFmt.isNotEmpty)
        ? 'Pedido $numFmt confirmado!'
        : spec.title;
    return (
      title: tituloNotif,
      body: spec.resolveSubtitle(codigoEntrega),
    );
  }

  /// Calcula o estado atual completo (etapa 0..3, textos e progresso no mapa)
  /// exclusivamente a partir de `DateTime.now().difference(createdAt)`.
  static OrderTrackingState evaluate({
    required DateTime createdAt,
    required bool isDelivered,
    String codigoEntrega = '',
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final elapsedMs =
        math.max(0, current.difference(createdAt).inMilliseconds);
    final elapsedSec = elapsedMs / 1000.0;
    final codLimpo = codigoEntrega.replaceAll(RegExp(r'\D'), '').trim();
    final codFinal = codLimpo.length == 4 ? codLimpo : '';
    final eta = createdAt.add(const Duration(seconds: arrivalCompleteSeconds));

    if (isDelivered) {
      return OrderTrackingState(
        stageIndex: 3,
        isDelivered: true,
        isArriving: false,
        mapProgress: 1.0,
        elapsedSeconds: elapsedSec,
        secondsRemaining: 0,
        minutesRemaining: 0,
        title: 'Pedido entregue',
        subtitle: 'Entrega concluída com sucesso pelo Sabor Local.',
        shortStatus: 'Entregue',
        estimatedArrival: eta,
        codigoEntrega: codFinal,
      );
    }

    final int stageIndex;
    final double mapProgress;
    final bool isArriving;

    if (elapsedSec < stage1StartSeconds) {
      stageIndex = 0;
      mapProgress = 0.0;
      isArriving = false;
    } else if (elapsedSec < stage2StartSeconds) {
      stageIndex = 1;
      mapProgress = 0.0;
      isArriving = false;
    } else if (elapsedSec < stage3StartSeconds) {
      stageIndex = 2;
      final span = (stage3StartSeconds - stage2StartSeconds).toDouble();
      final frac = ((elapsedSec - stage2StartSeconds) / span).clamp(0.0, 1.0);
      mapProgress = frac * 0.85;
      isArriving = false;
    } else {
      stageIndex = 3;
      final finalSpan = (arrivalCompleteSeconds - stage3StartSeconds).toDouble();
      final frac = finalSpan > 0
          ? ((elapsedSec - stage3StartSeconds) / finalSpan).clamp(0.0, 1.0)
          : 1.0;
      mapProgress = 0.85 + (frac * 0.15);
      isArriving = true;
    }

    final spec = stages[stageIndex];
    final secsRem = math.max(0, (arrivalCompleteSeconds - elapsedSec).ceil());
    final minsRem = secsRem == 0 ? 0 : math.max(1, (secsRem / 60.0).ceil());

    return OrderTrackingState(
      stageIndex: stageIndex,
      isDelivered: false,
      isArriving: isArriving,
      mapProgress: mapProgress.clamp(0.0, 1.0),
      elapsedSeconds: elapsedSec,
      secondsRemaining: secsRem,
      minutesRemaining: minsRem,
      title: spec.title,
      subtitle: spec.resolveSubtitle(codFinal),
      shortStatus: spec.shortLabel,
      estimatedArrival: eta,
      codigoEntrega: codFinal,
    );
  }
}
