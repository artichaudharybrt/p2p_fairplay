import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../utils/responsive.dart';

class OrderDetailScreen extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderDetailScreen({super.key, required this.order});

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

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.copy, color: Colors.white, size: 18),
            const SizedBox(width: 12),
            Text('$label copied'),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day} ${months[date.month - 1]} ${date.year}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = (order['amount'] ?? 0).toDouble();
    final currency = order['currency'] ?? 'INR';
    final status = order['status'] ?? 'pending';
    final userName = order['userName'] ?? 'Unknown';
    final orderId = order['orderId'] ?? order['id'] ?? 'N/A';
    final requestId = order['requestId'] ?? 'N/A';
    final paymentMethod = order['paymentMethod'] ?? 'UPI';
    final utrNumber = order['utrNumber'] ?? 'N/A';
    final description = order['description'] ?? '';
    final createdAt = order['createdAt'];
    
    // Admin UPI details
    final adminUpi = order['adminUpi'] as Map<String, dynamic>?;
    final upiId = adminUpi?['upiId'] ?? 'N/A';
    final upiName = adminUpi?['upiName'] ?? 'N/A';
    
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);
    
    final horizontalPadding = Responsive.horizontalPadding(context);
    final spacing = Responsive.spacingMedium(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
            child: CustomScrollView(
              slivers: [
                // App Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.25),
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
                        SizedBox(width: Responsive.spacingMedium(context)),
                        Expanded(
                          child: Text(
                            'Order Details',
                            style: TextStyle(
                              fontSize: Responsive.fontSizeXLarge(context),
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Amount Card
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
                          // Status Badge
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Responsive.spacingMedium(context),
                              vertical: Responsive.spacingSmall(context),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: Responsive.fontSizeLarge(context), color: Colors.white),
                                SizedBox(width: Responsive.spacingSmall(context) * 0.75),
                                Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeSmall(context),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: Responsive.spacingMedium(context)),
                          
                          // Amount
                          Text(
                            '₹${amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: Responsive.value(context, mobile: 36.0, tablet: 42.0, desktop: 48.0),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: Responsive.spacingSmall(context)),
                          Text(
                            currency,
                            style: TextStyle(
                              fontSize: Responsive.fontSizeLarge(context),
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                          SizedBox(height: Responsive.spacingMedium(context)),
                          
                          // User Name
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Responsive.spacingMedium(context),
                              vertical: Responsive.spacingSmall(context) * 1.25,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_outline, color: Colors.white, size: Responsive.iconSizeSmall(context)),
                                SizedBox(width: Responsive.spacingSmall(context)),
                                Text(
                                  userName,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: Responsive.fontSizeMedium(context),
                                    fontWeight: FontWeight.w500,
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

                // Order Information Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: _buildSection(
                      context,
                      'Order Information',
                      Icons.receipt_long_outlined,
                      [
                        _buildDetailRow(context, 'Order ID', orderId, copyable: true),
                        _buildDetailRow(context, 'Request ID', requestId, copyable: true),
                        _buildDetailRow(context, 'Payment Method', paymentMethod.toUpperCase()),
                        _buildDetailRow(context, 'Created At', _formatDate(createdAt)),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: spacing)),

                // UTR Details Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: _buildSection(
                      context,
                      'Transaction Details',
                      Icons.account_balance_outlined,
                      [
                        _buildDetailRow(context, 'UTR Number', utrNumber, copyable: true, highlight: true),
                        if (description.isNotEmpty)
                          _buildDetailRow(context, 'Description', description),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: spacing)),

                // Admin UPI Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: _buildSection(
                      context,
                      'Payment Receiver',
                      Icons.account_balance_wallet_outlined,
                      [
                        _buildDetailRow(context, 'UPI ID', upiId, copyable: true),
                        _buildDetailRow(context, 'Account Name', upiName),
                        _buildDetailRow(context, 'UPI Status', adminUpi?['status']?.toString().toUpperCase() ?? 'N/A'),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingLarge(context))),

                // Status Timeline
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: Container(
                      padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                        border: Border.all(color: statusColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                            ),
                            child: Icon(statusIcon, color: statusColor, size: Responsive.iconSizeMedium(context)),
                          ),
                          SizedBox(width: Responsive.spacingMedium(context)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Current Status',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeSmall(context),
                                    color: statusColor.withOpacity(0.8),
                                  ),
                                ),
                                SizedBox(height: Responsive.spacingSmall(context) / 2),
                                Text(
                                  status.substring(0, 1).toUpperCase() + status.substring(1),
                                  style: TextStyle(
                                    fontSize: Responsive.fontSizeLarge(context),
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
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

                SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, IconData icon, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(Responsive.spacingMedium(context)),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(Responsive.spacingSmall(context)),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Responsive.borderRadius(context) - 4),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: Responsive.iconSizeSmall(context)),
                ),
                SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: Responsive.fontSizeLarge(context),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value, {bool copyable = false, bool highlight = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.spacingMedium(context),
        vertical: Responsive.spacingSmall(context) * 1.5,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Responsive.value(context, mobile: 100.0, tablet: 120.0, desktop: 140.0),
            child: Text(
              label,
              style: TextStyle(
                fontSize: Responsive.fontSizeSmall(context),
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: Responsive.fontSizeMedium(context),
                fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
                color: highlight ? AppColors.primary : AppColors.textPrimary,
                fontFamily: copyable ? 'monospace' : null,
              ),
            ),
          ),
          if (copyable && value != 'N/A')
            GestureDetector(
              onTap: () => _copyToClipboard(context, value, label),
              child: Container(
                padding: EdgeInsets.all(Responsive.spacingSmall(context) * 0.75),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Responsive.borderRadius(context) / 2),
                ),
                child: Icon(
                  Icons.copy_rounded,
                  size: Responsive.fontSizeMedium(context),
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
