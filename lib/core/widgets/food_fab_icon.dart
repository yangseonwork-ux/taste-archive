import 'package:flutter/material.dart';

class FoodFabIcon extends StatelessWidget {
  const FoodFabIcon({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 3,
            child: Container(
              width: size * 0.78,
              height: size * 0.38,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
              ),
            ),
          ),
          Positioned(
            top: 7,
            child: Container(
              width: size * 0.62,
              height: size * 0.16,
              decoration: BoxDecoration(
                color: const Color(0xFFE3B35A),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            top: 1,
            right: 6,
            child: Transform.rotate(
              angle: .55,
              child: Container(
                width: 5,
                height: 11,
                decoration: BoxDecoration(
                  color: const Color(0xFF6E805F),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
