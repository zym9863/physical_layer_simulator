import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'network_device.dart';

class DeviceLibrary {
  static List<NetworkDevice> getAvailableDevices() {
    return [
      NetworkDevice(
        id: 'template_pc',
        name: 'PC',
        type: DeviceType.pc,
        icon: FontAwesomeIcons.desktop,
        color: Colors.blue,
        ports: ['eth0'],
        description: '个人计算机，网络的终端设备，可以发送和接收数据。',
        properties: {
          'portCount': 1,
          'macAddress': '00:00:00:00:00:00',
          'ipAddress': '192.168.1.1',
        },
      ),
      NetworkDevice(
        id: 'template_hub',
        name: '集线器 (Hub)',
        type: DeviceType.hub,
        icon: FontAwesomeIcons.hubspot,
        color: Colors.orange,
        ports: ['port1', 'port2', 'port3', 'port4'],
        description: '物理层设备，工作在半双工模式，所有端口共享带宽，容易产生冲突。',
        properties: {
          'portCount': 4,
          'collisionDomain': 'shared',
          'broadcastDomain': 'shared',
        },
      ),
      NetworkDevice(
        id: 'template_switch',
        name: '交换机 (Switch)',
        type: DeviceType.switch_,
        icon: FontAwesomeIcons.networkWired,
        color: Colors.green,
        ports: ['port1', 'port2', 'port3', 'port4', 'port5', 'port6', 'port7', 'port8'],
        description: '数据链路层设备，支持全双工，每个端口独立的冲突域，学习MAC地址。',
        properties: {
          'portCount': 8,
          'macTable': {},
          'fullDuplex': true,
        },
      ),
      NetworkDevice(
        id: 'template_repeater',
        name: '中继器 (Repeater)',
        type: DeviceType.repeater,
        icon: FontAwesomeIcons.wifi,
        color: Colors.purple,
        ports: ['in', 'out'],
        description: '物理层设备，用于放大和重新生成信号，扩展网络传输距离。',
        properties: {
          'portCount': 2,
          'amplification': true,
          'signalRegeneration': true,
        },
      ),
      NetworkDevice(
        id: 'template_modem',
        name: '调制解调器 (Modem)',
        type: DeviceType.modem,
        icon: FontAwesomeIcons.satelliteDish, // 修复：使用可用的图标替换 router
        color: Colors.red,
        ports: ['analog', 'digital'],
        description: '调制解调器，将数字信号转换为模拟信号，用于电话线传输。',
        properties: {
          'portCount': 2,
          'modulation': 'FSK/PSK',
          'speed': '56K',
        },
      ),
      NetworkDevice(
        id: 'template_router',
        name: '路由器 (Router)',
        type: DeviceType.router,
        icon: FontAwesomeIcons.server,
        color: Colors.indigo,
        ports: ['wan', 'lan1', 'lan2', 'lan3'],
        description: '网络层设备，连接不同网络，进行路径选择和数据转发。',
        properties: {
          'portCount': 4,
          'routingTable': {},
          'nat': true,
        },
      ),
    ];
  }

  static Map<DeviceType, DeviceInfo> getDeviceInfo() {
    return {
      DeviceType.pc: DeviceInfo(
        name: 'PC (个人计算机)',
        description: '''
个人计算机是网络中的终端设备，主要功能包括：

**工作原理：**
• 通过网卡连接到网络
• 发送和接收数据帧
• 处理应用层到物理层的数据

**特点：**
• 网络的端点设备
• 具有唯一的MAC地址
• 可配置IP地址
• 支持多种网络协议

**使用场景：**
• 办公网络中的工作站
• 家庭网络中的电脑
• 服务器和客户端应用
        ''',
        advantages: [
          '操作简单，用户友好',
          '功能丰富，支持多种应用',
          '可灵活配置网络参数',
        ],
        disadvantages: [
          '依赖网络基础设施',
          '安全性需要额外配置',
          '性能受硬件限制',
        ],
      ),
      DeviceType.hub: DeviceInfo(
        name: '集线器 (Hub)',
        description: '''
集线器是最基本的网络连接设备，工作在物理层：

**工作原理：**
• 接收信号并放大
• 将信号广播到所有端口
• 不进行任何智能处理
• 工作在半双工模式

**特点：**
• 所有端口共享带宽
• 形成一个大的冲突域
• 容易发生数据冲突
• 价格便宜，配置简单

**使用场景：**
• 早期的小型网络
• 临时网络连接
• 教学演示环境
        ''',
        advantages: [
          '价格便宜',
          '配置简单',
          '即插即用',
        ],
        disadvantages: [
          '容易发生冲突',
          '带宽共享效率低',
          '安全性差',
          '已被交换机取代',
        ],
      ),
      DeviceType.switch_: DeviceInfo(
        name: '交换机 (Switch)',
        description: '''
交换机是现代网络的核心设备，工作在数据链路层：

**工作原理：**
• 学习和存储MAC地址
• 建立MAC地址表
• 智能转发数据帧
• 支持全双工通信

**特点：**
• 每个端口独立的冲突域
• 支持同时多路通信
• 自动学习MAC地址
• 提供更高的带宽利用率

**使用场景：**
• 现代局域网的核心
• 企业网络基础设施
• 数据中心网络
        ''',
        advantages: [
          '高效的带宽利用',
          '减少网络冲突',
          '支持全双工',
          '自动学习功能',
        ],
        disadvantages: [
          '价格比集线器高',
          '配置相对复杂',
          '需要电源供应',
        ],
      ),
      DeviceType.repeater: DeviceInfo(
        name: '中继器 (Repeater)',
        description: '''
中继器用于扩展网络传输距离，工作在物理层：

**工作原理：**
• 接收衰减的信号
• 放大和重新生成信号
• 延长传输距离
• 不改变数据内容

**特点：**
• 纯物理层设备
• 信号放大和再生
• 透明传输
• 延长网络覆盖范围

**使用场景：**
• 长距离网络连接
• 信号衰减严重的环境
• 扩展网络覆盖范围
        ''',
        advantages: [
          '扩展传输距离',
          '信号再生功能',
          '成本相对较低',
        ],
        disadvantages: [
          '不能过滤噪声',
          '增加网络延迟',
          '不能连接不同类型网络',
        ],
      ),
      DeviceType.modem: DeviceInfo(
        name: '调制解调器 (Modem)',
        description: '''
调制解调器实现数字信号和模拟信号的转换：

**工作原理：**
• 调制：数字信号转模拟信号
• 解调：模拟信号转数字信号
• 适应不同传输介质
• 信号格式转换

**特点：**
• 信号调制解调
• 适配不同介质
• 远程通信支持
• 协议转换功能

**使用场景：**
• 拨号上网连接
• 远程通信链路
• 不同网络类型互连
        ''',
        advantages: [
          '支持远程连接',
          '适应多种介质',
          '成本效益高',
        ],
        disadvantages: [
          '传输速度较慢',
          '容易受干扰',
          '逐渐被宽带取代',
        ],
      ),
      DeviceType.router: DeviceInfo(
        name: '路由器 (Router)',
        description: '''
路由器连接不同网络，工作在网络层：

**工作原理：**
• 维护路由表
• 选择最佳路径
• 转发数据包
• 网络地址转换

**特点：**
• 连接不同网络
• 路径选择功能
• 支持多种协议
• 网络安全功能

**使用场景：**
• 连接局域网和广域网
• 企业网络边界
• 家庭网络网关
        ''',
        advantages: [
          '智能路径选择',
          '连接不同网络',
          '安全功能丰富',
          '支持多种协议',
        ],
        disadvantages: [
          '配置复杂',
          '价格较高',
          '处理延迟较大',
        ],
      ),
    };
  }
}

class DeviceInfo {
  final String name;
  final String description;
  final List<String> advantages;
  final List<String> disadvantages;

  DeviceInfo({
    required this.name,
    required this.description,
    required this.advantages,
    required this.disadvantages,
  });
}