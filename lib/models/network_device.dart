import 'package:flutter/material.dart';

enum DeviceType {
  pc,
  hub,
  repeater,
  modem,
  networkCard,
  switch_,
  router,
}

enum CableType {
  ethernet,
  coaxial,
  fiberOptic,
  utp,
  stp,
}

class NetworkDevice {
  final String id;
  final String name;
  final DeviceType type;
  final IconData icon;
  final Color color;
  final List<String> ports;
  final String description;
  final Map<String, dynamic> properties;
  
  Offset position;
  bool isSelected;
  bool isTransmitting;
  
  NetworkDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    required this.ports,
    required this.description,
    this.properties = const {},
    this.position = Offset.zero,
    this.isSelected = false,
    this.isTransmitting = false,
  });

  NetworkDevice copyWith({
    String? id,
    String? name,
    DeviceType? type,
    IconData? icon,
    Color? color,
    List<String>? ports,
    String? description,
    Map<String, dynamic>? properties,
    Offset? position,
    bool? isSelected,
    bool? isTransmitting,
  }) {
    return NetworkDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      ports: ports ?? this.ports,
      description: description ?? this.description,
      properties: properties ?? this.properties,
      position: position ?? this.position,
      isSelected: isSelected ?? this.isSelected,
      isTransmitting: isTransmitting ?? this.isTransmitting,
    );
  }

  // 获取设备的最大连接数
  int get maxConnections {
    switch (type) {
      case DeviceType.pc:
        return 1;
      case DeviceType.hub:
        return properties['portCount'] ?? 4;
      case DeviceType.repeater:
        return 2;
      case DeviceType.modem:
        return 2;
      case DeviceType.networkCard:
        return 1;
      case DeviceType.switch_:
        return properties['portCount'] ?? 8;
      case DeviceType.router:
        return properties['portCount'] ?? 4;
    }
  }

  // 检查设备是否支持全双工
  bool get supportsFullDuplex {
    switch (type) {
      case DeviceType.switch_:
      case DeviceType.router:
      case DeviceType.networkCard:
        return true;
      default:
        return false;
    }
  }

  // 获取设备的传输速度
  String get transmissionSpeed {
    switch (type) {
      case DeviceType.pc:
        return '100 Mbps';
      case DeviceType.hub:
        return '10 Mbps (共享)';
      case DeviceType.repeater:
        return '取决于连接设备';
      case DeviceType.modem:
        return '56 Kbps';
      case DeviceType.networkCard:
        return '1 Gbps';
      case DeviceType.switch_:
        return '1 Gbps (每端口)';
      case DeviceType.router:
        return '1 Gbps';
    }
  }
}

class Cable {
  final String id;
  final String fromDeviceId;
  final String toDeviceId;
  final String fromPort;
  final String toPort;
  final CableType type;
  final Color color;
  final double length;
  
  bool isTransmitting;
  double transmissionProgress;
  
  Cable({
    required this.id,
    required this.fromDeviceId,
    required this.toDeviceId,
    required this.fromPort,
    required this.toPort,
    required this.type,
    this.color = Colors.grey,
    this.length = 1.0,
    this.isTransmitting = false,
    this.transmissionProgress = 0.0,
  });

  Cable copyWith({
    String? id,
    String? fromDeviceId,
    String? toDeviceId,
    String? fromPort,
    String? toPort,
    CableType? type,
    Color? color,
    double? length,
    bool? isTransmitting,
    double? transmissionProgress,
  }) {
    return Cable(
      id: id ?? this.id,
      fromDeviceId: fromDeviceId ?? this.fromDeviceId,
      toDeviceId: toDeviceId ?? this.toDeviceId,
      fromPort: fromPort ?? this.fromPort,
      toPort: toPort ?? this.toPort,
      type: type ?? this.type,
      color: color ?? this.color,
      length: length ?? this.length,
      isTransmitting: isTransmitting ?? this.isTransmitting,
      transmissionProgress: transmissionProgress ?? this.transmissionProgress,
    );
  }

  // 获取线缆的最大传输速度
  String get maxSpeed {
    switch (type) {
      case CableType.ethernet:
        return '100 Mbps';
      case CableType.coaxial:
        return '10 Mbps';
      case CableType.fiberOptic:
        return '10 Gbps';
      case CableType.utp:
        return '1 Gbps';
      case CableType.stp:
        return '1 Gbps';
    }
  }

  // 获取线缆的最大传输距离
  String get maxDistance {
    switch (type) {
      case CableType.ethernet:
        return '100m';
      case CableType.coaxial:
        return '500m';
      case CableType.fiberOptic:
        return '2km+';
      case CableType.utp:
        return '100m';
      case CableType.stp:
        return '100m';
    }
  }
}

class DataPacket {
  final String id;
  final String sourceDeviceId;
  final String destinationDeviceId;
  final String data;
  final DateTime timestamp;
  
  String currentDeviceId;
  List<String> path;
  bool isDelivered;
  
  DataPacket({
    required this.id,
    required this.sourceDeviceId,
    required this.destinationDeviceId,
    required this.data,
    required this.timestamp,
    required this.currentDeviceId,
    this.path = const [],
    this.isDelivered = false,
  });

  DataPacket copyWith({
    String? id,
    String? sourceDeviceId,
    String? destinationDeviceId,
    String? data,
    DateTime? timestamp,
    String? currentDeviceId,
    List<String>? path,
    bool? isDelivered,
  }) {
    return DataPacket(
      id: id ?? this.id,
      sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
      destinationDeviceId: destinationDeviceId ?? this.destinationDeviceId,
      data: data ?? this.data,
      timestamp: timestamp ?? this.timestamp,
      currentDeviceId: currentDeviceId ?? this.currentDeviceId,
      path: path ?? this.path,
      isDelivered: isDelivered ?? this.isDelivered,
    );
  }
}