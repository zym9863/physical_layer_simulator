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
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.hub,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text('网络基石：物理层模拟器'),
          ],
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                const Color(0xFF2196F3).withOpacity(0.05),
              ],
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(
                  icon: Icon(Icons.hub),
                  text: '网络拓扑',
                  height: 50,
                ),
                Tab(
                  icon: Icon(Icons.library_books),
                  text: '知识库',
                  height: 50,
                ),
                Tab(
                  icon: Icon(Icons.quiz),
                  text: '挑战',
                  height: 50,
                ),
              ],
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                _buildActionButton(
                  icon: _showDeviceLibrary ? Icons.close : Icons.devices,
                  onPressed: () {
                    setState(() {
                      _showDeviceLibrary = !_showDeviceLibrary;
                    });
                  },
                  tooltip: _showDeviceLibrary ? '隐藏设备库' : '显示设备库',
                  color: _showDeviceLibrary ? Colors.orange : const Color(0xFF2196F3),
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  icon: Icons.clear_all,
                  onPressed: () {
                    _showClearConfirmDialog();
                  },
                  tooltip: '清空网络',
                  color: Colors.red,
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  icon: Icons.analytics,
                  onPressed: () {
                    _showNetworkStats();
                  },
                  tooltip: '网络统计',
                  color: Colors.green,
                ),
              ],
            ),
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
            width: 280,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: const DeviceLibraryPanel(),
          ),
        Expanded(
          child: Container(
            margin: EdgeInsets.only(left: _showDeviceLibrary ? 8 : 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFFF8F9FA),
                  Colors.white,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: const NetworkCanvas(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: IconButton(
        icon: Icon(icon, color: color),
        onPressed: onPressed,
        tooltip: tooltip,
        iconSize: 20,
      ),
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