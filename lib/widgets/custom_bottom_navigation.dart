import 'package:flutter/material.dart';
import '../widgets/casino_widgets.dart';

class CustomBottomNavigation extends StatefulWidget {
  final List<Widget> screens;
  final int initialIndex;
  final Function(int)? onTabChanged;

  const CustomBottomNavigation({
    super.key,
    required this.screens,
    this.initialIndex = 0,
    this.onTabChanged,
  });

  @override
  State<CustomBottomNavigation> createState() => _CustomBottomNavigationState();
}

class _CustomBottomNavigationState extends State<CustomBottomNavigation> {
  late int _currentIndex;
  late PageController _pageController;
  bool _isVisible = true; // Add visibility control

  final List<NavItem> _navItems = [
    NavItem(
      icon: Icons.casino_outlined,
      activeIcon: Icons.casino,
      label: 'Game',
    ),
    NavItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet,
      label: 'Recharge',
    ),
    NavItem(
      icon: Icons.money_off_outlined,
      activeIcon: Icons.money,
      label: 'Withdraw',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Method to hide navigation bar
  void hideNavigation() {
    if (_isVisible) {
      setState(() {
        _isVisible = false;
      });
    }
  }

  // Method to show navigation bar
  void showNavigation() {
    if (!_isVisible) {
      setState(() {
        _isVisible = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Main content - PageView with your screens
            PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              physics: const BouncingScrollPhysics(),
              children: widget.screens,
            ),

            // Floating Bottom Navigation with smooth animation
            AnimatedPositioned(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              left: 20,
              right: 20,
              bottom: _isVisible ? 20 : -100, // Slide in/out animation
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _isVisible ? 1.0 : 0.0, // Fade in/out animation
                child: _buildFloatingBottomNav(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingBottomNav() {
    return Container(
      height: 75,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.95),
            Colors.grey.shade50.withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: CasinoTheme.primaryBlue.withOpacity(0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: CasinoTheme.primaryBlue.withOpacity(0.25),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: _buildNavItems(),
      ),
    );
  }

  List<Widget> _buildNavItems() {
    return _navItems.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final isActive = _currentIndex == index;

      return Expanded(
        child: GestureDetector(
          onTap: () => _switchTab(index),
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isActive
                  ? CasinoTheme.primaryBlue.withOpacity(0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon with animation
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isActive
                        ? CasinoTheme.primaryBlue
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: CasinoTheme.primaryBlue.withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    isActive ? item.activeIcon : item.icon,
                    color: isActive ? Colors.white : CasinoTheme.textLight,
                    size: 15,
                  ),
                ),

                const SizedBox(height: 4),

                // Label
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: TextStyle(
                    color: isActive
                        ? CasinoTheme.primaryBlue
                        : CasinoTheme.textLight,
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  ),
                  child: Text(item.label, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  void _switchTab(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });

      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );

      widget.onTabChanged?.call(index);
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    widget.onTabChanged?.call(index);
  }

  // Public method to switch tabs from outside
  void switchToTab(int index) {
    _switchTab(index);
  }
}

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

// Extension to access the navigation state from anywhere
extension CustomBottomNavigationExtension on CustomBottomNavigation {
  static _CustomBottomNavigationState? of(BuildContext context) {
    return context.findAncestorStateOfType<_CustomBottomNavigationState>();
  }
}
