import 'package:flutter/material.dart';
import '../models/network_device.dart';

class DeviceWidget extends StatefulWidget {
  final NetworkDevice device;
  final VoidCallback onTap;
  final Function(DragUpdateDetails) onPanUpdate;
  final VoidCallback onLongPress;

  const DeviceWidget({
    super.key,
    required this.device,
    required this.onTap,
    required this.onPanUpdate,
    required this.onLongPress,
  });

  @override
  State<DeviceWidget> createState() => _DeviceWidgetState();
}

class _DeviceWidgetState extends State<DeviceWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.device.isTransmitting) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(DeviceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.device.isTransmitting != oldWidget.device.isTransmitting) {
      if (widget.device.isTransmitting) {
        _animationController.repeat(reverse: true);
      } else {
        _animationController.stop();
        _animationController.reset();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.device.position.dx - 30,
      top: widget.device.position.dy - 30,
      child: GestureDetector(
        onTap: widget.onTap,
        onPanUpdate: widget.onPanUpdate,
        onLongPress: widget.onLongPress,
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: widget.device.isSelected
                  ? _scaleAnimation.value
                  : (widget.device.isTransmitting ? _pulseAnimation.value : 1.0),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: widget.device.color.withOpacity(0.1),
                  border: Border.all(
                    color: widget.device.isSelected
                        ? Colors.blue
                        : (widget.device.isTransmitting
                            ? Colors.orange
                            : widget.device.color),
                    width: widget.device.isSelected ? 3 : 2,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    if (widget.device.isSelected || widget.device.isTransmitting)
                      BoxShadow(
                        color: (widget.device.isSelected ? Colors.blue : Colors.orange)
                            .withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.device.icon,
                      color: widget.device.color,
                      size: 24,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getShortName(widget.device.name),
                      style: TextStyle(
                        fontSize: 8,
                        color: widget.device.color,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _getShortName(String name) {
    if (name.contains('(')) {
      return name.split('(')[0].trim();
    }
    return name.length > 6 ? '${name.substring(0, 6)}...' : name;
  }
}