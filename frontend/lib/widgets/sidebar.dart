import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  final Function(int) onItemSelected;
  final int selectedIndex;
  const Sidebar({super.key, required this.onItemSelected, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.deepPurple,
      child: Column(
        children: [
          const SizedBox(height: 50),
          const CircleAvatar(radius: 40, backgroundColor: Colors.white, child: Icon(Icons.person, size: 50, color: Colors.deepPurple)),
          const SizedBox(height: 20),
          const Text('Artizo User', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 40),
          SidebarItem(icon: Icons.dashboard, label: 'Dashboard', index: 0, selectedIndex: selectedIndex, onTap: onItemSelected),
          SidebarItem(icon: Icons.person, label: 'Profile', index: 1, selectedIndex: selectedIndex, onTap: onItemSelected),
          SidebarItem(icon: Icons.settings, label: 'Settings', index: 2, selectedIndex: selectedIndex, onTap: onItemSelected),
        ],
      ),
    );
  }
}

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int selectedIndex;
  final Function(int) onTap;

  const SidebarItem({super.key, required this.icon, required this.label, required this.index, required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    bool selected = index == selectedIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        color: selected ? Colors.deepPurpleAccent : Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 15),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
