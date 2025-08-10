import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/network_topology_controller.dart';
import '../models/network_device.dart';
import '../widgets/device_widget.dart';
import '../widgets/cable_painter.dart';
import '../widgets/data_packet_widget.dart';

class NetworkCanvas extends StatefulWidget {
  const NetworkCanvas({super.key});

  @override
  State<NetworkCanvas> createState() => _NetworkCanvasState();
}

class _NetworkCanvasState extends State<NetworkCanvas> {
  final GlobalKey _canvasKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Consumer<NetworkTopologyController>(
      builder: (context, controller, child) {
        return DragTarget<NetworkDevice>(
          key: _canvasKey,
          onAcceptWithDetails: (details) {
            final RenderBox renderBox = _canvasKey.currentContext!.findRenderObject() as RenderBox;
            final localPosition = renderBox.globalToLocal(details.offset);
            controller.addDevice(details.data, localPosition);
          },
          builder: (context, candidateData, rejectedData) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              child: Stack(
                children: [
                  // 背景网格
                  CustomPaint(
                    size: Size.infinite,
                    painter: GridPainter(),
                  ),
                  
                  // 连接线
                  CustomPaint(
                    size: Size.infinite,
                    painter: CablePainter(
                      devices: controller.devices,
                      cables: controller.cables,
                    ),
                  ),
                  
                  // 设备
                  ...controller.devices.map((device) => DeviceWidget(
                    key: ValueKey(device.id),
                    device: device,
                    onTap: () => _handleDeviceTap(device),
                    onPanUpdate: (details) => _handleDeviceDrag(device, details),
                    onLongPress: () => _showDeviceMenu(device),
                  )),
                  
                  // 数据包动画
                  ...controller.activePackets.map((packet) => DataPacketWidget(
                    key: ValueKey(packet.id),
                    packet: packet,
                    devices: controller.devices,
                    cables: controller.cables,
                  )),
                  
                  // 连接模式提示
                  if (controller.isConnecting)
                    Positioned(
                      top: 20,
                      left: 20,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.cable, color: Colors.blue),
                            const SizedBox(width: 8),
                            Text(
                              '连接模式：点击目标设备完成连接',
                              style: TextStyle(color: Colors.blue[800]),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () => controller.cancelConnection(),
                              color: Colors.blue[800],
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  // 工具栏
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: _buildToolbar(controller),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildToolbar(NetworkTopologyController controller) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: "send_data",
          onPressed: () => _showSendDataDialog(),
          tooltip: '发送数据',
          child: const Icon(Icons.send),
        ),
        const SizedBox(height: 8),
        FloatingActionButton(
          heroTag: "connect_devices",
          onPressed: controller.selectedDevice != null
              ? () => controller.startConnection(controller.selectedDevice!)
              : null,
          tooltip: '连接设备',
          backgroundColor: controller.selectedDevice != null
              ? Theme.of(context).primaryColor
              : Colors.grey,
          child: const Icon(Icons.cable),
        ),
      ],
    );
  }

  void _handleDeviceTap(NetworkDevice device) {
    final controller = context.read<NetworkTopologyController>();
    
    if (controller.isConnecting) {
      controller.completeConnection(device);
    } else {
      controller.selectDevice(device);
    }
  }

  void _handleDeviceDrag(NetworkDevice device, DragUpdateDetails details) {
    final controller = context.read<NetworkTopologyController>();
    final RenderBox renderBox = _canvasKey.currentContext!.findRenderObject() as RenderBox;
    final localPosition = renderBox.globalToLocal(details.globalPosition);
    controller.moveDevice(device.id, localPosition);
  }

  void _showDeviceMenu(NetworkDevice device) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                device.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(device.description),
              const SizedBox(height: 16),
              Text(
                '设备信息:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text('传输速度: ${device.transmissionSpeed}'),
              Text('最大连接数: ${device.maxConnections}'),
              Text('全双工支持: ${device.supportsFullDuplex ? "是" : "否"}'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showDeviceProperties(device);
                    },
                    icon: const Icon(Icons.settings),
                    label: const Text('属性'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      context.read<NetworkTopologyController>().removeDevice(device.id);
                    },
                    icon: const Icon(Icons.delete),
                    label: const Text('删除'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeviceProperties(NetworkDevice device) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('${device.name} 属性'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('设备ID: ${device.id}'),
                Text('设备类型: ${device.type.name}'),
                Text('位置: (${device.position.dx.toInt()}, ${device.position.dy.toInt()})'),
                const SizedBox(height: 16),
                const Text('端口信息:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...device.ports.map((port) => Text('• $port')),
                const SizedBox(height: 16),
                const Text('设备属性:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...device.properties.entries.map((entry) => 
                  Text('${entry.key}: ${entry.value}')),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  void _showSendDataDialog() {
    final controller = context.read<NetworkTopologyController>();
    final devices = controller.devices.where((d) => d.type == DeviceType.pc).toList();
    
    if (devices.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('至少需要两台PC才能发送数据')),
      );
      return;
    }

    NetworkDevice? sourceDevice;
    NetworkDevice? targetDevice;
    String data = 'Hello World';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('发送数据'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<NetworkDevice>(
                    decoration: const InputDecoration(labelText: '源设备'),
                    value: sourceDevice,
                    items: devices.map((device) {
                      return DropdownMenuItem(
                        value: device,
                        child: Text(device.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        sourceDevice = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<NetworkDevice>(
                    decoration: const InputDecoration(labelText: '目标设备'),
                    value: targetDevice,
                    items: devices.where((d) => d.id != sourceDevice?.id).map((device) {
                      return DropdownMenuItem(
                        value: device,
                        child: Text(device.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        targetDevice = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(labelText: '数据内容'),
                    initialValue: data,
                    onChanged: (value) {
                      data = value;
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                TextButton(
                  onPressed: sourceDevice != null && targetDevice != null
                      ? () {
                          controller.sendDataPacket(
                            sourceDevice!.id,
                            targetDevice!.id,
                            data,
                          );
                          Navigator.of(context).pop();
                        }
                      : null,
                  child: const Text('发送'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 0.5;

    const gridSize = 20.0;

    // 绘制垂直线
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    // 绘制水平线
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}