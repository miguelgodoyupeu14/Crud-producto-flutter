import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_drud/pages/home_page.dart';
import 'package:flutter_drud/pages/productos_page.dart';
import 'package:flutter_drud/theme/app_theme.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late PageController _pageController;
  late AnimationController _themeAnimationController;

  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      page: const HomePage(),
      icon: Icons.article_outlined,
      selectedIcon: Icons.article,
      label: 'Posts',
    ),
    NavigationItem(
      page: const ProductosPage(),
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      label: 'Productos',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _themeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _themeAnimationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;
      });
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _navigationItems[_selectedIndex].label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          // Theme Toggle Button con animación
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
            ),
            child: AnimatedBuilder(
              animation: _themeAnimationController,
              builder: (context, child) {
                return IconButton(
                  onPressed: () {
                    themeManager.toggleTheme();
                    if (themeManager.isDarkMode) {
                      _themeAnimationController.forward();
                    } else {
                      _themeAnimationController.reverse();
                    }
                  },
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return RotationTransition(
                        turns: animation,
                        child: child,
                      );
                    },
                    child: Icon(
                      themeManager.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      key: ValueKey(themeManager.isDarkMode),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  tooltip: themeManager.isDarkMode ? 'Modo claro' : 'Modo oscuro',
                );
              },
            ),
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: _navigationItems.map((item) => item.page).toList(),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          items: _navigationItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isSelected = _selectedIndex == index;
            
            return BottomNavigationBarItem(
              icon: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: isSelected
                    ? BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(
                  isSelected ? item.selectedIcon : item.icon,
                  size: isSelected ? 26 : 24,
                ),
              ),
              label: item.label,
            );
          }).toList(),
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
      ),
    );
  }
}

class NavigationItem {
  final Widget page;
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  NavigationItem({
    required this.page,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}