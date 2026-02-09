import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/sms_service.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'utils/responsive.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MyApp());
}

// App Color Scheme
class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryLight = Color(0xFF34D399);
  
  // Accent Colors
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentLight = Color(0xFFFBBF24);
  
  // Background Colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textLight = Color(0xFF94A3B8);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  
  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SMS Auto Reader',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          background: AppColors.background,
          error: AppColors.error,
        ),
        scaffoldBackgroundColor: AppColors.background,
        
        // AppBar Theme
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.textPrimary,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        
        // Card Theme
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: AppColors.surface,
        ),
        
        // Elevated Button Theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        
        // Outlined Button Theme
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        
        // Text Button Theme
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        
        // Input Decoration Theme
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceVariant,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error, width: 2),
          ),
          labelStyle: const TextStyle(color: AppColors.textSecondary),
          hintStyle: const TextStyle(color: AppColors.textLight),
          prefixIconColor: AppColors.textSecondary,
          suffixIconColor: AppColors.textSecondary,
        ),
        
        // Bottom Navigation Bar Theme
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textLight,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedLabelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        
        // Floating Action Button Theme
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: CircleBorder(),
        ),
        
        // Snackbar Theme
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        
        // Dialog Theme
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titleTextStyle: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        
        // Chip Theme
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.surfaceVariant,
          selectedColor: AppColors.primary.withOpacity(0.2),
          labelStyle: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        
        // Divider Theme
        dividerTheme: const DividerThemeData(
          color: AppColors.surfaceVariant,
          thickness: 1,
          space: 1,
        ),
        
        // Text Theme
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          displayMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          displaySmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          headlineLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          headlineSmall: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          titleSmall: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.normal,
            color: AppColors.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: AppColors.textSecondary,
          ),
          bodySmall: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.normal,
            color: AppColors.textSecondary,
          ),
          labelLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          labelMedium: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
          labelSmall: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.textLight,
          ),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  bool _isLoggedIn = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
    _checkAuthStatus();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthStatus() async {
    print('[AUTH_WRAPPER] 🔍 Checking authentication status...');
    try {
      final isLoggedIn = await _authService.isLoggedIn();
      print('[AUTH_WRAPPER] 🔐 Is logged in: $isLoggedIn');
      
      if (isLoggedIn) {
        final isTokenValid = await _authService.validateToken();
        print('[AUTH_WRAPPER] 🎫 Token valid: $isTokenValid');
        
        if (isTokenValid) {
          final userData = await _authService.getUserData();
          if (userData != null) {
            print('[AUTH_WRAPPER] 👤 Found user data: ${userData['firstName']} ${userData['lastName']}');
          }
          setState(() {
            _isLoggedIn = true;
            _isLoading = false;
          });
        } else {
          print('[AUTH_WRAPPER] ❌ Token invalid, logging out...');
          await _authService.logout();
          setState(() {
            _isLoggedIn = false;
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _isLoggedIn = false;
          _isLoading = false;
        });
      }
      
      print('[AUTH_WRAPPER] ✅ Auth status check completed');
    } catch (e) {
      print('[AUTH_WRAPPER] ❌ Error checking auth status: $e');
      setState(() {
        _isLoggedIn = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(Responsive.spacingLarge(context)),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                      ),
                      child: Icon(
                        Icons.sms_rounded,
                        size: Responsive.iconSizeXLarge(context),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: Responsive.spacingLarge(context)),
                    Text(
                      'SMS Auto Reader',
                      style: TextStyle(
                        fontSize: Responsive.fontSizeHeading(context),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: Responsive.spacingSmall(context)),
                    Text(
                      'Smart Payment Tracking',
                      style: TextStyle(
                        fontSize: Responsive.fontSizeLarge(context),
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    SizedBox(height: Responsive.spacingXLarge(context)),
                    SizedBox(
                      width: Responsive.value(context, mobile: 40.0, tablet: 48.0, desktop: 56.0),
                      height: Responsive.value(context, mobile: 40.0, tablet: 48.0, desktop: 56.0),
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return _isLoggedIn ? const MainNavigationScreen() : const LoginScreen();
  }
}

class SmsHomePage extends StatefulWidget {
  const SmsHomePage({super.key});

  @override
  State<SmsHomePage> createState() => _SmsHomePageState();
}

class _SmsHomePageState extends State<SmsHomePage> with SingleTickerProviderStateMixin {
  final SmsService _smsService = SmsService();
  final AuthService _authService = AuthService();
  bool _isListening = false;
  int _processedCount = 0;
  List<String> _recentSms = [];
  String _userName = '';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    print('[SMS_APP] 🚀 App initializing...');
    _loadUserData();
    _initializeSmsService();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    print('[SMS_HOME] 👤 Loading user data...');
    try {
      final userData = await _authService.getUserData();
      if (userData != null) {
        print('[SMS_HOME] ✅ User data loaded: ${userData['firstName']} ${userData['lastName']}');
        setState(() {
          _userName = userData['firstName'] ?? 'User';
        });
      } else {
        print('[SMS_HOME] ⚠️ No user data found');
      }
    } catch (e) {
      print('[SMS_HOME] ❌ Error loading user data: $e');
    }
  }

  static const _smsLifecycleChannel = MethodChannel('com.example.sms/sms_lifecycle');

  Future<void> _logout() async {
    print('[SMS_HOME] 🚪 Logout initiated...');
    try {
      await _authService.logoutEverywhere();
      try {
        await _smsLifecycleChannel.invokeMethod('stopSmsMonitorService');
      } catch (_) {}
      print('[SMS_HOME] ✅ Logout successful');
      if (mounted) {
        print('[SMS_HOME] 🧭 Navigating to login screen...');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('Logged out successfully'),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('[SMS_HOME] ❌ Logout error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error logging out: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _showLogoutDialog() async {
    print('[SMS_HOME] 🤔 Showing logout confirmation dialog...');
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 24),
              ),
              const SizedBox(width: 12),
              const Text('Logout'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Are you sure you want to logout?'),
              SizedBox(height: 8),
              Text(
                'You will need to login again to access the app.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                print('[SMS_HOME] ❌ Logout cancelled by user');
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
              onPressed: () {
                print('[SMS_HOME] ✅ Logout confirmed by user');
                Navigator.of(context).pop();
                _logout();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _initializeSmsService() async {
    print('[SMS_APP] 🔄 Starting SMS service initialization...');
    
    try {
      _smsService.onSmsReceived = (message) {
        print('[SMS_APP] 📱 UI Update - SMS Received: $message');
        setState(() {
          _recentSms.insert(0, '📱 $message');
          if (_recentSms.length > 10) _recentSms.removeLast();
        });
      };
      
      _smsService.onWebhookSent = (message) {
        print('[SMS_APP] ✅ UI Update - Webhook Sent: $message');
        setState(() {
          _processedCount++;
          _recentSms.insert(0, '✅ Webhook: $message');
          if (_recentSms.length > 10) _recentSms.removeLast();
        });
      };
      
      print('[SMS_APP] 📞 Calling initializeSmsListener...');
      await _smsService.initializeSmsListener();
      
      print('[SMS_APP] ✅ SMS listener initialized successfully!');
      setState(() {
        _isListening = true;
      });
    } catch (e) {
      print('[SMS_APP] ❌ Error initializing SMS listener: $e');
      
      if (e.toString().contains('permission')) {
        print('[SMS_APP] ⚠️ SMS permission denied');
      }
      
      setState(() {
        _isListening = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.horizontalPadding(context);
    final spacing = Responsive.spacingMedium(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
            child: CustomScrollView(
              slivers: [
                // Custom App Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(horizontalPadding),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back,',
                              style: TextStyle(
                                fontSize: Responsive.fontSizeMedium(context),
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: Responsive.spacingSmall(context) / 2),
                            Text(
                              _userName.isNotEmpty ? _userName : 'User',
                              style: TextStyle(
                                fontSize: Responsive.fontSizeTitle(context),
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                              ),
                              child: IconButton(
                                icon: Icon(Icons.notifications_outlined, size: Responsive.iconSizeMedium(context)),
                                onPressed: () {},
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(width: Responsive.spacingSmall(context)),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                              ),
                              child: IconButton(
                                icon: Icon(Icons.logout_rounded, size: Responsive.iconSizeMedium(context)),
                                onPressed: _showLogoutDialog,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Status Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: Container(
                      padding: EdgeInsets.all(Responsive.spacingLarge(context)),
                      decoration: BoxDecoration(
                        gradient: AppColors.cardGradient,
                        borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'SMS Listener',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeMedium(context),
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                  SizedBox(height: Responsive.spacingSmall(context) / 2),
                                  Text(
                                    _isListening ? 'Active' : 'Inactive',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeHeading(context),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              ScaleTransition(
                                scale: _isListening ? _pulseAnimation : const AlwaysStoppedAnimation(1.0),
                                child: Container(
                                  padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                  ),
                                  child: Icon(
                                    _isListening ? Icons.wifi_tethering : Icons.wifi_tethering_off,
                                    size: Responsive.iconSizeLarge(context),
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: Responsive.spacingLarge(context)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Responsive.spacingMedium(context),
                              vertical: Responsive.spacingSmall(context) * 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isListening ? Icons.check_circle : Icons.info_outline,
                                  color: Colors.white,
                                  size: Responsive.iconSizeSmall(context),
                                ),
                                SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                Expanded(
                                  child: Text(
                                    _isListening 
                                        ? 'Monitoring incoming SMS for bank transactions'
                                        : 'Tap retry to start monitoring',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: Responsive.fontSizeSmall(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                SliverToBoxAdapter(child: SizedBox(height: spacing)),
                
                // Stats Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: isDesktop
                        ? Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  'Processed',
                                  _processedCount.toString(),
                                  Icons.check_circle_outline,
                                  AppColors.success,
                                ),
                              ),
                              SizedBox(width: spacing),
                              Expanded(
                                child: _buildStatCard(
                                  'Recent SMS',
                                  _recentSms.length.toString(),
                                  Icons.message_outlined,
                                  AppColors.info,
                                ),
                              ),
                              SizedBox(width: spacing),
                              Expanded(
                                child: _buildStatCard(
                                  'Status',
                                  _isListening ? 'Online' : 'Offline',
                                  _isListening ? Icons.cloud_done : Icons.cloud_off,
                                  _isListening ? AppColors.success : AppColors.warning,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  'Processed',
                                  _processedCount.toString(),
                                  Icons.check_circle_outline,
                                  AppColors.success,
                                ),
                              ),
                              SizedBox(width: spacing),
                              Expanded(
                                child: _buildStatCard(
                                  'Recent SMS',
                                  _recentSms.length.toString(),
                                  Icons.message_outlined,
                                  AppColors.info,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                
                SliverToBoxAdapter(child: SizedBox(height: spacing)),
                
                // Recent Activity Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Activity',
                          style: TextStyle(
                            fontSize: Responsive.fontSizeLarge(context),
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (_recentSms.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _recentSms.clear();
                              });
                            },
                            child: const Text('Clear All'),
                          ),
                      ],
                    ),
                  ),
                ),
                
                SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingSmall(context) * 1.5)),
                
                // Activity List
                _recentSms.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                          child: Container(
                            padding: EdgeInsets.all(Responsive.spacingLarge(context)),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                              border: Border.all(color: AppColors.surfaceVariant),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                  ),
                                  child: Icon(
                                    Icons.inbox_outlined,
                                    size: Responsive.iconSizeXLarge(context),
                                    color: AppColors.textLight,
                                  ),
                                ),
                                SizedBox(height: Responsive.spacingMedium(context)),
                                Text(
                                  'No recent activity',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeLarge(context),
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                SizedBox(height: Responsive.spacingSmall(context) / 2),
                                Text(
                                  'Bank SMS will appear here',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeMedium(context),
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final sms = _recentSms[index];
                            final isWebhook = sms.startsWith('✅');
                            return Padding(
                              padding: EdgeInsets.only(
                                left: horizontalPadding,
                                right: horizontalPadding,
                                bottom: index == _recentSms.length - 1 ? 100 : Responsive.spacingSmall(context),
                              ),
                              child: Container(
                                padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                  border: Border.all(
                                    color: isWebhook 
                                        ? AppColors.success.withOpacity(0.3)
                                        : AppColors.surfaceVariant,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.25),
                                      decoration: BoxDecoration(
                                        color: isWebhook
                                            ? AppColors.success.withOpacity(0.1)
                                            : AppColors.info.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(Responsive.borderRadius(context) - 2),
                                      ),
                                      child: Icon(
                                        isWebhook ? Icons.cloud_done : Icons.sms,
                                        color: isWebhook ? AppColors.success : AppColors.info,
                                        size: Responsive.iconSizeSmall(context),
                                      ),
                                    ),
                                    SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                    Expanded(
                                      child: Text(
                                        sms.replaceFirst('📱 ', '').replaceFirst('✅ ', ''),
                                        style: TextStyle(
                                          fontSize: Responsive.fontSizeMedium(context),
                                          color: AppColors.textPrimary,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          childCount: _recentSms.length,
                        ),
                      ),
                
                SliverToBoxAdapter(child: SizedBox(height: horizontalPadding)),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: !_isListening
          ? FloatingActionButton.extended(
              onPressed: _initializeSmsService,
              icon: Icon(Icons.refresh_rounded, size: Responsive.iconSizeSmall(context)),
              label: Text('Retry', style: TextStyle(fontSize: Responsive.fontSizeMedium(context))),
              backgroundColor: AppColors.primary,
            )
          : null,
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(Responsive.spacingMedium(context)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.25),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Responsive.borderRadius(context) - 2),
            ),
            child: Icon(icon, color: color, size: Responsive.iconSizeMedium(context)),
          ),
          SizedBox(height: Responsive.spacingMedium(context)),
          Text(
            value,
            style: TextStyle(
              fontSize: Responsive.fontSizeHeading(context),
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: Responsive.spacingSmall(context) / 2),
          Text(
            title,
            style: TextStyle(
              fontSize: Responsive.fontSizeMedium(context),
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
