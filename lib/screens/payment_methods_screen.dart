import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart';
import '../utils/responsive.dart';
import 'add_upi_screen.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _paymentMethods = [];
  bool _isLoading = true;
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
    _loadPaymentMethods();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadPaymentMethods() async {
    print('[PAYMENT_METHODS] 💳 Loading UPI payment methods from API...');
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final upiData = await _authService.getMyUpiIds();
      final List<dynamic> upiList = upiData['data'] ?? [];
      
      print('[PAYMENT_METHODS] ✅ Loaded ${upiList.length} UPI methods');
      
      // Convert API data to display format
      List<Map<String, dynamic>> methods = [];
      
      for (var upi in upiList) {
        methods.add({
          'id': upi['_id'] ?? upi['id'] ?? '',
          'type': 'UPI',
          'name': upi['upiName'] ?? 'UPI Account',
          'details': upi['upiId'] ?? '',
          'isDefault': upi['isPrimary'] == true,
          'status': upi['status'] ?? 'active',
          'dailyLimit': upi['dailyLimit'] ?? 0,
          'dailyUsed': upi['dailyUsed'] ?? 0,
          'totalTransactions': upi['totalTransactions'] ?? 0,
          'totalAmount': upi['totalAmount'] ?? 0,
          'icon': Icons.qr_code_rounded,
          'color': const Color(0xFF10B981),
          'bankName': upi['bankName'],
          'displayName': upi['displayName'],
        });
      }
      
      setState(() {
        _paymentMethods = methods;
        _isLoading = false;
      });
      _animationController.forward();
      
    } catch (e) {
      print('[PAYMENT_METHODS] ❌ Error loading payment methods: $e');
      setState(() {
        _paymentMethods = [];
        _isLoading = false;
      });
      _animationController.forward();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text('Failed to load payment methods: ${e.toString().replaceFirst('Exception: ', '')}')),
              ],
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _loadPaymentMethods,
            ),
          ),
        );
      }
    }
  }

  void _addPaymentMethod() async {
    print('[PAYMENT_METHODS] ➕ Add payment method pressed');
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildAddPaymentMethodSheet(),
    );
    
    if (result == 'UPI') {
      print('[PAYMENT_METHODS] 🧭 User selected UPI, navigating to UPI form...');
      final upiResult = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const AddUpiScreen(),
        ),
      );
      
      if (upiResult == true) {
        print('[PAYMENT_METHODS] ✅ UPI method added, refreshing list...');
        _loadPaymentMethods();
      }
    }
  }

  void _setDefaultPaymentMethod(String id) {
    setState(() {
      for (var method in _paymentMethods) {
        method['isDefault'] = method['id'] == id;
      }
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Text('Default payment method updated'),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _removePaymentMethod(String id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.delete_outline, color: AppColors.error, size: 24),
            ),
            const SizedBox(width: 12),
            const Text('Remove Method'),
          ],
        ),
        content: const Text('Are you sure you want to remove this payment method?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await _authService.deleteUpiPaymentMethod(id);
                if (mounted) {
                  setState(() {
                    _paymentMethods.removeWhere((method) => method['id'] == id);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white, size: 20),
                          SizedBox(width: 12),
                          Text('Payment method removed'),
                        ],
                      ),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.white, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(e.toString().replaceFirst('Exception: ', '')),
                          ),
                        ],
                      ),
                      backgroundColor: AppColors.error,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                }
              }
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _editPaymentMethod(Map<String, dynamic> method) {
    print('[PAYMENT_METHODS] ✏️ Editing payment method: ${method['id']}');
    
    // Controllers for form fields
    final upiIdController = TextEditingController(text: method['details'] ?? '');
    final upiNameController = TextEditingController(text: method['name'] ?? '');
    final displayNameController = TextEditingController(text: method['displayName'] ?? '');
    final bankNameController = TextEditingController(text: method['bankName'] ?? '');
    final dailyLimitController = TextEditingController(
      text: method['dailyLimit']?.toString() ?? '',
    );
    
    String selectedStatus = method['status'] ?? 'active';
    bool isPrimary = method['isDefault'] == true;
    bool isUpdating = false;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final hPadding = Responsive.horizontalPadding(context);
          final spacingSmall = Responsive.spacingSmall(context);
          final spacingMedium = Responsive.spacingMedium(context);
          final spacingLarge = Responsive.spacingLarge(context);
          final borderRadius = Responsive.borderRadius(context);
          
          return Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(Responsive.borderRadiusLarge(context))),
            ),
            child: DraggableScrollableSheet(
              initialChildSize: 0.85,
              maxChildSize: 0.95,
              minChildSize: 0.5,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: hPadding,
                    right: hPadding,
                    top: hPadding,
                    bottom: MediaQuery.of(context).viewInsets.bottom + hPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      
                      SizedBox(height: spacingMedium),
                      
                      // Header
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(spacingSmall * 1.25),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(borderRadius),
                            ),
                            child: Icon(
                              Icons.edit_rounded,
                              color: AppColors.primary,
                              size: Responsive.iconSizeMedium(context),
                            ),
                          ),
                          SizedBox(width: spacingSmall * 1.5),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit UPI Method',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeXLarge(context),
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Update your UPI payment details',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeSmall(context),
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.close, color: AppColors.textSecondary, size: Responsive.iconSizeMedium(context)),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: spacingLarge),
                      
                      // Form Fields
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: [
                            // UPI ID Field
                            _buildEditTextField(
                              controller: upiIdController,
                              label: 'UPI ID',
                              hint: 'e.g., user@paytm',
                              icon: Icons.qr_code_rounded,
                              isRequired: true,
                            ),
                            
                            SizedBox(height: spacingMedium),
                            
                            // UPI Name Field
                            _buildEditTextField(
                              controller: upiNameController,
                              label: 'UPI Name',
                              hint: 'e.g., My Paytm Account',
                              icon: Icons.label_rounded,
                              isRequired: true,
                            ),
                            
                            SizedBox(height: spacingMedium),
                            
                            // Display Name Field
                            _buildEditTextField(
                              controller: displayNameController,
                              label: 'Display Name',
                              hint: 'e.g., Primary UPI',
                              icon: Icons.badge_rounded,
                            ),
                            
                            SizedBox(height: spacingMedium),
                            
                            // Bank Name Field
                            _buildEditTextField(
                              controller: bankNameController,
                              label: 'Bank Name',
                              hint: 'e.g., Paytm Payments Bank',
                              icon: Icons.account_balance_rounded,
                            ),
                            
                            SizedBox(height: spacingMedium),
                            
                            // Daily Limit Field
                            _buildEditTextField(
                              controller: dailyLimitController,
                              label: 'Daily Limit',
                              hint: 'e.g., 100000',
                              icon: Icons.currency_rupee_rounded,
                              keyboardType: TextInputType.number,
                            ),
                            
                            SizedBox(height: spacingMedium),
                            
                            // Status Selection
                            Text(
                              'Status',
                              style: TextStyle(
                                fontSize: Responsive.fontSizeMedium(context),
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: spacingSmall),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        selectedStatus = 'active';
                                      });
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: spacingSmall * 1.5),
                                      decoration: BoxDecoration(
                                        color: selectedStatus == 'active'
                                            ? AppColors.success.withOpacity(0.1)
                                            : AppColors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(borderRadius),
                                        border: Border.all(
                                          color: selectedStatus == 'active'
                                              ? AppColors.success
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            size: Responsive.iconSizeSmall(context),
                                            color: selectedStatus == 'active'
                                                ? AppColors.success
                                                : AppColors.textSecondary,
                                          ),
                                          SizedBox(width: spacingSmall),
                                          Text(
                                            'Active',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: Responsive.fontSizeMedium(context),
                                              color: selectedStatus == 'active'
                                                  ? AppColors.success
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: spacingSmall * 1.5),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        selectedStatus = 'inactive';
                                      });
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: spacingSmall * 1.5),
                                      decoration: BoxDecoration(
                                        color: selectedStatus == 'inactive'
                                            ? AppColors.error.withOpacity(0.1)
                                            : AppColors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(borderRadius),
                                        border: Border.all(
                                          color: selectedStatus == 'inactive'
                                              ? AppColors.error
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.cancel,
                                            size: Responsive.iconSizeSmall(context),
                                            color: selectedStatus == 'inactive'
                                                ? AppColors.error
                                                : AppColors.textSecondary,
                                          ),
                                          SizedBox(width: spacingSmall),
                                          Text(
                                            'Inactive',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: Responsive.fontSizeMedium(context),
                                              color: selectedStatus == 'inactive'
                                                  ? AppColors.error
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            SizedBox(height: spacingMedium),
                            
                            // Primary Toggle
                            Container(
                              padding: EdgeInsets.all(spacingMedium),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(borderRadius),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.star_rounded,
                                          color: isPrimary ? AppColors.warning : AppColors.textSecondary,
                                          size: Responsive.iconSizeMedium(context),
                                        ),
                                        SizedBox(width: spacingSmall * 1.5),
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
                                                'Use as default payment method',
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
                                    value: isPrimary,
                                    onChanged: (value) {
                                      setModalState(() {
                                        isPrimary = value;
                                      });
                                    },
                                    activeColor: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                            
                            SizedBox(height: spacingLarge),
                          ],
                        ),
                      ),
                      
                      // Update Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.buttonHeightLarge(context),
                        child: ElevatedButton(
                          onPressed: isUpdating
                              ? null
                              : () async {
                                  // Validate required fields
                                  if (upiIdController.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Row(
                                          children: [
                                            Icon(Icons.warning, color: Colors.white, size: 20),
                                            SizedBox(width: 12),
                                            Text('UPI ID is required'),
                                          ],
                                        ),
                                        backgroundColor: AppColors.warning,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    );
                                    return;
                                  }
                                  
                                  if (upiNameController.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Row(
                                          children: [
                                            Icon(Icons.warning, color: Colors.white, size: 20),
                                            SizedBox(width: 12),
                                            Text('UPI Name is required'),
                                          ],
                                        ),
                                        backgroundColor: AppColors.warning,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    );
                                    return;
                                  }
                                  
                                  setModalState(() {
                                    isUpdating = true;
                                  });
                                  
                                  try {
                                    print('[PAYMENT_METHODS] 📤 Updating UPI method...');
                                    
                                    await _authService.updateUpiPaymentMethod(
                                      id: method['id'],
                                      upiId: upiIdController.text.trim(),
                                      upiName: upiNameController.text.trim(),
                                      displayName: displayNameController.text.trim().isNotEmpty
                                          ? displayNameController.text.trim()
                                          : null,
                                      bankName: bankNameController.text.trim().isNotEmpty
                                          ? bankNameController.text.trim()
                                          : null,
                                      status: selectedStatus,
                                      isPrimary: isPrimary,
                                      dailyLimit: dailyLimitController.text.trim().isNotEmpty
                                          ? double.tryParse(dailyLimitController.text.trim())
                                          : null,
                                    );
                                    
                                    print('[PAYMENT_METHODS] ✅ UPI method updated successfully');
                                    
                                    if (mounted) {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: const Row(
                                            children: [
                                              Icon(Icons.check_circle, color: Colors.white, size: 20),
                                              SizedBox(width: 12),
                                              Text('UPI method updated successfully'),
                                            ],
                                          ),
                                          backgroundColor: AppColors.success,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      );
                                      
                                      // Refresh the list
                                      _loadPaymentMethods();
                                    }
                                  } catch (e) {
                                    print('[PAYMENT_METHODS] ❌ Error updating UPI method: $e');
                                    setModalState(() {
                                      isUpdating = false;
                                    });
                                    
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            const Icon(Icons.error_outline, color: Colors.white, size: 20),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                e.toString().replaceFirst('Exception: ', ''),
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(borderRadius),
                            ),
                            elevation: 0,
                          ),
                          child: isUpdating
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
                                    Icon(Icons.save_rounded, size: Responsive.iconSizeSmall(context)),
                                    SizedBox(width: spacingSmall),
                                    Text(
                                      'Update UPI Method',
                                      style: TextStyle(
                                        fontSize: Responsive.fontSizeLarge(context),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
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
            if (isRequired) ...[
              SizedBox(width: Responsive.spacingSmall(context) / 2),
              Text(
                '*',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: Responsive.fontSizeMedium(context),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: Responsive.spacingSmall(context)),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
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
            filled: true,
            fillColor: AppColors.surfaceVariant.withOpacity(0.5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.horizontalPadding(context);
    
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : FadeTransition(
                opacity: _fadeAnimation,
                child: RefreshIndicator(
                  onRefresh: _loadPaymentMethods,
                  color: AppColors.primary,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
                      child: CustomScrollView(
                        slivers: [
                          // Header
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.all(horizontalPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Payment Methods',
                                            style: TextStyle(
                                              fontSize: Responsive.fontSizeHeading(context),
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.spacingSmall(context) / 2),
                                          Text(
                                            'Manage your payment options',
                                            style: TextStyle(
                                              fontSize: Responsive.fontSizeMedium(context),
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                        ),
                                        child: IconButton(
                                          icon: Icon(Icons.add, color: Colors.white, size: Responsive.iconSizeMedium(context)),
                                          onPressed: _addPaymentMethod,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Quick Add Section
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Container(
                                padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.secondary.withOpacity(0.1),
                                      AppColors.secondary.withOpacity(0.05),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                                  border: Border.all(
                                    color: AppColors.secondary.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                      ),
                                      child: Icon(
                                        Icons.add_card_rounded,
                                        color: AppColors.secondary,
                                        size: Responsive.iconSizeMedium(context),
                                      ),
                                    ),
                                    SizedBox(width: Responsive.spacingMedium(context)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Add New Method',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: Responsive.fontSizeLarge(context),
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.spacingSmall(context) / 2),
                                          Text(
                                            'Link bank, card, or UPI',
                                            style: TextStyle(
                                              fontSize: Responsive.fontSizeSmall(context),
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _addPaymentMethod,
                                      icon: Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: Responsive.iconSizeSmall(context),
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingLarge(context))),
                          
                          // Section Header
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Your Payment Methods',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeLarge(context),
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${_paymentMethods.length} methods',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeMedium(context),
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingMedium(context))),
                          
                          // Empty State or Payment Methods List
                          _paymentMethods.isEmpty
                              ? SliverToBoxAdapter(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                                    child: Container(
                                      padding: EdgeInsets.all(Responsive.spacingXLarge(context)),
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
                                              Icons.account_balance_wallet_outlined,
                                              size: Responsive.iconSizeXLarge(context),
                                              color: AppColors.textLight,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.spacingMedium(context)),
                                          Text(
                                            'No payment methods found',
                                            style: TextStyle(
                                              fontSize: Responsive.fontSizeLarge(context),
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.spacingSmall(context) / 2),
                                          Text(
                                            'Add a UPI ID to receive payments',
                                            style: TextStyle(
                                              fontSize: Responsive.fontSizeMedium(context),
                                              color: AppColors.textLight,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.spacingMedium(context)),
                                          ElevatedButton.icon(
                                            onPressed: _addPaymentMethod,
                                            icon: Icon(Icons.add, size: Responsive.iconSizeSmall(context)),
                                            label: Text('Add UPI Method', style: TextStyle(fontSize: Responsive.fontSizeMedium(context))),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.primary,
                                              foregroundColor: Colors.white,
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
                                      final method = _paymentMethods[index];
                                      return Padding(
                                        padding: EdgeInsets.only(
                                          left: horizontalPadding,
                                          right: horizontalPadding,
                                          bottom: index == _paymentMethods.length - 1 ? 100 : Responsive.spacingSmall(context) * 1.5,
                                        ),
                                        child: _buildPaymentMethodCard(method),
                                      );
                                    },
                                    childCount: _paymentMethods.length,
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildPaymentMethodCard(Map<String, dynamic> method) {
    final isDefault = method['isDefault'] == true;
    final isActive = method['status'] == 'active';
    final color = method['color'] as Color;
    
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
        border: Border.all(
          color: isDefault ? color.withOpacity(0.3) : AppColors.surfaceVariant,
          width: isDefault ? 2 : 1,
        ),
        boxShadow: isDefault
            ? [
                BoxShadow(
                  color: color.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
          onTap: () {
            if (!isDefault) {
              _setDefaultPaymentMethod(method['id']);
            }
          },
          child: Padding(
            padding: EdgeInsets.all(Responsive.spacingMedium(context)),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                      ),
                      child: Icon(
                        method['icon'] as IconData,
                        color: color,
                        size: Responsive.iconSizeMedium(context),
                      ),
                    ),
                    SizedBox(width: Responsive.spacingMedium(context)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  method['name'],
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: Responsive.fontSizeLarge(context),
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (isDefault) ...[
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: Responsive.spacingSmall(context),
                                    vertical: Responsive.spacingSmall(context) / 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(Responsive.borderRadius(context) / 2),
                                  ),
                                  child: Text(
                                    'Primary',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeSmall(context) - 1,
                                      fontWeight: FontWeight.w600,
                                      color: color,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          SizedBox(height: Responsive.spacingSmall(context) / 2),
                          Text(
                            method['details'],
                            style: TextStyle(
                              fontSize: Responsive.fontSizeMedium(context),
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: Responsive.spacingSmall(context) / 2),
                          Row(
                            children: [
                              // Status Badge
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.spacingSmall(context),
                                  vertical: Responsive.spacingSmall(context) / 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppColors.success.withOpacity(0.1)
                                      : AppColors.error.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(Responsive.borderRadius(context) / 2),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isActive ? Icons.check_circle : Icons.cancel,
                                      size: Responsive.fontSizeSmall(context),
                                      color: isActive ? AppColors.success : AppColors.error,
                                    ),
                                    SizedBox(width: Responsive.spacingSmall(context) / 2),
                                    Text(
                                      isActive ? 'Active' : 'Inactive',
                                      style: TextStyle(
                                        fontSize: Responsive.fontSizeSmall(context) - 1,
                                        fontWeight: FontWeight.w600,
                                        color: isActive ? AppColors.success : AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: Responsive.spacingSmall(context)),
                              Text(
                                '${method['type']}',
                                style: TextStyle(
                                  fontSize: Responsive.fontSizeSmall(context),
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert, color: AppColors.textSecondary, size: Responsive.iconSizeMedium(context)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.borderRadius(context))),
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            _editPaymentMethod(method);
                            break;
                          case 'default':
                            _setDefaultPaymentMethod(method['id']);
                            break;
                          case 'remove':
                            _removePaymentMethod(method['id']);
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_rounded, size: Responsive.iconSizeSmall(context), color: AppColors.primary),
                              SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                              Text('Edit', style: TextStyle(color: AppColors.primary, fontSize: Responsive.fontSizeMedium(context))),
                            ],
                          ),
                        ),
                        if (!isDefault)
                          PopupMenuItem(
                            value: 'default',
                            child: Row(
                              children: [
                                Icon(Icons.star_outline, size: Responsive.iconSizeSmall(context), color: AppColors.textPrimary),
                                SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                Text('Set as Primary', style: TextStyle(fontSize: Responsive.fontSizeMedium(context))),
                              ],
                            ),
                          ),
                        PopupMenuItem(
                          value: 'remove',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, size: Responsive.iconSizeSmall(context), color: AppColors.error),
                              SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                              Text('Remove', style: TextStyle(color: AppColors.error, fontSize: Responsive.fontSizeMedium(context))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // Stats Row
                if (method['dailyLimit'] != null && method['dailyLimit'] > 0) ...[
                  SizedBox(height: Responsive.spacingSmall(context) * 1.5),
                  Container(
                    padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(Responsive.borderRadius(context) - 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('Daily Limit', '₹${method['dailyLimit']}'),
                        Container(width: 1, height: Responsive.spacingLarge(context), color: AppColors.surfaceVariant),
                        _buildStatItem('Used Today', '₹${method['dailyUsed']}'),
                        Container(width: 1, height: Responsive.spacingLarge(context), color: AppColors.surfaceVariant),
                        _buildStatItem('Transactions', '${method['totalTransactions']}'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: Responsive.fontSizeMedium(context),
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: Responsive.spacingSmall(context) / 4),
        Text(
          label,
          style: TextStyle(
            fontSize: Responsive.fontSizeSmall(context) - 1,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAddPaymentMethodSheet() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(Responsive.borderRadiusLarge(context))),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                
                SizedBox(height: Responsive.spacingLarge(context)),
                
                Text(
                  'Add Payment Method',
                  style: TextStyle(
                    fontSize: Responsive.fontSizeTitle(context),
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: Responsive.spacingSmall(context)),
                Text(
                  'Choose how you want to pay',
                  style: TextStyle(
                    fontSize: Responsive.fontSizeMedium(context),
                    color: AppColors.textSecondary,
                  ),
                ),
                
                SizedBox(height: Responsive.spacingLarge(context)),
                
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      _buildPaymentMethodOption(
                        'Bank Account',
                        'Link your bank account',
                        Icons.account_balance_rounded,
                        const Color(0xFF3B82F6),
                      ),
                      SizedBox(height: Responsive.spacingSmall(context) * 1.5),
                      _buildPaymentMethodOption(
                        'Credit/Debit Card',
                        'Add your card details',
                        Icons.credit_card_rounded,
                        const Color(0xFF8B5CF6),
                      ),
                      SizedBox(height: Responsive.spacingSmall(context) * 1.5),
                      _buildPaymentMethodOption(
                        'UPI',
                        'Connect UPI ID',
                        Icons.qr_code_rounded,
                        const Color(0xFF10B981),
                      ),
                      SizedBox(height: Responsive.spacingSmall(context) * 1.5),
                      _buildPaymentMethodOption(
                        'Digital Wallet',
                        'Link digital wallet',
                        Icons.account_balance_wallet_rounded,
                        const Color(0xFFF59E0B),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethodOption(String title, String subtitle, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
          onTap: () {
            if (title == 'UPI') {
              print('[PAYMENT_METHODS] 💳 UPI option selected');
              Navigator.pop(context, 'UPI');
            } else {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.white, size: Responsive.iconSizeSmall(context)),
                      SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                      Text('$title setup coming soon!', style: TextStyle(fontSize: Responsive.fontSizeMedium(context))),
                    ],
                  ),
                  backgroundColor: AppColors.info,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.borderRadius(context))),
                ),
              );
            }
          },
          child: Padding(
            padding: EdgeInsets.all(Responsive.spacingMedium(context)),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                  ),
                  child: Icon(icon, color: color, size: Responsive.iconSizeMedium(context)),
                ),
                SizedBox(width: Responsive.spacingMedium(context)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: Responsive.fontSizeLarge(context),
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: Responsive.spacingSmall(context) / 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: Responsive.fontSizeSmall(context),
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: Responsive.iconSizeSmall(context),
                  color: AppColors.textLight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
