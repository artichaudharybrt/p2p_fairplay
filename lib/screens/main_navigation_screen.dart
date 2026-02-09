import 'package:flutter/material.dart';
import '../main.dart';
import '../utils/responsive.dart';
import 'payment_details_screen.dart';
import 'payment_methods_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  
  final List<Widget> _screens = [
    const SmsHomePage(),
    const PaymentDetailsScreen(),
    const PaymentMethodsScreen(),
    const MyOrdersScreen(),
    const ProfileScreen(),
  ];

  final List<NavItem> _navItems = [
    NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    NavItem(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
      label: 'Payments',
    ),
    NavItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
      label: 'Methods',
    ),
    NavItem(
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
      label: 'Orders',
    ),
    NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    print('[MAIN_NAV] 🧭 Navigating to tab: $index');
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isTablet = Responsive.isTablet(context);
    
    // On desktop, show side navigation rail
    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            // Side Navigation Rail for Desktop
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _onTabTapped,
              backgroundColor: AppColors.surface,
              extended: true,
              minExtendedWidth: 200,
              labelType: NavigationRailLabelType.none,
              leading: Padding(
                padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(Responsive.spacingSmall(context)),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                      ),
                      child: Icon(
                        Icons.sms_rounded,
                        color: Colors.white,
                        size: Responsive.iconSizeMedium(context),
                      ),
                    ),
                    SizedBox(width: Responsive.spacingSmall(context)),
                    Text(
                      'SMS Reader',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: Responsive.fontSizeLarge(context),
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              destinations: _navItems
                  .map((item) => NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.activeIcon),
                        label: Text(item.label),
                      ))
                  .toList(),
            ),
            VerticalDivider(thickness: 1, width: 1, color: AppColors.surfaceVariant),
            // Main Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: _screens,
              ),
            ),
          ],
        ),
      );
    }
    
    // Mobile and Tablet - Bottom Navigation
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.spacingSmall(context),
              vertical: Responsive.spacingSmall(context),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                _navItems.length,
                (index) => _buildNavItem(index),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final isSelected = _currentIndex == index;
    final item = _navItems[index];
    final isTablet = Responsive.isTablet(context);
    
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected 
              ? Responsive.value(context, mobile: 16.0, tablet: 20.0, desktop: 24.0)
              : Responsive.value(context, mobile: 12.0, tablet: 16.0, desktop: 20.0),
          vertical: Responsive.spacingSmall(context),
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                key: ValueKey(isSelected),
                color: isSelected ? AppColors.primary : AppColors.textLight,
                size: Responsive.iconSizeMedium(context),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: (isSelected || isTablet)
                  ? Padding(
                      padding: EdgeInsets.only(left: Responsive.spacingSmall(context)),
                      child: Text(
                        item.label,
                        style: TextStyle(
                          color: isSelected ? AppColors.primary : AppColors.textLight,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          fontSize: Responsive.fontSizeMedium(context),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
