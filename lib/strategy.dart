import 'package:flutter/services.dart';

enum TDStrategyMode { NORMAL, DEBUG }

class TDStrategySettings {
  String? appId;
  String? serverUrl;
  TDStrategyMode mode = TDStrategyMode.NORMAL;
}

class TDStrategy {
  static const _libVersion = "1.0.0";

  static const MethodChannel _channel =
      MethodChannel('thinkingdata.cn/Strategy');

  static const EventChannel _eventChannel =
      EventChannel('thinkingdata.cn/Strategy/event');

  static void enableLog(bool enableLog) {
    _channel.invokeMethod("enableLog", true);
  }

  static void init(String appId, String serverUrl) {
    TDStrategySettings settings = TDStrategySettings();
    settings.appId = appId;
    settings.serverUrl = serverUrl;
    initWithConfig(settings);
  }

  static void initWithConfig(TDStrategySettings settings) {
    Map<String, dynamic> config = <String, dynamic>{
      'appId': settings.appId,
      'serverUrl': settings.serverUrl,
      'mode': settings.mode == TDStrategyMode.NORMAL ? 0 : 1,
    };
    _channel.invokeMethod("initWithConfig", config);
  }

  static void setTriggerListener(
      void Function(Map<String, dynamic> statusData) f) {
    _channel.invokeMethod("setTriggerListener");
    _eventChannel.receiveBroadcastStream().listen((event) {
      if (event is Map) {
        final Map<String, dynamic> convertedMap = _convertDynamic(event);
        f(convertedMap);
      }
    });
  }

  static dynamic _convertDynamic(dynamic value) {
    if (value is Map) {
      return {
        for (var entry in value.entries)
          entry.key.toString(): _convertDynamic(entry.value)
      };
    } else if (value is List) {
      return value.map((e) => _convertDynamic(e)).toList();
    }
    return value;
  }

  static String getSDKVersion() {
    return _libVersion;
  }

  static void fetch() {
    _channel.invokeMethod("fetch");
  }
}
