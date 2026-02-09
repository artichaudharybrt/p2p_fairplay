import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/auth_response.dart';
import '../main.dart';
import '../utils/responsive.dart';
import 'main_navigation_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  int _currentStep = 0;
  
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
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    print('[SIGNUP_SCREEN] 📝 Signup button pressed');
    
    if (!_formKey.currentState!.validate()) {
      print('[SIGNUP_SCREEN] ❌ Form validation failed');
      return;
    }

    print('[SIGNUP_SCREEN] ✅ Form validation passed');
    print('[SIGNUP_SCREEN] 📧 Email: ${_emailController.text.trim()}');
    print('[SIGNUP_SCREEN] 👤 Name: ${_firstNameController.text.trim()} ${_lastNameController.text.trim()}');
    print('[SIGNUP_SCREEN] 📱 Phone: ${_phoneController.text.trim()}');
    print('[SIGNUP_SCREEN] 🔒 Password length: ${_passwordController.text.length}');

    setState(() {
      _isLoading = true;
    });
    print('[SIGNUP_SCREEN] ⏳ Loading state set to true');

    try {
      final signupRequest = SignupRequest(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
      );

      print('[SIGNUP_SCREEN] 📤 Calling auth service signup...');
      final authResponse = await _authService.signup(signupRequest);
      print('[SIGNUP_SCREEN] ✅ Signup successful! User: ${authResponse.user.firstName} ${authResponse.user.lastName}');
      print('[SIGNUP_SCREEN] 🆔 New user ID: ${authResponse.user.id}');
      
      if (mounted) {
        print('[SIGNUP_SCREEN] 🧭 Navigating to main app...');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainNavigationScreen(),
          ),
        );
        
        print('[SIGNUP_SCREEN] 🎉 Showing success message');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.celebration, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Text('Welcome, ${authResponse.user.firstName}!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      print('[SIGNUP_SCREEN] ❌ Signup failed: $e');
      if (mounted) {
        print('[SIGNUP_SCREEN] 🚨 Showing error message');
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
        print('[SIGNUP_SCREEN] ⏳ Loading state set to false');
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
              AppColors.secondary.withOpacity(0.05),
              AppColors.background,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: Responsive.formMaxWidth(context)),
              child: Column(
                children: [
                  // Custom App Bar
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Responsive.spacingSmall(context), vertical: Responsive.spacingSmall(context)),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Container(
                            padding: EdgeInsets.all(Responsive.spacingSmall(context)),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              size: Responsive.iconSizeSmall(context),
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Create Account',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: Responsive.fontSizeLarge(context),
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        SizedBox(width: Responsive.iconSizeXLarge(context)),
                      ],
                    ),
                  ),
                  
                  // Progress Indicator
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: Row(
                      children: [
                        _buildProgressDot(0),
                        Expanded(child: _buildProgressLine(0)),
                        _buildProgressDot(1),
                        Expanded(child: _buildProgressLine(1)),
                        _buildProgressDot(2),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: Responsive.spacingSmall(context)),
                  
                  // Step Labels
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Personal',
                          style: TextStyle(
                            fontSize: Responsive.fontSizeSmall(context),
                            color: _currentStep >= 0 ? AppColors.primary : AppColors.textLight,
                            fontWeight: _currentStep == 0 ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        Text(
                          'Contact',
                          style: TextStyle(
                            fontSize: Responsive.fontSizeSmall(context),
                            color: _currentStep >= 1 ? AppColors.primary : AppColors.textLight,
                            fontWeight: _currentStep == 1 ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        Text(
                          'Security',
                          style: TextStyle(
                            fontSize: Responsive.fontSizeSmall(context),
                            color: _currentStep >= 2 ? AppColors.primary : AppColors.textLight,
                            fontWeight: _currentStep == 2 ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: Responsive.spacingLarge(context)),
                  
                  // Form Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header Icon
                                Center(
                                  child: Container(
                                    padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                                    ),
                                    child: Icon(
                                      _getStepIcon(),
                                      size: Responsive.iconSizeLarge(context),
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ),
                                
                                SizedBox(height: Responsive.spacingLarge(context)),
                                
                                // Step Title
                                Text(
                                  _getStepTitle(),
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeTitle(context),
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: Responsive.spacingSmall(context)),
                                Text(
                                  _getStepSubtitle(),
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeMedium(context),
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                
                                SizedBox(height: Responsive.spacingLarge(context)),
                                
                                // Step Content
                                if (_currentStep == 0) _buildPersonalInfoStep(),
                                if (_currentStep == 1) _buildContactInfoStep(),
                                if (_currentStep == 2) _buildSecurityStep(),
                                
                                SizedBox(height: Responsive.spacingLarge(context)),
                                
                                // Navigation Buttons
                                Row(
                                  children: [
                                    if (_currentStep > 0)
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () {
                                            setState(() {
                                              _currentStep--;
                                            });
                                          },
                                          style: OutlinedButton.styleFrom(
                                            padding: EdgeInsets.symmetric(vertical: Responsive.spacingMedium(context)),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                            ),
                                          ),
                                          child: Text('Back', style: TextStyle(fontSize: Responsive.fontSizeMedium(context))),
                                        ),
                                      ),
                                    if (_currentStep > 0) SizedBox(width: spacing),
                                    Expanded(
                                      flex: _currentStep > 0 ? 2 : 1,
                                      child: ElevatedButton(
                                        onPressed: _isLoading ? null : () {
                                          if (_currentStep < 2) {
                                            if (_validateCurrentStep()) {
                                              setState(() {
                                                _currentStep++;
                                              });
                                            }
                                          } else {
                                            _signup();
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _currentStep == 2 ? AppColors.secondary : AppColors.primary,
                                          padding: EdgeInsets.symmetric(vertical: Responsive.spacingMedium(context)),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                          ),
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
                                                _currentStep == 2 ? 'Create Account' : 'Continue',
                                                style: TextStyle(
                                                  fontSize: Responsive.fontSizeLarge(context),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                                
                                SizedBox(height: Responsive.spacingLarge(context)),
                                
                                // Sign In Link
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Already have an account? ',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: Responsive.fontSizeMedium(context),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: Text(
                                        'Sign In',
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressDot(int step) {
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;
    final dotSize = Responsive.value(context, mobile: 24.0, tablet: 28.0, desktop: 32.0);
    final expandedDotSize = Responsive.value(context, mobile: 32.0, tablet: 36.0, desktop: 40.0);
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isCurrent ? expandedDotSize : dotSize,
      height: dotSize,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
      ),
      child: Center(
        child: isActive && !isCurrent
            ? Icon(Icons.check, size: Responsive.fontSizeMedium(context), color: Colors.white)
            : Text(
                '${step + 1}',
                style: TextStyle(
                  fontSize: Responsive.fontSizeSmall(context),
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : AppColors.textLight,
                ),
              ),
      ),
    );
  }

  Widget _buildProgressLine(int afterStep) {
    final isActive = _currentStep > afterStep;
    return Container(
      height: 3,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  IconData _getStepIcon() {
    switch (_currentStep) {
      case 0:
        return Icons.person_outline;
      case 1:
        return Icons.contact_mail_outlined;
      case 2:
        return Icons.security_outlined;
      default:
        return Icons.person_outline;
    }
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Personal Information';
      case 1:
        return 'Contact Details';
      case 2:
        return 'Set Password';
      default:
        return '';
    }
  }

  String _getStepSubtitle() {
    switch (_currentStep) {
      case 0:
        return 'Tell us about yourself';
      case 1:
        return 'How can we reach you?';
      case 2:
        return 'Secure your account';
      default:
        return '';
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_firstNameController.text.trim().isEmpty) {
          _showValidationError('Please enter your first name');
          return false;
        }
        if (_lastNameController.text.trim().isEmpty) {
          _showValidationError('Please enter your last name');
          return false;
        }
        return true;
      case 1:
        if (_emailController.text.trim().isEmpty) {
          _showValidationError('Please enter your email');
          return false;
        }
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(_emailController.text)) {
          _showValidationError('Please enter a valid email');
          return false;
        }
        if (_phoneController.text.trim().isEmpty) {
          _showValidationError('Please enter your phone number');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: AppColors.warning,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildPersonalInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'First Name',
          style: TextStyle(
            fontSize: Responsive.fontSizeMedium(context),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: Responsive.spacingSmall(context)),
        TextFormField(
          controller: _firstNameController,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(fontSize: Responsive.fontSizeLarge(context)),
          decoration: InputDecoration(
            hintText: 'Enter your first name',
            prefixIcon: Container(
              margin: EdgeInsets.only(left: Responsive.spacingSmall(context) * 1.5, right: Responsive.spacingSmall(context)),
              child: Icon(Icons.person_outline, size: Responsive.iconSizeSmall(context)),
            ),
          ),
        ),
        
        SizedBox(height: Responsive.spacingMedium(context)),
        
        Text(
          'Last Name',
          style: TextStyle(
            fontSize: Responsive.fontSizeMedium(context),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: Responsive.spacingSmall(context)),
        TextFormField(
          controller: _lastNameController,
          textCapitalization: TextCapitalization.words,
          style: TextStyle(fontSize: Responsive.fontSizeLarge(context)),
          decoration: InputDecoration(
            hintText: 'Enter your last name',
            prefixIcon: Container(
              margin: EdgeInsets.only(left: Responsive.spacingSmall(context) * 1.5, right: Responsive.spacingSmall(context)),
              child: Icon(Icons.person_outline, size: Responsive.iconSizeSmall(context)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email Address',
          style: TextStyle(
            fontSize: Responsive.fontSizeMedium(context),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: Responsive.spacingSmall(context)),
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
        ),
        
        SizedBox(height: Responsive.spacingMedium(context)),
        
        Text(
          'Phone Number',
          style: TextStyle(
            fontSize: Responsive.fontSizeMedium(context),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: Responsive.spacingSmall(context)),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          style: TextStyle(fontSize: Responsive.fontSizeLarge(context)),
          decoration: InputDecoration(
            hintText: '+91 99999 99999',
            prefixIcon: Container(
              margin: EdgeInsets.only(left: Responsive.spacingSmall(context) * 1.5, right: Responsive.spacingSmall(context)),
              child: Icon(Icons.phone_outlined, size: Responsive.iconSizeSmall(context)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecurityStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Password',
          style: TextStyle(
            fontSize: Responsive.fontSizeMedium(context),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: Responsive.spacingSmall(context)),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: TextStyle(fontSize: Responsive.fontSizeLarge(context)),
          decoration: InputDecoration(
            hintText: 'Create a strong password',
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
              return 'Please enter a password';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters';
            }
            if (!RegExp(r'^[A-Z]').hasMatch(value)) {
              return 'First letter must be capital';
            }
            return null;
          },
        ),
        
        SizedBox(height: Responsive.spacingMedium(context)),
        
        Text(
          'Confirm Password',
          style: TextStyle(
            fontSize: Responsive.fontSizeMedium(context),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: Responsive.spacingSmall(context)),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          style: TextStyle(fontSize: Responsive.fontSizeLarge(context)),
          decoration: InputDecoration(
            hintText: 'Re-enter your password',
            prefixIcon: Container(
              margin: EdgeInsets.only(left: Responsive.spacingSmall(context) * 1.5, right: Responsive.spacingSmall(context)),
              child: Icon(Icons.lock_outlined, size: Responsive.iconSizeSmall(context)),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: Responsive.iconSizeSmall(context),
              ),
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password';
            }
            if (value != _passwordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
        ),
        
        SizedBox(height: Responsive.spacingMedium(context)),
        
        // Password Requirements
        Container(
          padding: EdgeInsets.all(Responsive.spacingMedium(context)),
          decoration: BoxDecoration(
            color: AppColors.info.withOpacity(0.1),
            borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, size: Responsive.iconSizeSmall(context), color: AppColors.info),
                  SizedBox(width: Responsive.spacingSmall(context)),
                  Text(
                    'Password Requirements',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.info,
                      fontSize: Responsive.fontSizeMedium(context),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Responsive.spacingSmall(context)),
              _buildRequirement('At least 6 characters', _passwordController.text.length >= 6),
              _buildRequirement('First letter must be capital',
                  _passwordController.text.isNotEmpty && RegExp(r'^[A-Z]').hasMatch(_passwordController.text)),
              _buildRequirement('Both passwords match', 
                  _passwordController.text.isNotEmpty && 
                  _passwordController.text == _confirmPasswordController.text),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequirement(String text, bool isMet) {
    return Padding(
      padding: EdgeInsets.only(top: Responsive.spacingSmall(context) / 2),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.circle_outlined,
            size: Responsive.fontSizeLarge(context),
            color: isMet ? AppColors.success : AppColors.textLight,
          ),
          SizedBox(width: Responsive.spacingSmall(context)),
          Text(
            text,
            style: TextStyle(
              fontSize: Responsive.fontSizeSmall(context),
              color: isMet ? AppColors.success : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
