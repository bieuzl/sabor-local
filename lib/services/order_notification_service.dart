import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '/custom_code/order_tracking_timeline.dart';

/// Serviço dedicado de notificações nativas (iOS / Android) 100% sincronizado
/// com `OrderTrackingTimeline` a partir do `createdAt` do pedido.
class OrderNotificationService {
  OrderNotificationService._internal();

  static final OrderNotificationService instance =
      OrderNotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _tzInitialized = false;
  bool _permissionRequested = false;

  static const String _androidChannelId = 'sabor_mineiro_pedidos';
  static const String _androidChannelName = 'Status de pedidos';
  static const String _androidChannelDesc =
      'Atualizações em tempo real dos pedidos do Sabor Local';
  static const String _prefsKeyPrefix = 'ff_order_notif_ids_';

  /// Inicializa timezone e plugin de notificações locais.
  Future<void> initialize({bool requestPermission = false}) async {
    if (kIsWeb) return;

    try {
      if (!_tzInitialized) {
        tz_data.initializeTimeZones();
        _tzInitialized = true;
      }

      if (!_initialized) {
        const androidSettings =
            AndroidInitializationSettings('@mipmap/ic_launcher');
        const darwinSettings = DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          defaultPresentAlert: true,
          defaultPresentBanner: true,
          defaultPresentList: true,
          defaultPresentSound: true,
          defaultPresentBadge: true,
        );

        const initSettings = InitializationSettings(
          android: androidSettings,
          iOS: darwinSettings,
          macOS: darwinSettings,
        );

        await _plugin.initialize(initSettings);
        _initialized = true;
      }

      if (requestPermission && !_permissionRequested) {
        await requestPermissions();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OrderNotificationService] erro ao inicializar: $e');
      }
    }
  }

  /// Solicita explicitamente permissão de notificações (alert, badge, sound) no iOS.
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    try {
      if (!_initialized) {
        await initialize(requestPermission: false);
      }
      _permissionRequested = true;

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final granted = await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
        return granted ?? false;
      }

      if (defaultTargetPlatform == TargetPlatform.macOS) {
        final granted = await _plugin
            .resolvePlatformSpecificImplementation<
                MacOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
        return granted ?? false;
      }

      if (defaultTargetPlatform == TargetPlatform.android) {
        final granted = await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
        return granted ?? true;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OrderNotificationService] erro permissão: $e');
      }
    }
    return false;
  }

  static String _normalizarPedidoId(String pedidoId) =>
      pedidoId.trim().replaceAll('#', '').toLowerCase();

  /// Base determinística de IDs por pedido (`baseId + stageIndex` para etapas 0..3).
  static int _baseIdParaPedido(String pedidoId) {
    final norm = _normalizarPedidoId(pedidoId);
    int hash = 5381;
    for (final codeUnit in norm.codeUnits) {
      hash = ((hash * 33) ^ codeUnit) & 0x07FFFFFF;
    }
    return 10000 + (hash % 1000000) * 10;
  }

  static List<int> _idsParaPedido(String pedidoId) {
    final base = _baseIdParaPedido(pedidoId);
    return List<int>.generate(
      OrderTrackingTimeline.stages.length,
      (stageIdx) => base + stageIdx,
    );
  }

  NotificationDetails _detalhesNotificacao(String normPedidoId) {
    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
      presentBadge: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
      threadIdentifier: 'pedido_$normPedidoId',
    );
    const androidDetails = AndroidNotificationDetails(
      _androidChannelId,
      _androidChannelName,
      channelDescription: _androidChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      ongoing: true,
      autoCancel: false,
      playSound: true,
      enableVibration: true,
    );
    return NotificationDetails(
      iOS: iosDetails,
      macOS: iosDetails,
      android: androidDetails,
    );
  }

  /// Agenda todas as etapas de `OrderTrackingTimeline` exatamente em
  /// `createdAt.add(Duration(seconds: etapa.startSeconds))` com IDs distintos
  /// (`baseId + stageIndex`) e mesmo `threadIdentifier: 'pedido_<orderId>'`.
  Future<void> agendarNotificacoesPedido({
    required String pedidoId,
    required String codigoEntrega,
    DateTime? createdAt,
  }) async {
    if (kIsWeb) return;
    final norm = _normalizarPedidoId(pedidoId);
    if (norm.isEmpty) return;

    try {
      await initialize(requestPermission: false);
      await requestPermissions();

      // Garante ausência de agendamentos duplicados para o mesmo pedido
      await cancelarNotificacoesPedido(pedidoId);

      final baseId = _baseIdParaPedido(pedidoId);
      final ids = _idsParaPedido(pedidoId);
      final numLimpo = pedidoId.trim();
      final numFmt = numLimpo.startsWith('#') ? numLimpo : '#$numLimpo';
      final detalhes = _detalhesNotificacao(norm);
      final origem = (createdAt ?? DateTime.now()).toUtc();
      final agoraUtc = DateTime.now().toUtc();

      // Persiste IDs para cancelamento confiável mesmo após reiniciar o app
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('$_prefsKeyPrefix$norm', jsonEncode(ids));
      } catch (_) {}

      for (final stage in OrderTrackingTimeline.stages) {
        final notifId = baseId + stage.index;
        final conteudo = OrderTrackingTimeline.notificationContentForStage(
          stage.index,
          orderNumber: numFmt,
          codigoEntrega: codigoEntrega,
        );
        final horarioAlvoUtc = origem.add(Duration(seconds: stage.startSeconds));

        if (stage.startSeconds == 0) {
          await _plugin.show(
            notifId,
            conteudo.title,
            conteudo.body,
            detalhes,
            payload: numFmt,
          );
        } else if (horarioAlvoUtc.isAfter(agoraUtc)) {
          final scheduledTz = tz.TZDateTime.from(horarioAlvoUtc, tz.UTC);
          await _plugin.zonedSchedule(
            notifId,
            conteudo.title,
            conteudo.body,
            scheduledTz,
            detalhes,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: numFmt,
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OrderNotificationService] erro ao agendar: $e');
      }
    }
  }

  /// Remove notificações já entregues de etapas anteriores (`0 .. etapaAtual - 1`),
  /// mantendo apenas o cartão da etapa atual visível na aba de notificações.
  Future<void> limparEtapasAnteriores({
    required String pedidoId,
    required int etapaAtual,
  }) async {
    if (kIsWeb || etapaAtual <= 0) return;
    final norm = _normalizarPedidoId(pedidoId);
    if (norm.isEmpty) return;

    try {
      if (!_initialized) {
        await initialize(requestPermission: false);
      }
      final baseId = _baseIdParaPedido(pedidoId);
      final limite = etapaAtual.clamp(0, OrderTrackingTimeline.stages.length);
      for (int idx = 0; idx < limite; idx++) {
        await _plugin.cancel(baseId + idx);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OrderNotificationService] erro ao limpar anteriores: $e');
      }
    }
  }

  /// Ao voltar para o primeiro plano (`AppLifecycleState.resumed`), limpa os
  /// cartões entregues de etapas anteriores para todos os pedidos ativos.
  Future<void> sincronizarNotificacoesPedidosAtivos(
    List<Map<String, dynamic>> pedidosAtivos,
  ) async {
    if (kIsWeb || pedidosAtivos.isEmpty) return;
    for (final pedido in pedidosAtivos) {
      final pedidoId =
          (pedido['id'] ?? pedido['pedidoId'] ?? '').toString().trim();
      if (pedidoId.isEmpty) continue;
      final tsRaw = pedido['timestamp'] ??
          pedido['timestampInicio'] ??
          pedido['created_at'];
      int tsMs = 0;
      if (tsRaw is int) {
        tsMs = tsRaw < 100000000000 ? tsRaw * 1000 : tsRaw;
      } else if (tsRaw is num) {
        final v = tsRaw.toInt();
        tsMs = v < 100000000000 ? v * 1000 : v;
      } else if (tsRaw != null) {
        final parsed = int.tryParse(tsRaw.toString().trim()) ?? 0;
        if (parsed > 0) {
          tsMs = parsed < 100000000000 ? parsed * 1000 : parsed;
        }
      }
      if (tsMs <= 0) continue;
      final createdAt = DateTime.fromMillisecondsSinceEpoch(tsMs);
      final state = OrderTrackingTimeline.evaluate(
        createdAt: createdAt,
        isDelivered: false,
      );
      if (state.stageIndex > 0) {
        await limparEtapasAnteriores(
          pedidoId: pedidoId,
          etapaAtual: state.stageIndex,
        );
      }
    }
  }

  /// Cancela todas as notificações agendadas e entregues daquele pedido (`baseId + 0..3`).
  Future<void> cancelarNotificacoesPedido(String pedidoId) async {
    if (kIsWeb) return;
    final norm = _normalizarPedidoId(pedidoId);
    if (norm.isEmpty) return;

    try {
      if (!_initialized) {
        await initialize(requestPermission: false);
      }

      final ids = <int>{..._idsParaPedido(pedidoId)};
      try {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString('$_prefsKeyPrefix$norm');
        if (raw != null && raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            for (final item in decoded) {
              if (item is int) ids.add(item);
            }
          }
        }
        await prefs.remove('$_prefsKeyPrefix$norm');
      } catch (_) {}

      for (final id in ids) {
        await _plugin.cancel(id);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OrderNotificationService] erro ao cancelar: $e');
      }
    }
  }
}
