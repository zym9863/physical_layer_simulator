import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/network_device.dart';

class NetworkTopologyController extends ChangeNotifier {
  final List<NetworkDevice> _devices = [];
  final List<Cable> _cables = [];
  final List<DataPacket> _activePackets = [];
  
  NetworkDevice? _selectedDevice;
  Cable? _selectedCable;
  bool _isConnecting = false;
  NetworkDevice? _connectionSource;
  
  Timer? _animationTimer;
  
  // Getters
  List<NetworkDevice> get devices => List.unmodifiable(_devices);
  List<Cable> get cables => List.unmodifiable(_cables);
  List<DataPacket> get activePackets => List.unmodifiable(_activePackets);
  NetworkDevice? get selectedDevice => _selectedDevice;
  Cable? get selectedCable => _selectedCable;
  bool get isConnecting => _isConnecting;
  NetworkDevice? get connectionSource => _connectionSource;

  // 添加设备到画布
  void addDevice(NetworkDevice templateDevice, Offset position) {
    final device = templateDevice.copyWith(
      id: 'device_${DateTime.now().millisecondsSinceEpoch}',
      position: position,
    );
    _devices.add(device);
    notifyListeners();
  }

  // 移动设备
  void moveDevice(String deviceId, Offset newPosition) {
    final deviceIndex = _devices.indexWhere((d) => d.id == deviceId);
    if (deviceIndex != -1) {
      _devices[deviceIndex] = _devices[deviceIndex].copyWith(position: newPosition);
      notifyListeners();
    }
  }

  // 选择设备
  void selectDevice(NetworkDevice? device) {
    // 清除之前的选择状态
    for (int i = 0; i < _devices.length; i++) {
      _devices[i] = _devices[i].copyWith(isSelected: false);
    }
    
    if (device != null) {
      final deviceIndex = _devices.indexWhere((d) => d.id == device.id);
      if (deviceIndex != -1) {
        _devices[deviceIndex] = _devices[deviceIndex].copyWith(isSelected: true);
        _selectedDevice = _devices[deviceIndex];
      }
    } else {
      _selectedDevice = null;
    }
    
    notifyListeners();
  }

  // 删除设备
  void removeDevice(String deviceId) {
    _devices.removeWhere((d) => d.id == deviceId);
    _cables.removeWhere((c) => c.fromDeviceId == deviceId || c.toDeviceId == deviceId);
    if (_selectedDevice?.id == deviceId) {
      _selectedDevice = null;
    }
    notifyListeners();
  }

  // 开始连接模式
  void startConnection(NetworkDevice sourceDevice) {
    _isConnecting = true;
    _connectionSource = sourceDevice;
    notifyListeners();
  }

  // 完成连接
  void completeConnection(NetworkDevice targetDevice) {
    if (_connectionSource != null && _connectionSource!.id != targetDevice.id) {
      // 检查是否可以连接
      if (_canConnect(_connectionSource!, targetDevice)) {
        final cable = Cable(
          id: 'cable_${DateTime.now().millisecondsSinceEpoch}',
          fromDeviceId: _connectionSource!.id,
          toDeviceId: targetDevice.id,
          fromPort: _getAvailablePort(_connectionSource!),
          toPort: _getAvailablePort(targetDevice),
          type: CableType.ethernet,
          color: Colors.grey[600]!,
        );
        _cables.add(cable);
      }
    }
    
    _isConnecting = false;
    _connectionSource = null;
    notifyListeners();
  }

  // 取消连接
  void cancelConnection() {
    _isConnecting = false;
    _connectionSource = null;
    notifyListeners();
  }

  // 检查两个设备是否可以连接
  bool _canConnect(NetworkDevice device1, NetworkDevice device2) {
    // 检查设备是否还有可用端口
    final device1Connections = _cables.where((c) => 
        c.fromDeviceId == device1.id || c.toDeviceId == device1.id).length;
    final device2Connections = _cables.where((c) => 
        c.fromDeviceId == device2.id || c.toDeviceId == device2.id).length;
    
    return device1Connections < device1.maxConnections && 
           device2Connections < device2.maxConnections;
  }

  // 获取设备的可用端口
  String _getAvailablePort(NetworkDevice device) {
    final usedPorts = _cables
        .where((c) => c.fromDeviceId == device.id || c.toDeviceId == device.id)
        .map((c) => c.fromDeviceId == device.id ? c.fromPort : c.toPort)
        .toSet();
    
    for (final port in device.ports) {
      if (!usedPorts.contains(port)) {
        return port;
      }
    }
    
    return device.ports.first; // 如果没有可用端口，返回第一个
  }

  // 删除连接
  void removeCable(String cableId) {
    _cables.removeWhere((c) => c.id == cableId);
    if (_selectedCable?.id == cableId) {
      _selectedCable = null;
    }
    notifyListeners();
  }

  // 发送数据包
  void sendDataPacket(String sourceDeviceId, String destinationDeviceId, String data) {
    final packet = DataPacket(
      id: 'packet_${DateTime.now().millisecondsSinceEpoch}',
      sourceDeviceId: sourceDeviceId,
      destinationDeviceId: destinationDeviceId,
      data: data,
      timestamp: DateTime.now(),
      currentDeviceId: sourceDeviceId,
      path: [sourceDeviceId],
    );
    
    _activePackets.add(packet);
    _startPacketAnimation(packet);
    notifyListeners();
  }

  // 开始数据包动画
  void _startPacketAnimation(DataPacket packet) {
    _animationTimer?.cancel();
    _animationTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      _updatePacketPosition(packet);
      if (packet.isDelivered) {
        timer.cancel();
        _activePackets.removeWhere((p) => p.id == packet.id);
        notifyListeners();
      }
    });
  }

  // 更新数据包位置
  void _updatePacketPosition(DataPacket packet) {
    final currentDevice = _devices.firstWhere((d) => d.id == packet.currentDeviceId);
    
    // 设置当前设备为传输状态
    final deviceIndex = _devices.indexWhere((d) => d.id == packet.currentDeviceId);
    if (deviceIndex != -1) {
      _devices[deviceIndex] = _devices[deviceIndex].copyWith(isTransmitting: true);
    }
    
    // 查找下一跳
    final nextHop = _findNextHop(packet.currentDeviceId, packet.destinationDeviceId);
    
    if (nextHop != null) {
      // 更新数据包路径
      packet.path.add(nextHop);
      packet.currentDeviceId = nextHop;
      
      // 设置连接线为传输状态
      final cable = _cables.firstWhere((c) => 
          (c.fromDeviceId == currentDevice.id && c.toDeviceId == nextHop) ||
          (c.toDeviceId == currentDevice.id && c.fromDeviceId == nextHop));
      
      final cableIndex = _cables.indexWhere((c) => c.id == cable.id);
      if (cableIndex != -1) {
        _cables[cableIndex] = _cables[cableIndex].copyWith(isTransmitting: true);
      }
      
      // 检查是否到达目标
      if (nextHop == packet.destinationDeviceId) {
        packet.isDelivered = true;
      }
    } else {
      // 无法找到路径，标记为已送达（失败）
      packet.isDelivered = true;
    }
    
    // 重置传输状态
    Timer(const Duration(milliseconds: 300), () {
      for (int i = 0; i < _devices.length; i++) {
        _devices[i] = _devices[i].copyWith(isTransmitting: false);
      }
      for (int i = 0; i < _cables.length; i++) {
        _cables[i] = _cables[i].copyWith(isTransmitting: false);
      }
      notifyListeners();
    });
    
    notifyListeners();
  }

  // 查找下一跳（简单的广播实现）
  String? _findNextHop(String currentDeviceId, String destinationDeviceId) {
    // 获取当前设备的所有连接
    final connections = _cables.where((c) => 
        c.fromDeviceId == currentDeviceId || c.toDeviceId == currentDeviceId);
    
    for (final cable in connections) {
      final nextDeviceId = cable.fromDeviceId == currentDeviceId 
          ? cable.toDeviceId 
          : cable.fromDeviceId;
      
      if (nextDeviceId == destinationDeviceId) {
        return nextDeviceId;
      }
    }
    
    // 如果没有直接连接，选择第一个可用的连接（简化的路由）
    if (connections.isNotEmpty) {
      final cable = connections.first;
      return cable.fromDeviceId == currentDeviceId 
          ? cable.toDeviceId 
          : cable.fromDeviceId;
    }
    
    return null;
  }

  // 清空网络
  void clearNetwork() {
    _devices.clear();
    _cables.clear();
    _activePackets.clear();
    _selectedDevice = null;
    _selectedCable = null;
    _isConnecting = false;
    _connectionSource = null;
    _animationTimer?.cancel();
    notifyListeners();
  }

  // 获取网络统计信息
  Map<String, dynamic> getNetworkStats() {
    final deviceCount = _devices.length;
    final cableCount = _cables.length;
    final deviceTypes = <DeviceType, int>{};
    
    for (final device in _devices) {
      deviceTypes[device.type] = (deviceTypes[device.type] ?? 0) + 1;
    }
    
    return {
      'deviceCount': deviceCount,
      'cableCount': cableCount,
      'deviceTypes': deviceTypes,
      'activePackets': _activePackets.length,
    };
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }
}