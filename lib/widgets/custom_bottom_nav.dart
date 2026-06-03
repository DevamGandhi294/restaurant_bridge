import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home_outlined,
            label: 'Home',
            active: currentIndex == 0,
            onTap: () {
              if (currentIndex != 0) Get.offAllNamed('/home');
            },
          ),
          _NavItem(
            icon: Icons.person_outline,
            label: 'Waiter',
            active: currentIndex == 1,
            onTap: () {
              if (currentIndex != 1) Get.toNamed('/waiter/tables');
            },
          ),
          _NavItem(
            icon: Icons.outdoor_grill_outlined,
            label: 'Chef',
            active: currentIndex == 2,
            onTap: () {
              if (currentIndex != 2) Get.toNamed('/chef');
            },
          ),
          _NavItem(
            icon: Icons.account_circle_outlined,
            label: 'Profile',
            active: currentIndex == 3,
            onTap: () {
              if (currentIndex != 3) Get.toNamed('/profile');
            },
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFFE07830);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (active)
            Container(
              width: 44,
              height: 30,
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            )
          else
            Icon(icon, color: Colors.grey.shade500, size: 22),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? activeColor : Colors.grey.shade500,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
