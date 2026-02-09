import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../main.dart';
import '../utils/responsive.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  bool _isOfflineMode = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  // API Keys state
  List<Map<String, dynamic>> _apiKeys = [];
  bool _isApiKeysLoading = true;
  bool _isCreatingApiKey = false;
  final TextEditingController _apiKeyNameController = TextEditingController();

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
    _loadApiKeys();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _apiKeyNameController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    print('[PROFILE] 👤 Loading user profile data...');
    setState(() {
      _isLoading = true;
    });
    
    try {
      print('[PROFILE] 🌐 Fetching fresh profile data from API...');
      final profileData = await _authService.fetchUserProfile();
      print('[PROFILE] ✅ Fresh profile data loaded from API');
      
      setState(() {
        _userData = profileData;
        _isLoading = false;
        _isOfflineMode = false;
      });
      _animationController.forward();
    } catch (e) {
      print('[PROFILE] ❌ API fetch failed: $e');
      
      if (e.toString().toLowerCase().contains('user not found') ||
          e.toString().toLowerCase().contains('inactive') ||
          e.toString().toLowerCase().contains('session expired')) {
        
        print('[PROFILE] 🔐 Authentication issue detected, using stored data only');
        
        try {
          final storedData = await _authService.getUserData();
          setState(() {
            _userData = storedData;
            _isLoading = false;
            _isOfflineMode = true;
          });
          _animationController.forward();
          
          if (storedData != null) {
            print('[PROFILE] ✅ Using stored profile data');
            
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.cloud_off, color: Colors.white, size: 18),
                      SizedBox(width: 12),
                      Text('Using offline profile data'),
                    ],
                  ),
                  backgroundColor: AppColors.warning,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  action: SnackBarAction(
                    label: 'Refresh',
                    textColor: Colors.white,
                    onPressed: _loadUserData,
                  ),
                ),
              );
            }
          } else {
            print('[PROFILE] ⚠️ No stored data available either');
            setState(() {
              _isLoading = false;
            });
            
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Unable to load profile data. Please try logging in again.'),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  action: SnackBarAction(
                    label: 'Login',
                    textColor: Colors.white,
                    onPressed: _logout,
                  ),
                ),
              );
            }
          }
        } catch (fallbackError) {
          print('[PROFILE] ❌ Fallback also failed: $fallbackError');
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        try {
          print('[PROFILE] 🔄 Network error, falling back to stored user data...');
          final storedData = await _authService.getUserData();
          
          setState(() {
            _userData = storedData;
            _isLoading = false;
            _isOfflineMode = true;
          });
          _animationController.forward();
          
          if (storedData != null) {
            print('[PROFILE] ✅ Stored profile data loaded as fallback');
          }
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.wifi_off, color: Colors.white, size: 18),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Network error. Using cached data.')),
                  ],
                ),
                backgroundColor: AppColors.warning,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                action: SnackBarAction(
                  label: 'Retry',
                  textColor: Colors.white,
                  onPressed: _loadUserData,
                ),
              ),
            );
          }
        } catch (fallbackError) {
          print('[PROFILE] ❌ Fallback also failed: $fallbackError');
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _loadApiKeys() async {
    print('[PROFILE] 🔑 Loading API keys...');
    setState(() {
      _isApiKeysLoading = true;
    });
    
    try {
      final response = await _authService.getApiKeys();
      final keysData = response['data'] ?? [];
      
      setState(() {
        _apiKeys = List<Map<String, dynamic>>.from(keysData);
        _isApiKeysLoading = false;
      });
      print('[PROFILE] ✅ API keys loaded: ${_apiKeys.length}');
    } catch (e) {
      print('[PROFILE] ❌ Error loading API keys: $e');
      setState(() {
        _isApiKeysLoading = false;
      });
    }
  }

  Future<void> _createApiKey() async {
    final name = _apiKeyNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter API key name'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    
    setState(() {
      _isCreatingApiKey = true;
    });
    
    try {
      await _authService.createApiKey(name: name);
      _apiKeyNameController.clear();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 18),
                SizedBox(width: 12),
                Text('API key created successfully!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
      
      // Reload API keys
      await _loadApiKeys();
    } catch (e) {
      print('[PROFILE] ❌ Error creating API key: $e');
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
    } finally {
      setState(() {
        _isCreatingApiKey = false;
      });
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.copy, color: Colors.white, size: 18),
            const SizedBox(width: 12),
            Text('$label copied to clipboard'),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _logout() async {
    showDialog(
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
          content: const Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  await _authService.logoutEverywhere();
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error logging out: $e'),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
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
                  onRefresh: () async {
                    await _loadUserData();
                    await _loadApiKeys();
                  },
                  color: AppColors.primary,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
                      child: CustomScrollView(
                        slivers: [
                          // Profile Header
                          SliverToBoxAdapter(
                            child: Container(
                              padding: EdgeInsets.all(horizontalPadding),
                              child: Column(
                                children: [
                                  // Top Actions
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Profile',
                                        style: TextStyle(
                                          fontSize: Responsive.fontSizeHeading(context),
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceVariant,
                                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                            ),
                                            child: IconButton(
                                              icon: Icon(Icons.refresh_rounded, size: Responsive.iconSizeMedium(context)),
                                              onPressed: _loadUserData,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          SizedBox(width: Responsive.spacingSmall(context)),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: AppColors.error.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                            ),
                                            child: IconButton(
                                              icon: Icon(Icons.logout_rounded, size: Responsive.iconSizeMedium(context)),
                                              onPressed: _logout,
                                              color: AppColors.error,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  
                                  SizedBox(height: Responsive.spacingLarge(context)),
                                  
                                  // Profile Card
                                  Container(
                                    width: double.infinity,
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
                                        // Avatar
                                        Container(
                                          padding: EdgeInsets.all(Responsive.spacingSmall(context) / 2),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(Responsive.avatarSizeLarge(context)),
                                          ),
                                          child: CircleAvatar(
                                            radius: Responsive.avatarSizeMedium(context),
                                            backgroundColor: Colors.white,
                                            child: Text(
                                              _userData?['firstName']?.substring(0, 1).toUpperCase() ?? 'U',
                                              style: TextStyle(
                                                fontSize: Responsive.fontSizeHeading(context),
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: Responsive.spacingMedium(context)),
                                        Text(
                                          '${_userData?['firstName'] ?? ''} ${_userData?['lastName'] ?? ''}',
                                          style: TextStyle(
                                            fontSize: Responsive.fontSizeTitle(context),
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: Responsive.spacingSmall(context) / 2),
                                        Text(
                                          _userData?['email'] ?? '',
                                          style: TextStyle(
                                            fontSize: Responsive.fontSizeMedium(context),
                                            color: Colors.white.withOpacity(0.8),
                                          ),
                                        ),
                                        SizedBox(height: Responsive.spacingSmall(context) * 1.5),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: Responsive.spacingMedium(context),
                                            vertical: Responsive.spacingSmall(context),
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                                          ),
                                          child: Text(
                                            (_userData?['role'] ?? 'user').toUpperCase(),
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: Responsive.fontSizeSmall(context),
                                              letterSpacing: 1,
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
                          
                          // Sync Status
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: Container(
                                padding: EdgeInsets.all(Responsive.spacingMedium(context)),
                                decoration: BoxDecoration(
                                  color: _isOfflineMode
                                      ? AppColors.warning.withOpacity(0.1)
                                      : AppColors.success.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                                  border: Border.all(
                                    color: _isOfflineMode
                                        ? AppColors.warning.withOpacity(0.3)
                                        : AppColors.success.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _isOfflineMode ? Icons.cloud_off : Icons.cloud_done,
                                      color: _isOfflineMode ? AppColors.warning : AppColors.success,
                                      size: Responsive.iconSizeSmall(context),
                                    ),
                                    SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                                    Expanded(
                                      child: Text(
                                        _isOfflineMode
                                            ? 'Using offline profile data'
                                            : 'Profile synced with server',
                                        style: TextStyle(
                                          color: _isOfflineMode ? AppColors.warning : AppColors.success,
                                          fontWeight: FontWeight.w600,
                                          fontSize: Responsive.fontSizeMedium(context),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'Pull to refresh',
                                      style: TextStyle(
                                        color: _isOfflineMode
                                            ? AppColors.warning.withOpacity(0.7)
                                            : AppColors.success.withOpacity(0.7),
                                        fontSize: Responsive.fontSizeSmall(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingLarge(context))),
                          
                          // Personal Information Section
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: _buildSection(
                                'Personal Information',
                                Icons.person_outline_rounded,
                                [
                                  _buildInfoItem(Icons.badge_outlined, 'Full Name',
                                      '${_userData?['firstName'] ?? ''} ${_userData?['lastName'] ?? ''}'),
                                  _buildInfoItem(Icons.email_outlined, 'Email', _userData?['email'] ?? ''),
                                  _buildInfoItem(Icons.phone_outlined, 'Phone', _userData?['phoneNumber'] ?? ''),
                                ],
                              ),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: spacing)),
                          

                          
                          // Account Details Section
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: _buildSection(
                                'Account Details',
                                Icons.account_balance_wallet_outlined,
                                [
                                  _buildInfoItem(Icons.account_balance_wallet_outlined, 'Balance',
                                      '₹${_userData?['balance']?.toString() ?? '0.00'}'),
                                  _buildInfoItem(Icons.access_time, 'Last Login',
                                      _formatDate(_userData?['lastLoginAt'])),
                                  _buildInfoItem(Icons.calendar_today_outlined, 'Member Since',
                                      _formatDate(_userData?['createdAt'])),
                                ],
                              ),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: spacing)),
                          
                          // API Keys Section
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                              child: _buildApiKeysSection(),
                            ),
                          ),
                          
                          SliverToBoxAdapter(child: SizedBox(height: Responsive.spacingLarge(context))),
                          


                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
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

  Widget _buildInfoItem(IconData icon, String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.spacingMedium(context),
        vertical: Responsive.spacingSmall(context) * 1.5,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: Responsive.iconSizeSmall(context)),
          SizedBox(width: Responsive.spacingSmall(context) * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: Responsive.fontSizeSmall(context),
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: Responsive.spacingSmall(context) / 4),
                Text(
                  value.isNotEmpty ? value : 'Not provided',
                  style: TextStyle(
                    fontSize: Responsive.fontSizeMedium(context),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(IconData icon, String title, String status, bool isPositive) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.spacingMedium(context),
        vertical: Responsive.spacingSmall(context) * 1.5,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: Responsive.iconSizeSmall(context)),
          SizedBox(width: Responsive.spacingSmall(context) * 1.5),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: Responsive.fontSizeMedium(context),
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.spacingSmall(context) * 1.5,
              vertical: Responsive.spacingSmall(context) * 0.75,
            ),
            decoration: BoxDecoration(
              color: isPositive
                  ? AppColors.success.withOpacity(0.1)
                  : AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPositive ? Icons.check_circle : Icons.warning_amber_rounded,
                  size: Responsive.fontSizeMedium(context),
                  color: isPositive ? AppColors.success : AppColors.warning,
                ),
                SizedBox(width: Responsive.spacingSmall(context) / 2),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: Responsive.fontSizeSmall(context),
                    fontWeight: FontWeight.w600,
                    color: isPositive ? AppColors.success : AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Not available';
    try {
      final date = DateTime.parse(dateString);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return 'Invalid date';
    }
  }

  Widget _buildApiKeysSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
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
                  child: Icon(Icons.key_rounded, color: AppColors.primary, size: Responsive.iconSizeSmall(context)),
                ),
                SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                Expanded(
                  child: Text(
                    'API Keys',
                    style: TextStyle(
                      fontSize: Responsive.fontSizeLarge(context),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (_isApiKeysLoading)
                  SizedBox(
                    width: Responsive.iconSizeSmall(context),
                    height: Responsive.iconSizeSmall(context),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          
          // Content
          if (_isApiKeysLoading)
            Padding(
              padding: EdgeInsets.all(Responsive.spacingLarge(context)),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (_apiKeys.isEmpty)
            // No API Keys - Show Create Form
            _buildCreateApiKeyForm()
          else
            // Show existing API Keys
            _buildApiKeysList(),
        ],
      ),
    );
  }

  Widget _buildCreateApiKeyForm() {
    return Padding(
      padding: EdgeInsets.all(Responsive.spacingMedium(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(Responsive.spacingMedium(context)),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
              border: Border.all(color: AppColors.warning.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.warning, size: Responsive.iconSizeSmall(context)),
                SizedBox(width: Responsive.spacingSmall(context) * 1.5),
                Expanded(
                  child: Text(
                    'No API keys found. Create one to integrate with your applications.',
                    style: TextStyle(
                      fontSize: Responsive.fontSizeSmall(context),
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: Responsive.spacingMedium(context)),
          
          // API Key Name Input
          TextField(
            controller: _apiKeyNameController,
            style: TextStyle(fontSize: Responsive.fontSizeMedium(context)),
            decoration: InputDecoration(
              labelText: 'API Key Name *',
              hintText: 'e.g., Production API Key',
              prefixIcon: Icon(Icons.label_outline, size: Responsive.iconSizeSmall(context)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          SizedBox(height: Responsive.spacingMedium(context)),
          
          // Create Button
          SizedBox(
            width: double.infinity,
            height: Responsive.buttonHeight(context),
            child: ElevatedButton(
              onPressed: _isCreatingApiKey ? null : _createApiKey,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                ),
              ),
              child: _isCreatingApiKey
                  ? SizedBox(
                      width: Responsive.iconSizeSmall(context),
                      height: Responsive.iconSizeSmall(context),
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: Responsive.iconSizeSmall(context)),
                        SizedBox(width: Responsive.spacingSmall(context)),
                        Text(
                          'Create API Key',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: Responsive.fontSizeMedium(context),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApiKeysList() {
    // Get the first active API key to display
    final activeKey = _apiKeys.firstWhere(
      (key) => key['status'] == 'active',
      orElse: () => _apiKeys.first,
    );
    
    return Padding(
      padding: EdgeInsets.all(Responsive.spacingMedium(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Key Name Badge
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.spacingSmall(context) * 1.5,
              vertical: Responsive.spacingSmall(context) * 0.75,
            ),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: Responsive.fontSizeMedium(context), color: AppColors.success),
                SizedBox(width: Responsive.spacingSmall(context) * 0.75),
                Text(
                  activeKey['name'] ?? 'API Key',
                  style: TextStyle(
                    fontSize: Responsive.fontSizeSmall(context),
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
                SizedBox(width: Responsive.spacingSmall(context)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.spacingSmall(context),
                    vertical: Responsive.spacingSmall(context) / 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(Responsive.borderRadius(context) - 2),
                  ),
                  child: Text(
                    (activeKey['status'] ?? 'active').toUpperCase(),
                    style: TextStyle(
                      fontSize: Responsive.fontSizeSmall(context) - 2,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: Responsive.spacingMedium(context)),
          
          // Public Key
          _buildKeyItem(
            'Public Key',
            activeKey['publicKey'] ?? 'Not available',
            Icons.vpn_key_outlined,
          ),
          SizedBox(height: Responsive.spacingSmall(context) * 1.5),
          
          // Secret Key
          _buildKeyItem(
            'Secret Key',
            activeKey['secretKey'] ?? 'Not available',
            Icons.lock_outline,
          ),
          SizedBox(height: Responsive.spacingSmall(context) * 1.5),
          
          // Client Secret
          _buildKeyItem(
            'Client Secret',
            activeKey['clientSecret'] ?? 'Not available',
            Icons.security_outlined,
          ),
          
          SizedBox(height: Responsive.spacingMedium(context)),


          // If there are multiple keys, show count
          if (_apiKeys.length > 1) ...[
            SizedBox(height: Responsive.spacingSmall(context) * 1.5),
            Text(
              'You have ${_apiKeys.length} API keys',
              style: TextStyle(
                fontSize: Responsive.fontSizeSmall(context),
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKeyItem(String label, String value, IconData icon) {
    final displayValue = value.length > 30 
        ? '${value.substring(0, 15)}...${value.substring(value.length - 10)}'
        : value;
    
    return Container(
      padding: EdgeInsets.all(Responsive.spacingSmall(context) * 1.5),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: Responsive.iconSizeSmall(context)),
          SizedBox(width: Responsive.spacingSmall(context) * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: Responsive.fontSizeSmall(context) - 1,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: Responsive.spacingSmall(context) / 2),
                Text(
                  displayValue,
                  style: TextStyle(
                    fontSize: Responsive.fontSizeSmall(context),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(Responsive.borderRadius(context) / 2),
              onTap: () => _copyToClipboard(value, label),
              child: Container(
                padding: EdgeInsets.all(Responsive.spacingSmall(context)),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Responsive.borderRadius(context) / 2),
                ),
                child: Icon(
                  Icons.copy_rounded,
                  color: AppColors.primary,
                  size: Responsive.iconSizeSmall(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Responsive.fontSizeSmall(context),
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: Responsive.fontSizeSmall(context),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
