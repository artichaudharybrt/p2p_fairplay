import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../main.dart';
import '../utils/responsive.dart';
import 'main_navigation_screen.dart';

class CreateApiKeyScreen extends StatefulWidget {
  const CreateApiKeyScreen({super.key});

  @override
  State<CreateApiKeyScreen> createState() => _CreateApiKeyScreenState();
}

class _CreateApiKeyScreenState extends State<CreateApiKeyScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _apiKeyNameController = TextEditingController();
  bool _isCreating = false;

  @override
  void dispose() {
    _apiKeyNameController.dispose();
    super.dispose();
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
      _isCreating = true;
    });

    try {
      print('[CREATE_API_KEY] 🔐 Ensuring device session...');
      await _authService.ensureDeviceSession();

      print('[CREATE_API_KEY] 🔑 Creating API key: $name');
      final response = await _authService.createApiKey(name: name);
      await _authService.setApiKeySetupDone(true);

      final data = response['data'] ?? response;
      final createdKey = data['apiKey']?.toString() ??
          data['key']?.toString() ??
          data['secret']?.toString();

      if (!mounted) return;

      if (createdKey != null && createdKey.isNotEmpty) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('API Key Created'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Copy and save this key now. You may not see it again.',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    createdKey,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: createdKey));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('API key copied'),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                  child: const Text('Copy'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Continue'),
                ),
              ],
            );
          },
        );
      } else {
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

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const MainNavigationScreen(),
        ),
      );
    } catch (e) {
      print('[CREATE_API_KEY] ❌ Error: $e');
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
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.contentMaxWidth(context)),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: Responsive.spacingXLarge(context)),
                  Container(
                    padding: EdgeInsets.all(Responsive.spacingLarge(context)),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Responsive.borderRadiusLarge(context)),
                    ),
                    child: Icon(
                      Icons.key_rounded,
                      size: Responsive.iconSizeXLarge(context),
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: Responsive.spacingLarge(context)),
                  Text(
                    'Create API Key',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.fontSizeHeading(context),
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: Responsive.spacingSmall(context)),
                  Text(
                    'Set up your first API key to start using the app.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.fontSizeMedium(context),
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: Responsive.spacingLarge(context)),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                      border: Border.all(color: AppColors.surfaceVariant),
                    ),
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
                              Icon(
                                Icons.info_outline,
                                color: AppColors.warning,
                                size: Responsive.iconSizeSmall(context),
                              ),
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
                        TextField(
                          controller: _apiKeyNameController,
                          enabled: !_isCreating,
                          style: TextStyle(fontSize: Responsive.fontSizeMedium(context)),
                          decoration: InputDecoration(
                            labelText: 'API Key Name *',
                            hintText: 'e.g., Production API Key',
                            prefixIcon: Icon(
                              Icons.label_outline,
                              size: Responsive.iconSizeSmall(context),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                              borderSide: const BorderSide(color: AppColors.primary, width: 2),
                            ),
                          ),
                          onSubmitted: (_) => _isCreating ? null : _createApiKey(),
                        ),
                        SizedBox(height: Responsive.spacingMedium(context)),
                        SizedBox(
                          width: double.infinity,
                          height: Responsive.buttonHeight(context),
                          child: ElevatedButton(
                            onPressed: _isCreating ? null : _createApiKey,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(Responsive.borderRadius(context)),
                              ),
                            ),
                            child: _isCreating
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
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
