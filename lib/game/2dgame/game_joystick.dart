import 'package:flutter/material.dart';

/// A virtual joystick widget for game movement control
/// Provides normalized offset values (0.0 to 1.0) via callbacks
class GameJoystick extends StatefulWidget {
  /// Called when the joystick is moved with the normalized offset
  final Function(Offset offset) onJoystickChanged;

  /// Called when the joystick is released
  final VoidCallback onJoystickEnd;

  /// Size of the joystick widget
  final double size;

  /// Background color of the joystick base
  final Color backgroundColor;

  /// Color of the joystick knob
  final Color knobColor;

  const GameJoystick({
    super.key,
    required this.onJoystickChanged,
    required this.onJoystickEnd,
    this.size = 120,
    this.backgroundColor = const Color.fromARGB(102, 0, 0, 0),
    this.knobColor = const Color.fromARGB(179, 255, 255, 255),
  });

  @override
  State<GameJoystick> createState() => _GameJoystickState();
}

class _GameJoystickState extends State<GameJoystick> {
  Offset _joystickOffset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final maxRadius = widget.size / 2;

    return GestureDetector(
      onPanUpdate: (details) {
        final delta = details.localPosition - center;
        var normalizedDelta = delta;

        // Clamp the delta to the circle boundary
        if (delta.distance > maxRadius) {
          normalizedDelta = Offset.fromDirection(delta.direction, maxRadius);
        }

        // Normalize to 0-1 range
        final normalizedOffset = Offset(
          normalizedDelta.dx / maxRadius,
          normalizedDelta.dy / maxRadius,
        );

        setState(() {
          _joystickOffset = normalizedOffset;
        });
        
        widget.onJoystickChanged(normalizedOffset);
      },
      onPanEnd: (_) {
        setState(() {
          _joystickOffset = Offset.zero;
        });
        widget.onJoystickEnd();
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Transform.translate(
            offset: _joystickOffset * (maxRadius - 25),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: widget.knobColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}