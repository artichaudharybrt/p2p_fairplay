import 'package:flutter/material.dart';

/// Responsive utility class to handle different screen sizes
/// 
/// Screen breakpoints:
/// - Mobile: < 600px
/// - Tablet: 600px - 900px  
/// - Desktop: > 900px
class Responsive {
  // Screen breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // Get screen width
  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  // Get screen height
  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  // Check if mobile
  static bool isMobile(BuildContext context) =>
      screenWidth(context) < mobileBreakpoint;

  // Check if tablet
  static bool isTablet(BuildContext context) =>
      screenWidth(context) >= mobileBreakpoint &&
      screenWidth(context) < tabletBreakpoint;

  // Check if desktop
  static bool isDesktop(BuildContext context) =>
      screenWidth(context) >= tabletBreakpoint;

  // Check if large desktop
  static bool isLargeDesktop(BuildContext context) =>
      screenWidth(context) >= desktopBreakpoint;

  // Get responsive value based on screen size
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context)) {
      return desktop ?? tablet ?? mobile;
    } else if (isTablet(context)) {
      return tablet ?? mobile;
    }
    return mobile;
  }

  // Get responsive padding
  static EdgeInsets padding(BuildContext context) {
    return value(
      context,
      mobile: const EdgeInsets.all(16),
      tablet: const EdgeInsets.all(24),
      desktop: const EdgeInsets.all(32),
    );
  }

  // Get horizontal padding
  static double horizontalPadding(BuildContext context) {
    return value(
      context,
      mobile: 16.0,
      tablet: 32.0,
      desktop: 48.0,
    );
  }

  // Get vertical padding
  static double verticalPadding(BuildContext context) {
    return value(
      context,
      mobile: 16.0,
      tablet: 24.0,
      desktop: 32.0,
    );
  }

  // Get content max width (useful for centering content on large screens)
  static double contentMaxWidth(BuildContext context) {
    return value(
      context,
      mobile: double.infinity,
      tablet: 600.0,
      desktop: 800.0,
    );
  }

  // Get form max width
  static double formMaxWidth(BuildContext context) {
    return value(
      context,
      mobile: double.infinity,
      tablet: 500.0,
      desktop: 500.0,
    );
  }

  // Get card max width
  static double cardMaxWidth(BuildContext context) {
    return value(
      context,
      mobile: double.infinity,
      tablet: 450.0,
      desktop: 500.0,
    );
  }

  // Get dialog max width
  static double dialogMaxWidth(BuildContext context) {
    return value(
      context,
      mobile: screenWidth(context) * 0.9,
      tablet: 450.0,
      desktop: 500.0,
    );
  }

  // Font sizes
  static double fontSizeSmall(BuildContext context) {
    return value(context, mobile: 12.0, tablet: 13.0, desktop: 14.0);
  }

  static double fontSizeMedium(BuildContext context) {
    return value(context, mobile: 14.0, tablet: 15.0, desktop: 16.0);
  }

  static double fontSizeLarge(BuildContext context) {
    return value(context, mobile: 16.0, tablet: 18.0, desktop: 20.0);
  }

  static double fontSizeXLarge(BuildContext context) {
    return value(context, mobile: 20.0, tablet: 24.0, desktop: 28.0);
  }

  static double fontSizeTitle(BuildContext context) {
    return value(context, mobile: 24.0, tablet: 28.0, desktop: 32.0);
  }

  static double fontSizeHeading(BuildContext context) {
    return value(context, mobile: 28.0, tablet: 32.0, desktop: 36.0);
  }

  // Icon sizes
  static double iconSizeSmall(BuildContext context) {
    return value(context, mobile: 18.0, tablet: 20.0, desktop: 22.0);
  }

  static double iconSizeMedium(BuildContext context) {
    return value(context, mobile: 24.0, tablet: 26.0, desktop: 28.0);
  }

  static double iconSizeLarge(BuildContext context) {
    return value(context, mobile: 32.0, tablet: 36.0, desktop: 40.0);
  }

  static double iconSizeXLarge(BuildContext context) {
    return value(context, mobile: 48.0, tablet: 56.0, desktop: 64.0);
  }

  // Button heights
  static double buttonHeight(BuildContext context) {
    return value(context, mobile: 48.0, tablet: 52.0, desktop: 56.0);
  }

  static double buttonHeightLarge(BuildContext context) {
    return value(context, mobile: 56.0, tablet: 60.0, desktop: 64.0);
  }

  // Border radius
  static double borderRadius(BuildContext context) {
    return value(context, mobile: 12.0, tablet: 14.0, desktop: 16.0);
  }

  static double borderRadiusLarge(BuildContext context) {
    return value(context, mobile: 16.0, tablet: 20.0, desktop: 24.0);
  }

  // Spacing
  static double spacingSmall(BuildContext context) {
    return value(context, mobile: 8.0, tablet: 10.0, desktop: 12.0);
  }

  static double spacingMedium(BuildContext context) {
    return value(context, mobile: 16.0, tablet: 20.0, desktop: 24.0);
  }

  static double spacingLarge(BuildContext context) {
    return value(context, mobile: 24.0, tablet: 32.0, desktop: 40.0);
  }

  static double spacingXLarge(BuildContext context) {
    return value(context, mobile: 32.0, tablet: 40.0, desktop: 48.0);
  }

  // Avatar sizes
  static double avatarSizeSmall(BuildContext context) {
    return value(context, mobile: 32.0, tablet: 36.0, desktop: 40.0);
  }

  static double avatarSizeMedium(BuildContext context) {
    return value(context, mobile: 48.0, tablet: 56.0, desktop: 64.0);
  }

  static double avatarSizeLarge(BuildContext context) {
    return value(context, mobile: 80.0, tablet: 90.0, desktop: 100.0);
  }

  // Grid columns
  static int gridColumns(BuildContext context) {
    return value(context, mobile: 1, tablet: 2, desktop: 3);
  }

  static int gridColumnsCards(BuildContext context) {
    return value(context, mobile: 2, tablet: 3, desktop: 4);
  }

  // Card aspect ratio
  static double cardAspectRatio(BuildContext context) {
    return value(context, mobile: 1.2, tablet: 1.3, desktop: 1.4);
  }

  // Bottom nav bar height
  static double bottomNavHeight(BuildContext context) {
    return value(context, mobile: 60.0, tablet: 70.0, desktop: 80.0);
  }

  // App bar height
  static double appBarHeight(BuildContext context) {
    return value(context, mobile: 56.0, tablet: 64.0, desktop: 72.0);
  }

  // Image heights
  static double imageHeightSmall(BuildContext context) {
    return value(context, mobile: 120.0, tablet: 150.0, desktop: 180.0);
  }

  static double imageHeightMedium(BuildContext context) {
    return value(context, mobile: 180.0, tablet: 220.0, desktop: 260.0);
  }

  static double imageHeightLarge(BuildContext context) {
    return value(context, mobile: 250.0, tablet: 300.0, desktop: 350.0);
  }

  // Input field height
  static double inputHeight(BuildContext context) {
    return value(context, mobile: 52.0, tablet: 56.0, desktop: 60.0);
  }

  // List item height
  static double listItemHeight(BuildContext context) {
    return value(context, mobile: 72.0, tablet: 80.0, desktop: 88.0);
  }

  // Stat card width
  static double statCardWidth(BuildContext context) {
    final width = screenWidth(context);
    if (isDesktop(context)) {
      return (width - 96) / 4; // 4 cards with padding
    } else if (isTablet(context)) {
      return (width - 72) / 3; // 3 cards with padding
    }
    return (width - 48) / 2; // 2 cards with padding
  }
}

/// Extension to easily access responsive values
extension ResponsiveContext on BuildContext {
  bool get isMobile => Responsive.isMobile(this);
  bool get isTablet => Responsive.isTablet(this);
  bool get isDesktop => Responsive.isDesktop(this);
  
  double get screenWidth => Responsive.screenWidth(this);
  double get screenHeight => Responsive.screenHeight(this);
  
  EdgeInsets get responsivePadding => Responsive.padding(this);
  double get horizontalPadding => Responsive.horizontalPadding(this);
  double get verticalPadding => Responsive.verticalPadding(this);
  
  double get contentMaxWidth => Responsive.contentMaxWidth(this);
  double get formMaxWidth => Responsive.formMaxWidth(this);
  double get cardMaxWidth => Responsive.cardMaxWidth(this);
}

/// A widget that builds different layouts based on screen size
class ResponsiveBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    if (Responsive.isDesktop(context)) {
      return desktop ?? tablet ?? mobile;
    } else if (Responsive.isTablet(context)) {
      return tablet ?? mobile;
    }
    return mobile;
  }
}

/// A wrapper widget that constrains content width on larger screens
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool center;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
    this.center = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = child;
    
    final effectiveMaxWidth = maxWidth ?? Responsive.contentMaxWidth(context);
    
    if (effectiveMaxWidth != double.infinity) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
        child: content,
      );
      
      if (center) {
        content = Center(child: content);
      }
    }
    
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    
    return content;
  }
}

/// A responsive scaffold that adapts to different screen sizes
class ResponsiveScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final bool useDrawerOnDesktop;
  final Color? backgroundColor;

  const ResponsiveScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.useDrawerOnDesktop = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    // On desktop, we might want to show drawer as permanent sidebar
    if (Responsive.isDesktop(context) && drawer != null && useDrawerOnDesktop) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: appBar,
        body: Row(
          children: [
            SizedBox(
              width: 280,
              child: drawer!,
            ),
            Expanded(child: body),
          ],
        ),
        floatingActionButton: floatingActionButton,
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      drawer: drawer,
    );
  }
}

/// Responsive grid view that adjusts columns based on screen size
class ResponsiveGridView extends StatelessWidget {
  final List<Widget> children;
  final int? mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final double childAspectRatio;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;

  const ResponsiveGridView({
    super.key,
    required this.children,
    this.mobileColumns,
    this.tabletColumns,
    this.desktopColumns,
    this.crossAxisSpacing = 16,
    this.mainAxisSpacing = 16,
    this.childAspectRatio = 1.0,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final columns = Responsive.value(
      context,
      mobile: mobileColumns ?? 2,
      tablet: tabletColumns ?? 3,
      desktop: desktopColumns ?? 4,
    );

    return GridView.builder(
      padding: padding,
      physics: physics,
      shrinkWrap: shrinkWrap,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisSpacing: mainAxisSpacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

/// Responsive sliver grid delegate
class ResponsiveSliverGridDelegate extends SliverGridDelegateWithFixedCrossAxisCount {
  ResponsiveSliverGridDelegate({
    required BuildContext context,
    int? mobileColumns,
    int? tabletColumns,
    int? desktopColumns,
    double crossAxisSpacing = 16,
    double mainAxisSpacing = 16,
    double childAspectRatio = 1.0,
  }) : super(
          crossAxisCount: Responsive.value(
            context,
            mobile: mobileColumns ?? 2,
            tablet: tabletColumns ?? 3,
            desktop: desktopColumns ?? 4,
          ),
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
          childAspectRatio: childAspectRatio,
        );
}
