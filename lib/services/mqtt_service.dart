import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

/// MQTT Client service for real-time HydroSage NFT hardware telemetry & actuator topics.
class MqttTelemetryService extends ChangeNotifier {
  String _brokerHost = '192.168.1.50';
  int _port = 1883;
  bool _isConnected = false;
  String _statusLabel = 'Local Simulator Active';
  MqttServerClient? _client;

  String get brokerHost => _brokerHost;
  int get port => _port;
  bool get isConnected => _isConnected;
  String get statusLabel => _statusLabel;

  Future<bool> connect({String? host, int? port}) async {
    if (host != null && host.trim().isNotEmpty) {
      _brokerHost = host.trim();
    }
    if (port != null && port > 0) {
      _port = port;
    }

    _statusLabel = 'Connecting to $_brokerHost...';
    notifyListeners();

    try {
      final client = MqttServerClient.withPort(
        _brokerHost,
        'hydrosage_mobile_${DateTime.now().millisecondsSinceEpoch}',
        _port,
      );
      client.keepAlivePeriod = 30;
      client.connectTimeoutPeriod = 2500;
      client.logging(on: false);
      client.onDisconnected = () {
        _isConnected = false;
        _statusLabel = 'Disconnected (Simulator Fallback)';
        notifyListeners();
      };

      final connMessage = MqttConnectMessage()
          .withClientIdentifier('hydrosage_mobile')
          .startClean();
      client.connectionMessage = connMessage;

      await client.connect();
      if (client.connectionStatus?.state == MqttConnectionState.connected) {
        _client = client;
        _isConnected = true;
        _statusLabel = 'Connected to $_brokerHost:$_port';
        client.subscribe('hydrosage/tank/telemetry', MqttQos.atLeastOnce);
        notifyListeners();
        return true;
      }
    } catch (_) {
      // Broker unavailable on LAN; clean simulator fallback
    }

    _isConnected = false;
    _statusLabel = 'Offline • Using Local Simulator';
    notifyListeners();
    return false;
  }

  void publishControlCommand(String topic, String jsonPayload) {
    if (!_isConnected || _client == null) return;
    final builder = MqttClientPayloadBuilder()..addString(jsonPayload);
    _client!.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }

  void disconnect() {
    _client?.disconnect();
    _client = null;
    _isConnected = false;
    _statusLabel = 'Local Simulator Active';
    notifyListeners();
  }
}
