import 'package:flutter/material.dart';
import '../models/device_library.dart';
import '../models/network_device.dart';

class DeviceLibraryPanel extends StatefulWidget {
  const DeviceLibraryPanel({super.key});

  @override
  State<DeviceLibraryPanel> createState() => _DeviceLibraryPanelState();
}

class _DeviceLibraryPanelState extends State<DeviceLibraryPanel> {
  final List<NetworkDevice> _devices = DeviceLibrary.getAvailableDevices();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filteredDevices = _devices.where((device) {
      return device.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             device.description.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Column(
      children: [
        // 搜索栏
        Container(
          padding: const EdgeInsets.all(8),
          child: TextField(
            decoration: const InputDecoration(
              hintText: '搜索设备...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
        ),
        
        // 设备列表
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredDevices.length,
            itemBuilder: (context, index) {
              final device = filteredDevices[index];
              return DeviceLibraryItem(device: device);
            },
          ),
        ),
        
        // 说明文字
        Container(
          padding: const EdgeInsets.all(16),
          child: const Text(
            '拖拽设备到画布上创建网络拓扑',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class DeviceLibraryItem extends StatelessWidget {
  final NetworkDevice device;

  const DeviceLibraryItem({
    super.key,
    required this.device,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Draggable<NetworkDevice>(
        data: device,
        feedback: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 200,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: device.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: device.color),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(device.icon, color: device.color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    device.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.5,
          child: _buildDeviceCard(),
        ),
        child: _buildDeviceCard(),
      ),
    );
  }

  Widget _buildDeviceCard() {
    return InkWell(
      onTap: () => _showDeviceInfo(),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(device.icon, color: device.color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    device.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Icon(Icons.info_outline, size: 16, color: Colors.grey),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              device.description,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildInfoChip('端口: ${device.maxConnections}'),
                const SizedBox(width: 4),
                _buildInfoChip(device.transmissionSpeed),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: device.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: device.color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          color: device.color.withOpacity(0.8),
        ),
      ),
    );
  }

  void _showDeviceInfo() {
    // 这里可以显示设备的详细信息
    // 暂时留空，后续可以添加详细的设备信息对话框
  }
}