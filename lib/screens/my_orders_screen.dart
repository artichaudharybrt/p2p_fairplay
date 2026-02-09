import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart';
import '../utils/responsive.dart';
import 'order_detail_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _orders = [];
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
    _loadOrders();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    print('[MY_ORDERS] 📦 Loading deposit orders...');
    setState(() {
      _isLoading = true;
    });

    try {
      final ordersData = await _authService.getMyDepositOrders();
      
      setState(() {
        _orders = List<Map<String, dynamic>>.from(ordersData['data'] ?? []);
        _isLoading = false;
      });
      _animationController.forward();
      print('[MY_ORDERS] ✅ Orders loaded: ${_orders.length}');
    } catch (e) {
      print('[MY_ORDERS] ❌ Error loading orders: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'paid':
      case 'approved':
        return AppColors.success;
      case 'pending':
      case 'processing':
        return AppColors.warning;
      case 'failed':
      case 'rejected':
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'paid':
      case 'approved':
        return Icons.check_circle_rounded;
      case 'pending':
      case 'processing':
        return Icons.schedule_rounded;
      case 'failed':
      case 'rejected':
      case 'cancelled':
        return Icons.cancel_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.horizontalPadding(context);
    final spacing = Responsive.spacingMedium(context);
    
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : FadeTransition(
                opacity: _fadeAnimation,
                child: RefreshIndicator(
                  onRefresh: _loadOrders,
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
                                    'My Orders',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeHeading(context),
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: Responsive.spacingSmall(context) / 2),
                                  Text(
                                    'View and track your deposit orders',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeMedium(context),
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Stats Card
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Container(
                                padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                                decoration: BoxDecoration(
                                  gradient: AppColors.cardGradient,
                                  borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.3),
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
                                        Icons.receipt_long_rounded,
                                        color: Colors.white,
                                        size: Responsive.iconSizeLarge(context),
                                      ),
                                    ),
                                    SizedBox(width: Responsive.spacingMedium(context)),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total Orders',
                                          style: TextStyle(
                                            fontSize: Responsive.fontSizeMedium(context),
                                            color: Colors.white.withOpacity(0.8),
                                          ),
                                        ),
                                        SizedBox(height: Responsive.spacingSmall(context) / 2),
                                        Text(
                                          '${_orders.length}',
                                          style: TextStyle(
                                            fontSize: Responsive.fontSizeHeading(context),
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingLarge(context))),

                          // Orders Header
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Recent Orders',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeLarge(context),
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${_orders.length} orders',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSizeMedium(context),
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingSmall(context) * 1.5)),

                          // Orders List
                          _orders.isEmpty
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
                                              borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                                            ),
                                            child: Icon(
                                              Icons.inbox_rounded,
                                              size: Responsive.iconSizeXLarge(context),
                                              color: AppColors.textLight,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.spacingMedium(context)),
                                          Text(
                                            'No orders yet',
                                            style: TextStyle(
                                              fontSize: Responsive.fontSizeLarge(context),
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          SizedBox(height: Responsive.spacingSmall(context)),
                                          Text(
                                            'Your deposit orders will appear here',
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

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final amount = (order['amount'] ?? 0).toDouble();
    final status = order['status'] ?? 'pending';
    final userName = order['userName'] ?? 'Unknown';
    final utrNumber = order['utrNumber'] ?? 'N/A';
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(order: order),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.all(Responsive.spacingMedium(context)),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
          border: Border.all(color: AppColors.surfaceVariant),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Amount Icon
                Container(
                  padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                  ),
                  child: Icon(
                    Icons.currency_rupee_rounded,
                    color: AppColors.primary,
                    size: Responsive.iconSizeMedium(context),
                  ),
                ),
                SizedBox(width: Responsive.spacingMedium(context)),
                
                // Order Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '₹${amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: Responsive.fontSizeXLarge(context),
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: Responsive.spacingSmall(context) / 2),
                      Text(
                        userName,
                        style: TextStyle(
                          fontSize: Responsive.fontSizeMedium(context),
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Status Badge
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.spacingSmall(context) * 1.5,
                    vertical: Responsive.spacingSmall(context) * 0.75,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: Responsive.fontSizeMedium(context), color: statusColor),
                      SizedBox(width: Responsive.spacingSmall(context) / 2),
                      Text(
                        status.substring(0, 1).toUpperCase() + status.substring(1),
                        style: TextStyle(
                          fontSize: Responsive.fontSizeSmall(context),
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            SizedBox(height: Responsive.spacingSmall(context) * 1.5),
            
            // UTR Number Row
            Container(
              padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(Responsive.borderRadius(context) - 2),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.receipt_outlined,
                    size: Responsive.fontSizeLarge(context),
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: Responsive.spacingSmall(context)),
                  Text(
                    'UTR: ',
                    style: TextStyle(
                      fontSize: Responsive.fontSizeSmall(context),
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      utrNumber,
                      style: TextStyle(
                        fontSize: Responsive.fontSizeSmall(context),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: Responsive.iconSizeSmall(context),
                    color: AppColors.textLight,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
