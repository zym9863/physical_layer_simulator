import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/network_topology_controller.dart';
import '../models/device_library.dart';
import '../models/network_device.dart';
import 'network_canvas.dart';
import 'device_library_panel.dart';
import 'knowledge_base_screen.dart';
import 'challenges_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _showDeviceLibrary = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('网络基石：物理层模拟器'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.hub), text: '网络拓扑'),
            Tab(icon: Icon(Icons.library_books), text: '知识库'),
            Tab(icon: Icon(Icons.quiz), text: '挑战'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_showDeviceLibrary ? Icons.close : Icons.devices),
            onPressed: () {
              setState(() {
                _showDeviceLibrary = !_showDeviceLibrary;
              });
            },
            tooltip: _showDeviceLibrary ? '隐藏设备库' : '显示设备库',
          ),
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () {
              _showClearConfirmDialog();
            },
            tooltip: '清空网络',
          ),
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: () {
              _showNetworkStats();
            },
            tooltip: '网络统计',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTopologyView(),
          const KnowledgeBaseScreen(),
          const ChallengesScreen(),
        ],
      ),
    );
  }

  Widget _buildTopologyView() {
    return Row(
      children: [
        if (_showDeviceLibrary)
          Container(
            width: 250,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: Theme.of(context).dividerColor,
                  width: 1,
                ),
              ),
            ),
            child: const DeviceLibraryPanel(),
          ),
        Expanded(
          child: Container(
            color: Colors.grey[100],
            child: const NetworkCanvas(),
          ),
        ),
      ],
    );
  }

  void _showClearConfirmDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('确认清空'),
          content: const Text('确定要清空当前网络拓扑吗？此操作无法撤销。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                context.read<NetworkTopologyController>().clearNetwork();
                Navigator.of(context).pop();
              },
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  void _showNetworkStats() {
    final controller = context.read<NetworkTopologyController>();
    final stats = controller.getNetworkStats();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('网络统计信息'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('设备总数: ${stats['deviceCount']}'),
              Text('连接总数: ${stats['cableCount']}'),
              Text('活动数据包: ${stats['activePackets']}'),
              const SizedBox(height: 16),
              const Text('设备类型分布:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...((stats['deviceTypes'] as Map<DeviceType, int>).entries.map((entry) {
                return Text('${_getDeviceTypeName(entry.key)}: ${entry.value}');
              })),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  String _getDeviceTypeName(DeviceType type) {
    switch (type) {
      case DeviceType.pc:
        return 'PC';
      case DeviceType.hub:
        return '集线器';
      case DeviceType.switch_:
        return '交换机';
      case DeviceType.repeater:
        return '中继器';
      case DeviceType.modem:
        return '调制解调器';
      case DeviceType.router:
        return '路由器';
      case DeviceType.networkCard:
        return '网卡';
    }
  }
}