import 'package:flutter/material.dart';
import '../models/device_library.dart';
import '../models/network_device.dart';

class KnowledgeBaseScreen extends StatefulWidget {
  const KnowledgeBaseScreen({super.key});

  @override
  State<KnowledgeBaseScreen> createState() => _KnowledgeBaseScreenState();
}

class _KnowledgeBaseScreenState extends State<KnowledgeBaseScreen> {
  final Map<DeviceType, DeviceInfo> _deviceInfo = DeviceLibrary.getDeviceInfo();
  DeviceType? _selectedDeviceType;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // 左侧设备列表
        Container(
          width: 300,
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).dividerColor,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.library_books,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '物理层设备知识库',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: _deviceInfo.entries.map((entry) {
                    return DeviceKnowledgeItem(
                      deviceType: entry.key,
                      deviceInfo: entry.value,
                      isSelected: _selectedDeviceType == entry.key,
                      onTap: () {
                        setState(() {
                          _selectedDeviceType = entry.key;
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        
        // 右侧详细信息
        Expanded(
          child: _selectedDeviceType != null
              ? DeviceDetailView(
                  deviceType: _selectedDeviceType!,
                  deviceInfo: _deviceInfo[_selectedDeviceType!]!,
                )
              : const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.touch_app,
                        size: 64,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        '选择左侧设备查看详细信息',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class DeviceKnowledgeItem extends StatelessWidget {
  final DeviceType deviceType;
  final DeviceInfo deviceInfo;
  final bool isSelected;
  final VoidCallback onTap;

  const DeviceKnowledgeItem({
    super.key,
    required this.deviceType,
    required this.deviceInfo,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final device = DeviceLibrary.getAvailableDevices()
        .firstWhere((d) => d.type == deviceType);

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.5),
            width: 0.5,
          ),
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: device.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: device.color.withOpacity(0.3)),
          ),
          child: Icon(
            device.icon,
            color: device.color,
            size: 20,
          ),
        ),
        title: Text(
          deviceInfo.name,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(
          device.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: isSelected
            ? Icon(
                Icons.arrow_forward_ios,
                color: Theme.of(context).primaryColor,
                size: 16,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

class DeviceDetailView extends StatelessWidget {
  final DeviceType deviceType;
  final DeviceInfo deviceInfo;

  const DeviceDetailView({
    super.key,
    required this.deviceType,
    required this.deviceInfo,
  });

  @override
  Widget build(BuildContext context) {
    final device = DeviceLibrary.getAvailableDevices()
        .firstWhere((d) => d.type == deviceType);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 设备标题
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: device.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: device.color, width: 2),
                ),
                child: Icon(
                  device.icon,
                  color: device.color,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deviceInfo.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '传输速度: ${device.transmissionSpeed}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // 设备描述
          _buildSection(
            '设备描述',
            Icons.description,
            deviceInfo.description,
          ),
          
          const SizedBox(height: 24),
          
          // 优点
          _buildListSection(
            '优点',
            Icons.thumb_up,
            deviceInfo.advantages,
            Colors.green,
          ),
          
          const SizedBox(height: 24),
          
          // 缺点
          _buildListSection(
            '缺点',
            Icons.thumb_down,
            deviceInfo.disadvantages,
            Colors.red,
          ),
          
          const SizedBox(height: 24),
          
          // 技术规格
          _buildSpecsSection(device),
          
          const SizedBox(height: 24),
          
          // 应用场景示例
          _buildApplicationExamples(deviceType),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListSection(String title, IconData icon, List<String> items, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 6,
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSpecsSection(NetworkDevice device) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.settings, size: 20),
            SizedBox(width: 8),
            Text(
              '技术规格',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Column(
            children: [
              _buildSpecRow('最大连接数', '${device.maxConnections}'),
              _buildSpecRow('传输速度', device.transmissionSpeed),
              _buildSpecRow('全双工支持', device.supportsFullDuplex ? '是' : '否'),
              _buildSpecRow('端口数量', '${device.ports.length}'),
              if (device.properties.isNotEmpty) ...[
                const Divider(),
                ...device.properties.entries.map((entry) {
                  return _buildSpecRow(entry.key, entry.value.toString());
                }),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.blue),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationExamples(DeviceType deviceType) {
    final examples = _getApplicationExamples(deviceType);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.lightbulb, size: 20),
            SizedBox(width: 8),
            Text(
              '应用场景示例',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...examples.map((example) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber[200]!),
            ),
            child: Text(
              example,
              style: const TextStyle(fontSize: 14),
            ),
          );
        }),
      ],
    );
  }

  List<String> _getApplicationExamples(DeviceType deviceType) {
    switch (deviceType) {
      case DeviceType.pc:
        return [
          '办公室工作站连接到企业网络',
          '家庭电脑连接到路由器上网',
          '服务器提供网络服务',
        ];
      case DeviceType.hub:
        return [
          '早期小型办公室网络连接',
          '教学实验室演示网络冲突',
          '临时网络搭建（成本考虑）',
        ];
      case DeviceType.switch_:
        return [
          '现代企业局域网核心设备',
          '数据中心服务器互连',
          '校园网宿舍楼层交换',
        ];
      case DeviceType.repeater:
        return [
          '长距离网络信号延伸',
          '楼宇间网络连接',
          '工厂车间网络覆盖',
        ];
      case DeviceType.modem:
        return [
          '家庭拨号上网连接',
          '远程办公点接入',
          '传统电话线网络接入',
        ];
      case DeviceType.router:
        return [
          '家庭网络连接互联网',
          '企业分支机构互连',
          '不同网段之间路由',
        ];
      case DeviceType.networkCard:
        return [
          '计算机网络接口',
          '服务器高速网络连接',
          '网络设备内置接口',
        ];
    }
  }
}