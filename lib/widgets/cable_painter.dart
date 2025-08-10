import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/network_device.dart';

class CablePainter extends CustomPainter {
  final List<NetworkDevice> devices;
  final List<Cable> cables;

  CablePainter({
    required this.devices,
    required this.cables,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final cable in cables) {
      _drawCable(canvas, cable);
    }
  }

  void _drawCable(Canvas canvas, Cable cable) {
    final fromDevice = devices.firstWhere((d) => d.id == cable.fromDeviceId);
    final toDevice = devices.firstWhere((d) => d.id == cable.toDeviceId);

    final start = fromDevice.position;
    final end = toDevice.position;

    // 计算连接点（设备边缘而不是中心）
    final connectionPoints = _calculateConnectionPoints(start, end);
    final startPoint = connectionPoints['start']!;
    final endPoint = connectionPoints['end']!;

    // 绘制连接线
    final paint = Paint()
      ..color = cable.isTransmitting ? Colors.orange : cable.color
      ..strokeWidth = cable.isTransmitting ? 4.0 : 2.0
      ..style = PaintingStyle.stroke;

    // 如果是传输状态，添加动画效果
    if (cable.isTransmitting) {
      paint.shader = _createTransmissionShader(startPoint, endPoint);
    }

    canvas.drawLine(startPoint, endPoint, paint);

    // 绘制连接点
    _drawConnectionPoints(canvas, startPoint, endPoint, cable);

    // 绘制线缆标签
    _drawCableLabel(canvas, startPoint, endPoint, cable);
  }

  Map<String, Offset> _calculateConnectionPoints(Offset start, Offset end) {
    const deviceRadius = 30.0;
    
    // 计算方向向量
    final direction = end - start;
    final distance = direction.distance;
    final normalizedDirection = direction / distance;

    // 计算连接点
    final startPoint = start + normalizedDirection * deviceRadius;
    final endPoint = end - normalizedDirection * deviceRadius;

    return {
      'start': startPoint,
      'end': endPoint,
    };
  }

  void _drawConnectionPoints(Canvas canvas, Offset start, Offset end, Cable cable) {
    final pointPaint = Paint()
      ..color = cable.isTransmitting ? Colors.orange : Colors.grey[600]!
      ..style = PaintingStyle.fill;

    // 绘制连接点
    canvas.drawCircle(start, 3, pointPaint);
    canvas.drawCircle(end, 3, pointPaint);
  }

  void _drawCableLabel(Canvas canvas, Offset start, Offset end, Cable cable) {
    final midPoint = Offset(
      (start.dx + end.dx) / 2,
      (start.dy + end.dy) / 2,
    );

    // 计算标签位置偏移
    final direction = end - start;
    final perpendicular = Offset(-direction.dy, direction.dx).normalize() * 15;
    final labelPosition = midPoint + perpendicular;

    // 绘制标签背景
    final labelPaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final labelRect = Rect.fromCenter(
      center: labelPosition,
      width: 40,
      height: 16,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(labelRect, const Radius.circular(8)),
      labelPaint,
    );

    // 绘制标签边框
    final borderPaint = Paint()
      ..color = cable.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawRRect(
      RRect.fromRectAndRadius(labelRect, const Radius.circular(8)),
      borderPaint,
    );

    // 绘制标签文字
    final textPainter = TextPainter(
      text: TextSpan(
        text: _getCableTypeShort(cable.type),
        style: TextStyle(
          color: cable.color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        labelPosition.dx - textPainter.width / 2,
        labelPosition.dy - textPainter.height / 2,
      ),
    );
  }

  Shader _createTransmissionShader(Offset start, Offset end) {
    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        Colors.orange.withOpacity(0.3),
        Colors.orange,
        Colors.orange.withOpacity(0.3),
      ],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(Rect.fromPoints(start, end));
  }

  String _getCableTypeShort(CableType type) {
    switch (type) {
      case CableType.ethernet:
        return 'ETH';
      case CableType.coaxial:
        return 'COAX';
      case CableType.fiberOptic:
        return 'FIBER';
      case CableType.utp:
        return 'UTP';
      case CableType.stp:
        return 'STP';
    }
  }

  @override
  bool shouldRepaint(covariant CablePainter oldDelegate) {
    return devices != oldDelegate.devices || cables != oldDelegate.cables;
  }
}

extension OffsetExtension on Offset {
  Offset normalize() {
    final length = distance;
    if (length == 0) return Offset.zero;
    return this / length;
  }
}