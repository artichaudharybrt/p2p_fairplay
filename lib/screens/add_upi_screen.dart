import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart';
import '../utils/responsive.dart';

class AddUpiScreen extends StatefulWidget {
  const AddUpiScreen({super.key});

  @override
  State<AddUpiScreen> createState() => _AddUpiScreenState();
}

class _AddUpiScreenState extends State<AddUpiScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  
  final _upiIdController = TextEditingController();
  final _upiNameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _dailyLimitController = TextEditingController();
  final _qrCodeUrlController = TextEditingController();
  final _notesController = TextEditingController();
  
  bool _isLoading = false;
  String _selectedStatus = 'active';
  bool _isPrimary = false;
  bool _showOptionalFields = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _upiIdController.dispose();
    _upiNameController.dispose();
    _displayNameController.dispose();
    _bankNameController.dispose();
    _dailyLimitController.dispose();
    _qrCodeUrlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addUpiMethod() async {
    print('[ADD_UPI] 💳 Add UPI button pressed');
    
    if (!_formKey.currentState!.validate()) {
      print('[ADD_UPI] ❌ Form validation failed');
      return;
    }

    print('[ADD_UPI] ✅ Form validation passed');

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.addUpiPaymentMethod(
        upiId: _upiIdController.text.trim(),
        upiName: _upiNameController.text.trim(),
        displayName: _displayNameController.text.trim().isNotEmpty 
            ? _displayNameController.text.trim() 
            : null,
        bankName: _bankNameController.text.trim().isNotEmpty 
            ? _bankNameController.text.trim() 
            : null,
        status: _selectedStatus,
        isPrimary: _isPrimary,
        dailyLimit: _dailyLimitController.text.trim().isNotEmpty 
            ? double.tryParse(_dailyLimitController.text.trim()) 
            : null,
        qrCodeUrl: _qrCodeUrlController.text.trim().isNotEmpty 
            ? _qrCodeUrlController.text.trim() 
            : null,
        notes: _notesController.text.trim().isNotEmpty 
            ? _notesController.text.trim() 
            : null,
      );

      print('[ADD_UPI] ✅ UPI method added successfully!');
      
      if (mounted) {
        Navigator.of(context).pop(true);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('UPI payment method added successfully!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      print('[ADD_UPI] ❌ UPI addition failed: $e');
      if (mounted) {
        String errorMessage = e.toString().replaceFirst('Exception: ', '');
        
        if (errorMessage.toLowerCase().contains('session expired') ||
            errorMessage.toLowerCase().contains('login again')) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text('Session Expired'),
                ],
              ),
              content: const Text(
                'Your session has expired. Please login again to continue.',
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Login Again'),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(errorMessage)),
                ],
              ),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: _addUpiMethod,
              ),
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.horizontalPadding(context);
    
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
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.spacingSmall(context),
                      vertical: Responsive.spacingSmall(context),
                    ),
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
                            'Add UPI Method',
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
                  
                  // Form Content
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(horizontalPadding),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Card
                              Container(
                                padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF10B981), Color(0xFF34D399)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.secondary.withOpacity(0.3),
                                      blurRadius: 15,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                      ),
                                      child: Icon(
                                        Icons.qr_code_rounded,
                                        color: Colors.white,
                                        size: Responsive.iconSizeLarge(context),
                                      ),
                                    ),
                                    SizedBox(width: Responsive.spacingMedium(context)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Add UPI Payment',
                                            style: TextStyle(
                                              fontSize: Responsive.fontSizeLarge(context),
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.spacingSmall(context) / 2),
                                          Text(
                                            'Link your UPI ID for seamless payments',
                                            style: TextStyle(
                                              fontSize: Responsive.fontSizeSmall(context),
                                              color: Colors.white.withOpacity(0.8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              SizedBox(height: Responsive.spacingXLarge(context)),
                              
                              // Required Fields Section
                              Text(
                                'Required Information',
                                style: TextStyle(
                                  fontSize: Responsive.fontSizeLarge(context),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: Responsive.spacingMedium(context)),
                          
                          // UPI ID Field
                          _buildTextField(
                            controller: _upiIdController,
                            label: 'UPI ID',
                            hint: 'yourname@paytm',
                            icon: Icons.alternate_email_rounded,
                            isRequired: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'UPI ID is required';
                              }
                              if (!RegExp(r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+$').hasMatch(value)) {
                                return 'Please enter a valid UPI ID';
                              }
                              return null;
                            },
                          ),
                          
                              SizedBox(height: Responsive.spacingMedium(context)),
                          
                          // UPI Name Field
                          _buildTextField(
                            controller: _upiNameController,
                            label: 'Account Name',
                            hint: 'Your Name',
                            icon: Icons.person_outline_rounded,
                            isRequired: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Account name is required';
                              }
                              if (value.length < 2) {
                                return 'Name must be at least 2 characters';
                              }
                              return null;
                            },
                          ),
                          
                          SizedBox(height: Responsive.spacingLarge(context)),
                          
                          // Settings Section
                          Container(
                            padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                              border: Border.all(color: AppColors.surfaceVariant),
                            ),
                            child: Column(
                              children: [
                                // Status Toggle
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(Responsive.spacingSmall(context)),
                                            decoration: BoxDecoration(
                                              color: AppColors.success.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context) / 2),
                                            ),
                                            child: Icon(
                                              Icons.power_settings_new_rounded,
                                              color: AppColors.success,
                                              size: Responsive.iconSizeSmall(context),
                                            ),
                                          ),
                                          SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Active Status',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.textPrimary,
                                                    fontSize: Responsive.fontSizeMedium(context),
                                                  ),
                                                ),
                                                Text(
                                                  'Enable this UPI for payments',
                                                  style: TextStyle(
                                                    fontSize: Responsive.fontSizeSmall(context),
                                                    color: AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: _selectedStatus == 'active',
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedStatus = value ? 'active' : 'inactive';
                                        });
                                      },
                                      activeColor: AppColors.success,
                                    ),
                                  ],
                                ),
                                
                                Divider(height: Responsive.spacingLarge(context)),
                                
                                // Primary Toggle
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(Responsive.spacingSmall(context)),
                                            decoration: BoxDecoration(
                                              color: AppColors.warning.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context) / 2),
                                            ),
                                            child: Icon(
                                              Icons.star_rounded,
                                              color: AppColors.warning,
                                              size: Responsive.iconSizeSmall(context),
                                            ),
                                          ),
                                          SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Set as Primary',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.textPrimary,
                                                    fontSize: Responsive.fontSizeMedium(context),
                                                  ),
                                                ),
                                                Text(
                                                  'Default payment method',
                                                  style: TextStyle(
                                                    fontSize: Responsive.fontSizeSmall(context),
                                                    color: AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: _isPrimary,
                                      onChanged: (value) {
                                        setState(() {
                                          _isPrimary = value;
                                        });
                                      },
                                      activeColor: AppColors.warning,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          SizedBox(height: Responsive.spacingLarge(context)),
                          
                          // Optional Fields Toggle
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _showOptionalFields = !_showOptionalFields;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.tune_rounded,
                                        color: AppColors.textSecondary,
                                        size: Responsive.iconSizeSmall(context),
                                      ),
                                      SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                      Text(
                                        'Additional Options',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textPrimary,
                                          fontSize: Responsive.fontSizeMedium(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Icon(
                                    _showOptionalFields
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.textSecondary,
                                    size: Responsive.iconSizeMedium(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Optional Fields
                          AnimatedCrossFade(
                            firstChild: const SizedBox.shrink(),
                            secondChild: Column(
                              children: [
                                SizedBox(height: Responsive.spacingMedium(context)),
                                _buildTextField(
                                  controller: _displayNameController,
                                  label: 'Display Name',
                                  hint: 'My Primary UPI',
                                  icon: Icons.label_outline_rounded,
                                ),
                                SizedBox(height: Responsive.spacingMedium(context)),
                                _buildTextField(
                                  controller: _bankNameController,
                                  label: 'Bank Name',
                                  hint: 'Paytm Payments Bank',
                                  icon: Icons.account_balance_rounded,
                                ),
                                SizedBox(height: Responsive.spacingMedium(context)),
                                _buildTextField(
                                  controller: _dailyLimitController,
                                  label: 'Daily Limit',
                                  hint: '100000',
                                  icon: Icons.currency_rupee_rounded,
                                  keyboardType: TextInputType.number,
                                  prefix: '₹ ',
                                ),
                                SizedBox(height: Responsive.spacingMedium(context)),
                                _buildTextField(
                                  controller: _notesController,
                                  label: 'Notes',
                                  hint: 'Main receiving account',
                                  icon: Icons.note_outlined,
                                  maxLines: 2,
                                ),
                              ],
                            ),
                            crossFadeState: _showOptionalFields
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 300),
                          ),
                          
                          SizedBox(height: Responsive.spacingXLarge(context)),
                          
                          // Add Button
                          SizedBox(
                            width: double.infinity,
                            height: Responsive.buttonHeightLarge(context),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _addUpiMethod,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.secondary,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: AppColors.secondary.withOpacity(0.6),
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
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_rounded, size: Responsive.iconSizeSmall(context)),
                                        SizedBox(width: Responsive.spacingSmall(context)),
                                        Text(
                                          'Add UPI Method',
                                          style: TextStyle(
                                            fontSize: Responsive.fontSizeLarge(context),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          
                          SizedBox(height: Responsive.spacingMedium(context)),
                          
                          // Info Card
                          Container(
                            padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                            decoration: BoxDecoration(
                              color: AppColors.info.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                              border: Border.all(color: AppColors.info.withOpacity(0.2)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: AppColors.info, size: Responsive.iconSizeSmall(context)),
                                SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                Expanded(
                                  child: Text(
                                    'Only UPI ID and Account Name are required. Additional options are optional.',
                                    style: TextStyle(
                                      color: AppColors.info,
                                      fontSize: Responsive.fontSizeSmall(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          SizedBox(height: Responsive.spacingLarge(context)),
                        ],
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isRequired = false,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    String? prefix,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: Responsive.fontSizeMedium(context),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (isRequired)
              Text(
                ' *',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                  fontSize: Responsive.fontSizeMedium(context),
                ),
              ),
          ],
        ),
        SizedBox(height: Responsive.spacingSmall(context)),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: TextStyle(fontSize: Responsive.fontSizeLarge(context)),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Container(
              margin: EdgeInsets.only(
                left: Responsive.spacingSmall(context) * 1.5,
                right: Responsive.spacingSmall(context),
              ),
              child: Icon(icon, size: Responsive.iconSizeSmall(context)),
            ),
            prefixText: prefix,
          ),
          validator: validator,
        ),
      ],
    );
  }
}
