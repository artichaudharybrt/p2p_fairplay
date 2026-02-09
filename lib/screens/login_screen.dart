import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/auth_response.dart';
import '../main.dart';
import '../utils/responsive.dart';
import 'signup_screen.dart';
import 'main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    print('[LOGIN_SCREEN] 🔐 Login button pressed');
    
    if (!_formKey.currentState!.validate()) {
      print('[LOGIN_SCREEN] ❌ Form validation failed');
      return;
    }

    print('[LOGIN_SCREEN] ✅ Form validation passed');
    print('[LOGIN_SCREEN] 📧 Email: ${_emailController.text.trim()}');
    print('[LOGIN_SCREEN] 🔒 Password length: ${_passwordController.text.length}');

    setState(() {
      _isLoading = true;
    });
    print('[LOGIN_SCREEN] ⏳ Loading state set to true');

    try {
      final loginRequest = LoginRequest(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      print('[LOGIN_SCREEN] 📤 Calling auth service login...');
      final authResponse = await _authService.login(loginRequest);
      print('[LOGIN_SCREEN] ✅ Login successful! User: ${authResponse.user.firstName}');
      
      if (mounted) {
        print('[LOGIN_SCREEN] 🧭 Navigating to main app...');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainNavigationScreen(),
          ),
        );
        
        print('[LOGIN_SCREEN] 🎉 Showing success message');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Text('Welcome back, ${authResponse.user.firstName}!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      print('[LOGIN_SCREEN] ❌ Login failed: $e');
      if (mounted) {
        print('[LOGIN_SCREEN] 🚨 Showing error message');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(e.toString().replaceFirst('Exception: ', ''))),
              ],
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('[LOGIN_SCREEN] ⏳ Loading state set to false');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.horizontalPadding(context);
    final spacing = Responsive.spacingMedium(context);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.05),
              AppColors.background,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(horizontalPadding),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: Responsive.formMaxWidth(context)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: Responsive.spacingXLarge(context)),
                        
                        // Logo Section
                        Center(
                          child: Container(
                            padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.sms_rounded,
                              size: Responsive.iconSizeXLarge(context),
                              color: Colors.white,
                            ),
                          ),
                        ),
                        
                        SizedBox(height: Responsive.spacingLarge(context)),
                        
                        // Title
                        Text(
                          'Welcome Back',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Responsive.fontSizeHeading(context),
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: Responsive.spacingSmall(context)),
                        Text(
                          'Sign in to continue to SMS Auto Reader',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Responsive.fontSizeMedium(context),
                            color: AppColors.textSecondary,
                          ),
                        ),
                        
                        SizedBox(height: Responsive.spacingXLarge(context)),
                        
                        // Login Form
                        Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Email Label
                              Text(
                                'Email Address',
                                style: TextStyle(
                                  fontSize: Responsive.fontSizeMedium(context),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: Responsive.spacingSmall(context)),
                              
                              // Email Field
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: TextStyle(fontSize: Responsive.fontSizeLarge(context)),
                                decoration: InputDecoration(
                                  hintText: 'Enter your email',
                                  prefixIcon: Container(
                                    margin: EdgeInsets.only(left: Responsive.spacingSmall(context) * 1.5, right: Responsive.spacingSmall(context)),
                                    child: Icon(Icons.email_outlined, size: Responsive.iconSizeSmall(context)),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your email';
                                  }
                                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                              ),
                              
                              SizedBox(height: spacing),
                              
                              // Password Label
                              Text(
                                'Password',
                                style: TextStyle(
                                  fontSize: Responsive.fontSizeMedium(context),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: Responsive.spacingSmall(context)),
                              
                              // Password Field
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                style: TextStyle(fontSize: Responsive.fontSizeLarge(context)),
                                decoration: InputDecoration(
                                  hintText: 'Enter your password',
                                  prefixIcon: Container(
                                    margin: EdgeInsets.only(left: Responsive.spacingSmall(context) * 1.5, right: Responsive.spacingSmall(context)),
                                    child: Icon(Icons.lock_outlined, size: Responsive.iconSizeSmall(context)),
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                      size: Responsive.iconSizeSmall(context),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your password';
                                  }
                                  return null;
                                },
                              ),
                              
                              SizedBox(height: Responsive.spacingSmall(context) * 1.5),
                              
                              // Forgot Password
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            Icon(Icons.info_outline, color: Colors.white, size: Responsive.iconSizeSmall(context)),
                                            SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                            Text('Forgot password feature coming soon'),
                                          ],
                                        ),
                                        backgroundColor: AppColors.info,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.borderRadius(context))),
                                      ),
                                    );
                                  },
                                  child: Text('Forgot Password?', style: TextStyle(fontSize: Responsive.fontSizeMedium(context))),
                                ),
                              ),
                              
                              SizedBox(height: Responsive.spacingLarge(context)),
                              
                              // Login Button
                              SizedBox(
                                width: double.infinity,
                                height: Responsive.buttonHeightLarge(context),
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: _isLoading
                                      ? SizedBox(
                                          width: Responsive.iconSizeMedium(context),
                                          height: Responsive.iconSizeMedium(context),
                                          child: const CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : Text(
                                          'Sign In',
                                          style: TextStyle(
                                            fontSize: Responsive.fontSizeLarge(context),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        SizedBox(height: Responsive.spacingLarge(context)),
                        
                        // Divider
                        Row(
                          children: [
                            Expanded(child: Divider(color: AppColors.textLight.withOpacity(0.3))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: spacing),
                              child: Text(
                                'or',
                                style: TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: Responsive.fontSizeMedium(context),
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: AppColors.textLight.withOpacity(0.3))),
                          ],
                        ),
                        
                        SizedBox(height: Responsive.spacingLarge(context)),
                        
                        // Sign Up Link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: Responsive.fontSizeMedium(context),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const SignupScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'Sign Up',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: Responsive.fontSizeMedium(context),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        SizedBox(height: Responsive.spacingLarge(context)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
