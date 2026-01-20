import 'package:flutter/material.dart';

enum Direction { up, down, left, right }
enum ControlMode { swipe, buttons }

typedef DirectionCallback = void Function(Direction dir);

class DPad extends StatelessWidget {
  final DirectionCallback onDirection;

  const DPad({super.key, required this.onDirection});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: ElevatedButton(
            onPressed: () => onDirection(Direction.up),
            child: const Icon(Icons.arrow_upward),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: ElevatedButton(
                onPressed: () => onDirection(Direction.left),
                child: const Icon(Icons.arrow_back),
              ),
            ),
            const SizedBox(width: 30),
            SizedBox(
              width: 56,
              height: 56,
              child: ElevatedButton(
                onPressed: () => onDirection(Direction.right),
                child: const Icon(Icons.arrow_forward),
              ),
            ),
          ],
        ),
        SizedBox(
          width: 56,
          height: 56,
          child: ElevatedButton(
            onPressed: () => onDirection(Direction.down),
            child: const Icon(Icons.arrow_downward),
          ),
        ),
      ],
    );
  }
}
