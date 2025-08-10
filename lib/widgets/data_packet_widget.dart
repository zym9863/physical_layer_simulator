import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/network_device.dart';

class DataPacketWidget extends StatefulWidget {
  final DataPacket packet;
  final List<NetworkDevice> devices;
  final List<Cable> cables;

  const DataPacketWidget({
    super.key,
    required this.packet,
    required this.devices,
    required this.cables,
  });

  @override
  State<DataPacketWidget> createState() => _DataPacketWidgetState();
}

class _DataPacketWidgetState extends State<DataPacketWidget>
    with TickerProviderStateMixin {
  late AnimationController _moveController;
  late AnimationController _pulseController;
  late Animation<double> _moveAnimation;
  late Animation<double> _pulseAnimation;

  Offset _currentPosition = Offset.zero;
  Offset _targetPosition = Offset.zero;

  @override
  void initState() {
    super.initState();
    
    _moveController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _moveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _moveController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _updatePosition();
    _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(DataPacketWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.packet.currentDeviceId != oldWidget.packet.currentDeviceId) {
      _updatePosition();
    }
  }

  void _updatePosition() {
    final currentDevice = widget.devices.firstWhere(
      (d) => d.id == widget.packet.currentDeviceId,
    );

    setState(() {
      _currentPosition = _targetPosition;
      _targetPosition = currentDevice.position;
    });

    _moveController.reset();
    _moveController.forward();
  }

  @override
  void dispose() {
    _moveController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_moveController, _pulseController]),
      builder: (context, child) {
        final position = Offset.lerp(_currentPosition, _targetPosition, _moveAnimation.value) ?? _targetPosition;
        
        return Positioned(
          left: position.dx - 15,
          top: position.dy - 15,
          child: Transform.scale(
            scale: _pulseAnimation.value,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.8),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.4),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.data_usage,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        );
      },
    );
  }
}