import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart';
import '../utils/responsive.dart';
import 'add_upi_screen.dart';

class PaymentDetailsScreen extends StatefulWidget {
  const PaymentDetailsScreen({super.key});

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  String _userName = '';
  double _balance = 0.0;
  List<Map<String, dynamic>> _upiIds = [];
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;
  bool _isUpiLoading = true;
  bool _isOrdersLoading = true;
  double _totalCredits = 0.0;
  double _totalDebits = 0.0;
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
    _loadUserData();
    _loadPaymentHistory();
    _loadMyUpiIds();
    _loadMyOrders();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await _authService.getUserData();
      if (userData != null) {
        setState(() {
          _userName = userData['firstName'] ?? 'User';
          _balance = (userData['balance'] ?? 0).toDouble();
        });
      }
    } catch (e) {
      print('[PAYMENT_DETAILS] Error loading user data: $e');
    }
  }

  Future<void> _loadPaymentHistory() async {
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() {
      _isLoading = false;
    });
    _animationController.forward();
  }

  Future<void> _loadMyUpiIds() async {
    try {
      print('[PAYMENT_DETAILS] 💳 Loading UPI IDs...');
      final upiData = await _authService.getMyUpiIds();
      
      setState(() {
        _upiIds = List<Map<String, dynamic>>.from(upiData['data'] ?? []);
        _isUpiLoading = false;
      });
      print('[PAYMENT_DETAILS] ✅ UPI IDs loaded: ${_upiIds.length}');
    } catch (e) {
      print('[PAYMENT_DETAILS] ❌ Error loading UPI IDs: $e');
      setState(() {
        _isUpiLoading = false;
      });
    }
  }

  Future<void> _loadMyOrders() async {
    try {
      print('[PAYMENT_DETAILS] 📦 Loading payment orders...');
      final ordersData = await _authService.getMyOrders();
      
      setState(() {
        _orders = List<Map<String, dynamic>>.from(ordersData['data'] ?? []);
        _isOrdersLoading = false;
        
        // Calculate totals from orders
        _calculateTotals();
      });
      print('[PAYMENT_DETAILS] ✅ Orders loaded: ${_orders.length}');
    } catch (e) {
      print('[PAYMENT_DETAILS] ❌ Error loading orders: $e');
      setState(() {
        _isOrdersLoading = false;
      });
    }
  }

  void _calculateTotals() {
    double credits = 0.0;
    double debits = 0.0;
    
    for (var order in _orders) {
      final amount = (order['amount'] ?? 0).toDouble();
      final status = order['status'] ?? '';
      
      // Consider completed/paid orders as credits (money received)
      // and created/pending orders as potential incoming payments
      if (status == 'completed' || status == 'paid') {
        credits += amount;
      } else if (status == 'created' || status == 'pending') {
        // Pending orders - could be either based on your business logic
        credits += amount; // Treating all orders as incoming payments
      }
    }
    
    _totalCredits = credits;
    _totalDebits = debits;
  }

  String _upiId(Map<String, dynamic> upi) => upi['_id'] ?? upi['id'] ?? '';

  void _deleteUpi(Map<String, dynamic> upi) {
    final id = _upiId(upi);
    if (id.isEmpty) return;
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
            const Text('Delete UPI ID'),
          ],
        ),
        content: const Text('Are you sure you want to delete this UPI ID?'),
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
                  _loadMyUpiIds();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white, size: 20),
                          SizedBox(width: 12),
                          Text('UPI ID deleted'),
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
                          Expanded(child: Text(e.toString().replaceFirst('Exception: ', ''))),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _editUpi(Map<String, dynamic> upi) {
    final id = _upiId(upi);
    if (id.isEmpty) return;
    final upiIdController = TextEditingController(text: upi['upiId'] ?? '');
    final upiNameController = TextEditingController(text: upi['upiName'] ?? '');
    final displayNameController = TextEditingController(text: upi['displayName'] ?? '');
    final bankNameController = TextEditingController(text: upi['bankName'] ?? '');
    final dailyLimitController = TextEditingController(
      text: (upi['dailyLimit'] != null) ? upi['dailyLimit'].toString() : '',
    );
    String selectedStatus = upi['status'] ?? 'active';
    bool isPrimary = upi['isPrimary'] == true;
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
              initialChildSize: 0.7,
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
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(spacingSmall * 1.25),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(borderRadius),
                            ),
                            child: Icon(Icons.edit_rounded, color: AppColors.primary, size: Responsive.iconSizeMedium(context)),
                          ),
                          SizedBox(width: spacingSmall * 1.5),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit UPI ID',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeXLarge(context),
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Update your UPI details',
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
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: [
                            _buildEditField(upiIdController, 'UPI ID', 'e.g., user@paytm', Icons.qr_code_rounded),
                            SizedBox(height: spacingMedium),
                            _buildEditField(upiNameController, 'UPI Name', 'e.g., My Paytm', Icons.label_rounded),
                            SizedBox(height: spacingMedium),
                            _buildEditField(displayNameController, 'Display Name', 'Optional', Icons.badge_rounded),
                            SizedBox(height: spacingMedium),
                            _buildEditField(bankNameController, 'Bank Name', 'Optional', Icons.account_balance_rounded),
                            SizedBox(height: spacingMedium),
                            _buildEditField(dailyLimitController, 'Daily Limit', 'e.g., 100000', Icons.currency_rupee_rounded, keyboardType: TextInputType.number),
                            SizedBox(height: spacingMedium),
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
                                    onTap: () => setModalState(() => selectedStatus = 'active'),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: spacingSmall * 1.5),
                                      decoration: BoxDecoration(
                                        color: selectedStatus == 'active' ? AppColors.success.withOpacity(0.1) : AppColors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(borderRadius),
                                        border: Border.all(
                                          color: selectedStatus == 'active' ? AppColors.success : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.check_circle, size: Responsive.iconSizeSmall(context), color: selectedStatus == 'active' ? AppColors.success : AppColors.textSecondary),
                                          SizedBox(width: spacingSmall),
                                          Text('Active', style: TextStyle(fontWeight: FontWeight.w600, fontSize: Responsive.fontSizeMedium(context), color: selectedStatus == 'active' ? AppColors.success : AppColors.textSecondary)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: spacingSmall * 1.5),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setModalState(() => selectedStatus = 'inactive'),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(vertical: spacingSmall * 1.5),
                                      decoration: BoxDecoration(
                                        color: selectedStatus == 'inactive' ? AppColors.error.withOpacity(0.1) : AppColors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(borderRadius),
                                        border: Border.all(
                                          color: selectedStatus == 'inactive' ? AppColors.error : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.cancel, size: Responsive.iconSizeSmall(context), color: selectedStatus == 'inactive' ? AppColors.error : AppColors.textSecondary),
                                          SizedBox(width: spacingSmall),
                                          Text('Inactive', style: TextStyle(fontWeight: FontWeight.w600, fontSize: Responsive.fontSizeMedium(context), color: selectedStatus == 'inactive' ? AppColors.error : AppColors.textSecondary)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacingMedium),
                            Container(
                              padding: EdgeInsets.all(spacingMedium),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(borderRadius),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Set as Primary', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: Responsive.fontSizeMedium(context))),
                                  Switch(
                                    value: isPrimary,
                                    onChanged: (value) => setModalState(() => isPrimary = value),
                                    activeColor: AppColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.buttonHeightLarge(context),
                        child: ElevatedButton(
                          onPressed: isUpdating
                              ? null
                              : () async {
                                  if (upiIdController.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text('UPI ID is required'),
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
                                        content: const Text('UPI Name is required'),
                                        backgroundColor: AppColors.warning,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    );
                                    return;
                                  }
                                  setModalState(() => isUpdating = true);
                                  try {
                                    await _authService.updateUpiPaymentMethod(
                                      id: id,
                                      upiId: upiIdController.text.trim(),
                                      upiName: upiNameController.text.trim(),
                                      displayName: displayNameController.text.trim().isNotEmpty ? displayNameController.text.trim() : null,
                                      bankName: bankNameController.text.trim().isNotEmpty ? bankNameController.text.trim() : null,
                                      status: selectedStatus,
                                      isPrimary: isPrimary,
                                      dailyLimit: dailyLimitController.text.trim().isNotEmpty ? double.tryParse(dailyLimitController.text.trim()) : null,
                                    );
                                    if (mounted) {
                                      Navigator.pop(context);
                                      _loadMyUpiIds();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: const Row(
                                            children: [
                                              Icon(Icons.check_circle, color: Colors.white, size: 20),
                                              SizedBox(width: 12),
                                              Text('UPI ID updated'),
                                            ],
                                          ),
                                          backgroundColor: AppColors.success,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    setModalState(() => isUpdating = false);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(e.toString().replaceFirst('Exception: ', '')),
                                          backgroundColor: AppColors.error,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      );
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
                            elevation: 0,
                          ),
                          child: isUpdating
                              ? SizedBox(
                                  width: Responsive.iconSizeMedium(context),
                                  height: Responsive.iconSizeMedium(context),
                                  child: const CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.save_rounded, size: Responsive.iconSizeSmall(context)),
                                    SizedBox(width: spacingSmall),
                                    Text('Update UPI', style: TextStyle(fontSize: Responsive.fontSizeLarge(context), fontWeight: FontWeight.w600)),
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

  Widget _buildEditField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Responsive.fontSizeMedium(context),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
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
    final spacing = Responsive.spacingMedium(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : FadeTransition(
                opacity: _fadeAnimation,
                child: RefreshIndicator(
                  onRefresh: () async {
                    await _loadUserData();
                    await _loadPaymentHistory();
                    await _loadMyUpiIds();
                    await _loadMyOrders();
                  },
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
                                  Text(
                                    'Payment Details',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeHeading(context),
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: Responsive.spacingSmall(context) / 2),
                                  Text(
                                    'Manage your payments and transactions',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeMedium(context),
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Balance Card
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Current Balance',
                                              style: TextStyle(
                                                fontSize: Responsive.fontSizeMedium(context),
                                                color: Colors.white.withOpacity(0.8),
                                              ),
                                            ),
                                            SizedBox(height: Responsive.spacingSmall(context)),
                                            Text(
                                              '₹${_balance.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontSize: Responsive.value(context, mobile: 32.0, tablet: 36.0, desktop: 40.0),
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Container(
                                          padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                          ),
                                          child: Icon(
                                            Icons.account_balance_wallet_rounded,
                                            color: Colors.white,
                                            size: Responsive.iconSizeLarge(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: Responsive.spacingMedium(context)),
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
                                          Icon(Icons.person_outline, color: Colors.white, size: Responsive.iconSizeSmall(context)),
                                          SizedBox(width: Responsive.spacingSmall(context)),
                                          Text(
                                            'Account: $_userName',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.9),
                                              fontSize: Responsive.fontSizeMedium(context),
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
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingLarge(context))),
                          
                          // Quick Stats
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: isDesktop
                                  ? Row(
                                      children: [
                                        Expanded(
                                          child: _buildStatCard(
                                            'Total Credits',
                                            _isOrdersLoading ? '...' : '₹${_totalCredits.toStringAsFixed(2)}',
                                            Icons.arrow_downward_rounded,
                                            AppColors.success,
                                          ),
                                        ),
                                        SizedBox(width: spacing),
                                        Expanded(
                                          child: _buildStatCard(
                                            'Total Debits',
                                            _isOrdersLoading ? '...' : '₹${_totalDebits.toStringAsFixed(2)}',
                                            Icons.arrow_upward_rounded,
                                            AppColors.error,
                                          ),
                                        ),
                                        SizedBox(width: spacing),
                                        Expanded(
                                          child: _buildStatCard(
                                            'UPI IDs',
                                            _isUpiLoading ? '...' : '${_upiIds.length}',
                                            Icons.account_balance_wallet_outlined,
                                            AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Expanded(
                                          child: _buildStatCard(
                                            'Total Credits',
                                            _isOrdersLoading ? '...' : '₹${_totalCredits.toStringAsFixed(2)}',
                                            Icons.arrow_downward_rounded,
                                            AppColors.success,
                                          ),
                                        ),
                                        SizedBox(width: spacing),
                                        Expanded(
                                          child: _buildStatCard(
                                            'Total Debits',
                                            _isOrdersLoading ? '...' : '₹${_totalDebits.toStringAsFixed(2)}',
                                            Icons.arrow_upward_rounded,
                                            AppColors.error,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingLarge(context))),
                          
                          // My UPI IDs Section
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'My UPI IDs',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeLarge(context),
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  if (_upiIds.isNotEmpty)
                                    TextButton.icon(
                                      onPressed: () async {
                                        final result = await Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => const AddUpiScreen(),
                                          ),
                                        );
                                        if (result == true && mounted) _loadMyUpiIds();
                                      },
                                      icon: Icon(Icons.add, size: Responsive.iconSizeSmall(context)),
                                      label: Text('Add', style: TextStyle(fontSize: Responsive.fontSizeMedium(context))),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingSmall(context) * 1.5)),
                          
                          // UPI IDs List
                          SliverToBoxAdapter(
                            child: _isUpiLoading
                                ? Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(horizontalPadding),
                                      child: const CircularProgressIndicator(color: AppColors.primary),
                                    ),
                                  )
                                : _upiIds.isEmpty
                                    ? Padding(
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
                                                  Icons.account_balance_wallet_outlined,
                                                  size: Responsive.iconSizeLarge(context),
                                                  color: AppColors.textLight,
                                                ),
                                              ),
                                              SizedBox(height: Responsive.spacingMedium(context)),
                                              Text(
                                                'No UPI IDs found',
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
                                            ],
                                          ),
                                        ),
                                      )
                                    : SizedBox(
                                        height: Responsive.value(context, mobile: 140.0, tablet: 160.0, desktop: 180.0),
                                        child: ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                                          itemCount: _upiIds.length,
                                          itemBuilder: (context, index) {
                                            final upi = _upiIds[index];
                                            return _buildUpiCard(upi);
                                          },
                                        ),
                                      ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingLarge(context))),
                          
                          // Transaction History Header
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Recent Transactions',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeLarge(context),
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {},
                                    child: Text('See All', style: TextStyle(fontSize: Responsive.fontSizeMedium(context))),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingSmall(context) * 1.5)),
                          
                          // Transaction List (Orders)
                          _isOrdersLoading
                              ? SliverToBoxAdapter(
                                  child: Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(horizontalPadding),
                                      child: const CircularProgressIndicator(color: AppColors.primary),
                                    ),
                                  ),
                                )
                              : _orders.isEmpty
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
                                                  Icons.receipt_long_outlined,
                                                  size: Responsive.iconSizeLarge(context),
                                                  color: AppColors.textLight,
                                                ),
                                              ),
                                              SizedBox(height: Responsive.spacingMedium(context)),
                                              Text(
                                                'No transactions found',
                                                style: TextStyle(
                                                  fontSize: Responsive.fontSizeLarge(context),
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                              SizedBox(height: Responsive.spacingSmall(context) / 2),
                                              Text(
                                                'Your payment orders will appear here',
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
                                          final order = _orders[index];
                                          return Padding(
                                            padding: EdgeInsets.only(
                                              left: horizontalPadding,
                                              right: horizontalPadding,
                                              bottom: index == _orders.length - 1 ? 100 : Responsive.spacingSmall(context) * 1.5,
                                            ),
                                            child: _buildOrderCard(order),
                                          );
                                        },
                                        childCount: _orders.length,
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

  Widget _buildStatCard(String title, String amount, IconData icon, Color color) {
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
            child: Icon(icon, color: color, size: Responsive.iconSizeSmall(context)),
          ),
          SizedBox(height: Responsive.spacingSmall(context) * 1.5),
          Text(
            amount,
            style: TextStyle(
              fontSize: Responsive.fontSizeXLarge(context),
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: Responsive.spacingSmall(context) / 2),
          Text(
            title,
            style: TextStyle(
              fontSize: Responsive.fontSizeSmall(context),
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpiCard(Map<String, dynamic> upi) {
    final isActive = upi['status'] == 'active';
    final isPrimary = upi['isPrimary'] == true;

    return Container(
      width: Responsive.value(context, mobile: 260.0, tablet: 280.0, desktop: 300.0),
      margin: EdgeInsets.only(right: Responsive.spacingMedium(context)),
      padding: EdgeInsets.all(Responsive.spacingMedium(context)),
      decoration: BoxDecoration(
        gradient: isPrimary
            ? const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isPrimary ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
        border: isPrimary ? null : Border.all(color: AppColors.surfaceVariant),
        boxShadow: isPrimary
            ? [
                BoxShadow(
                  color: const Color(0xFF8B5CF6).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(Responsive.spacingSmall(context)),
                decoration: BoxDecoration(
                  color: isPrimary ? Colors.white.withOpacity(0.2) : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(Responsive.borderRadius(context) - 2),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  color: isPrimary ? Colors.white : AppColors.primary,
                  size: Responsive.iconSizeSmall(context),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.spacingSmall(context) * 1.25,
                      vertical: Responsive.spacingSmall(context) / 2,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? (isPrimary ? Colors.white.withOpacity(0.2) : AppColors.success.withOpacity(0.1))
                          : AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Responsive.borderRadius(context) - 4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? Icons.check_circle : Icons.cancel,
                          size: Responsive.fontSizeSmall(context),
                          color: isPrimary
                              ? Colors.white
                              : (isActive ? AppColors.success : AppColors.error),
                        ),
                        SizedBox(width: Responsive.spacingSmall(context) / 2),
                        Text(
                          isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: Responsive.fontSizeSmall(context) - 1,
                            fontWeight: FontWeight.w600,
                            color: isPrimary
                                ? Colors.white
                                : (isActive ? AppColors.success : AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: isPrimary ? Colors.white70 : AppColors.textSecondary,
                      size: Responsive.iconSizeSmall(context),
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Responsive.borderRadius(context))),
                    onSelected: (value) {
                      if (value == 'edit') _editUpi(upi);
                      if (value == 'delete') _deleteUpi(upi);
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
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: Responsive.iconSizeSmall(context), color: AppColors.error),
                            SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                            Text('Delete', style: TextStyle(color: AppColors.error, fontSize: Responsive.fontSizeMedium(context))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                upi['upiId'] ?? 'N/A',
                style: TextStyle(
                  fontSize: Responsive.fontSizeLarge(context),
                  fontWeight: FontWeight.bold,
                  color: isPrimary ? Colors.white : AppColors.textPrimary,
                ),
              ),
              SizedBox(height: Responsive.spacingSmall(context) / 2),
              Text(
                upi['upiName'] ?? 'UPI Account',
                style: TextStyle(
                  fontSize: Responsive.fontSizeSmall(context),
                  color: isPrimary ? Colors.white.withOpacity(0.8) : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final amount = (order['amount'] ?? 0).toDouble();
    final status = order['status'] ?? 'created';
    final description = order['description'] ?? 'Payment Order';
    final payerName = order['payerName'] ?? 'Unknown';
    final orderId = order['orderId'] ?? order['id'] ?? '';
    final createdAt = order['createdAt'] ?? '';
    
    // Format date
    String formattedDate = '';
    if (createdAt.isNotEmpty) {
      try {
        final date = DateTime.parse(createdAt);
        formattedDate = '${date.day}/${date.month}/${date.year}';
      } catch (e) {
        formattedDate = createdAt;
      }
    }
    
    // Determine colors based on status
    Color statusColor;
    Color amountColor = AppColors.success;
    switch (status.toLowerCase()) {
      case 'completed':
      case 'paid':
        statusColor = AppColors.success;
        break;
      case 'created':
      case 'pending':
        statusColor = AppColors.warning;
        break;
      case 'failed':
      case 'cancelled':
        statusColor = AppColors.error;
        amountColor = AppColors.error;
        break;
      default:
        statusColor = AppColors.textSecondary;
    }
    
    return Container(
      padding: EdgeInsets.all(Responsive.spacingMedium(context)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
            decoration: BoxDecoration(
              color: amountColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
            ),
            child: Icon(
              Icons.arrow_downward_rounded,
              color: amountColor,
              size: Responsive.iconSizeSmall(context),
            ),
          ),
          SizedBox(width: Responsive.spacingMedium(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: Responsive.fontSizeMedium(context),
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: Responsive.spacingSmall(context) / 2),
                Text(
                  payerName,
                  style: TextStyle(
                    fontSize: Responsive.fontSizeSmall(context),
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: Responsive.spacingSmall(context) / 4),
                Row(
                  children: [
                    if (formattedDate.isNotEmpty) ...[
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: Responsive.fontSizeSmall(context),
                          color: AppColors.textLight,
                        ),
                      ),
                      SizedBox(width: Responsive.spacingSmall(context)),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.textLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      SizedBox(width: Responsive.spacingSmall(context)),
                    ],
                    Flexible(
                      child: Text(
                        orderId.length > 15 ? '${orderId.substring(0, 15)}...' : orderId,
                        style: TextStyle(
                          fontSize: Responsive.fontSizeSmall(context),
                          color: AppColors.textLight,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+₹${amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: amountColor,
                  fontSize: Responsive.fontSizeLarge(context),
                ),
              ),
              SizedBox(height: Responsive.spacingSmall(context) / 2),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.spacingSmall(context),
                  vertical: Responsive.spacingSmall(context) / 2,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Responsive.borderRadius(context) / 2),
                ),
                child: Text(
                  status.substring(0, 1).toUpperCase() + status.substring(1),
                  style: TextStyle(
                    fontSize: Responsive.fontSizeSmall(context) - 1,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
