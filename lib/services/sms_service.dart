import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import '../config/app_config.dart';
import 'auth_service.dart';

class SmsService {
  static String get webhookUrl => '${AppConfig.webhookBaseUrl}/sms-received';
  static const EventChannel _smsChannel = EventChannel('com.example.sms/sms_receiver');
  
  Stream<Map<String, dynamic>>? _smsStream;
  final AuthService _authService = AuthService();
  
  // Callback for UI updates
  Function(String)? onSmsReceived;
  Function(String)? onWebhookSent;
  
  // Initialize SMS listener
  Future<void> initializeSmsListener() async {
    print('[SMS_SERVICE] 🔄 Initializing SMS listener...');
    
    // Request permissions first
    print('[SMS_PERMISSION] 🔐 Checking SMS permissions...');
    final hasPermission = await requestSmsPermissions();
    if (!hasPermission) {
      print('[SMS_PERMISSION] ❌ SMS permissions not granted!');
      throw Exception('SMS permissions not granted');
    }
    print('[SMS_PERMISSION] ✅ SMS permissions granted!');

    // Android 13+: notification permission for foreground service "Monitoring SMS" notification
    final notifStatus = await Permission.notification.status;
    if (!notifStatus.isGranted) {
      await Permission.notification.request();
    }

    // Listen to SMS events from native Android
    print('[SMS_SERVICE] 👂 Setting up EventChannel listener...');
    print('[SMS_SERVICE] 📡 EventChannel name: com.example.sms/sms_receiver');
    
    // Create stream handler
    _smsStream = _smsChannel.receiveBroadcastStream().map((dynamic event) {
      print('[SMS_SERVICE] 🎯 RAW Event received from native: $event');
      print('[SMS_SERVICE] 🎯 Event type: ${event.runtimeType}');
      
      if (event is Map) {
        print('[SMS_SERVICE] ✅ Event is a Map, converting...');
        return Map<String, dynamic>.from(event);
      }
      
      print('[SMS_SERVICE] ⚠️ Event is not a Map! Type: ${event.runtimeType}');
      return <String, dynamic>{};
    });

    print('[SMS_SERVICE] ✅ EventChannel stream created');

    print('[SMS_SERVICE] 👂 Subscribing to EventChannel stream...');
    
    // Small delay to ensure native side is ready
    await Future.delayed(const Duration(milliseconds: 300));
    
    _smsStream?.listen(
      (Map<String, dynamic> smsData) {
        print('[SMS_SERVICE] 🎉 SMS DATA RECEIVED FROM NATIVE!');
        print('[SMS_SERVICE] 📦 Received data: $smsData');
        print('[SMS_SERVICE] 📦 Data keys: ${smsData.keys.toList()}');
        print('[SMS_SERVICE] 📦 Data values: ${smsData.values.toList()}');
        
        // Ignore connection test message from native (not real SMS)
        if (smsData.containsKey('test') && !smsData.containsKey('senderNumber')) {
          print('[SMS_SERVICE] ✅ EventChannel connected (test message ignored)');
          return;
        }
        
        final smsText = smsData['smsText']?.toString() ?? '';
        final senderNumber = smsData['senderNumber']?.toString() ?? '';
        
        print('[SMS_RECEIVER] 📱 SMS Received from: "$senderNumber" (length: ${senderNumber.length})');
        print('[SMS_RECEIVER] 📄 SMS Text: "$smsText" (length: ${smsText.length})');
        
        // Check if data is actually empty (real SMS with no content - should not happen)
        if (smsText.isEmpty && senderNumber.isEmpty) {
          print('[SMS_SERVICE] ⚠️ WARNING: Both SMS text and sender number are EMPTY!');
          print('[SMS_SERVICE] ⚠️ Check logcat for SMS_RECEIVER when SMS arrives.');
          return;
        }
        
        // Check if SMS is bank-related (contains UPI Ref No or similar patterns)
        final isBankSms = isBankRelatedSms(smsText);
        print('[SMS_SERVICE] 🔍 Bank SMS check result: $isBankSms');
        
        if (isBankSms) {
          print('[SMS_SERVICE] ✅ Bank-related SMS detected! Sending to webhook...');
          sendToWebhook(
            smsText: smsText,
            senderNumber: senderNumber,
            timestamp: DateTime.now().toIso8601String(),
          );
        } else {
          print('[SMS_SERVICE] ❌ Not a bank-related SMS, ignoring...');
        }
      },
      onError: (error) {
        print('[SMS_SERVICE] ❌ Error in SMS stream: $error');
      },
      onDone: () {
        print('[SMS_SERVICE] ⚠️ SMS stream closed');
      },
    );
    
    print('[SMS_SERVICE] ✅ SMS listener initialized successfully!');
  }

  // Extract transaction reference from SMS text
  Map<String, String?> extractTransactionReference(String smsText) {
    print('[SMS_SERVICE] 🔍 Extracting transaction reference from SMS...');
    
    // Define patterns for different transaction reference types
    final patterns = {
      'UTR': RegExp(r'UTR[:\s]*([A-Z0-9]{10,})', caseSensitive: false),
      'RRN': RegExp(r'RRN[:\s]*([A-Z0-9]{10,})', caseSensitive: false),
      'UPI_REF': RegExp(r'UPI[:\s]*REF[:\s]*NO[:\s]*([A-Z0-9]{10,})', caseSensitive: false),
      'UPI_REF_SHORT': RegExp(r'UPI[:\s]*REF[:\s]*([A-Z0-9]{10,})', caseSensitive: false),
      'REF_NO': RegExp(r'REF[:\s]*NO[:\s]*([A-Z0-9]{10,})', caseSensitive: false),
      'TXN_ID': RegExp(r'TXN[:\s]*ID[:\s]*([A-Z0-9]{10,})', caseSensitive: false),
      'TRANSACTION_ID': RegExp(r'TRANSACTION[:\s]*ID[:\s]*([A-Z0-9]{10,})', caseSensitive: false),
      'REFERENCE': RegExp(r'REFERENCE[:\s]*([A-Z0-9]{10,})', caseSensitive: false),
    };
    
    // Try to match each pattern
    for (var entry in patterns.entries) {
      final match = entry.value.firstMatch(smsText);
      if (match != null && match.group(1) != null) {
        final referenceNumber = match.group(1)!;
        print('[SMS_SERVICE] ✅ Found ${entry.key}: $referenceNumber');
        return {
          'type': entry.key,
          'number': referenceNumber,
        };
      }
    }
    
    // Fallback: Look for any long alphanumeric string (12+ chars) that might be a transaction ID
    final fallbackPattern = RegExp(r'\b([A-Z0-9]{12,})\b', caseSensitive: false);
    final fallbackMatch = fallbackPattern.firstMatch(smsText);
    if (fallbackMatch != null && fallbackMatch.group(1) != null) {
      final referenceNumber = fallbackMatch.group(1)!;
      print('[SMS_SERVICE] ⚠️ Found generic reference (fallback): $referenceNumber');
      return {
        'type': 'GENERIC',
        'number': referenceNumber,
      };
    }
    
    print('[SMS_SERVICE] ❌ No transaction reference found');
    return {
      'type': null,
      'number': null,
    };
  }

  // Check if SMS is bank-related
  bool isBankRelatedSms(String smsText) {
    print('[SMS_SERVICE] 🔍 Checking if SMS is bank-related...');
    final upperText = smsText.toUpperCase();
    
    // Check for common bank-related keywords
    final keywords = [
      'UPI REF NO',
      'UPI REF',
      'UPI',
      'UTR',
      'RRN',
      'NEFT',
      'RTGS',
      'IMPS',
      'BANK',
      'DEBIT',
      'CREDIT',
      'CREDITED',
      'DEBITED',
      'TRANSACTION',
      'PAYMENT',
      'RECEIVED',
      'SENT',
      'ACCOUNT',
      'A/C',
      'TRANSFER',
      'REFUND',
      'CASHBACK',
      'REWARD',
      'BALANCE',
      'BAL:',
      'AVL BAL',
      'AVAILABLE BALANCE',
      'TXN',
      'REF NO',
      'REFERENCE',
      'TRANSACTION ID',
      'TXN ID',
      'PAYTM',
      'PHONEPE',
      'GPAY',
      'GOOGLE PAY',
      'AMAZON PAY',
      'MOBIKWIK',
      'FREECHARGE',
      'WALLET',
      'HDFC',
      'ICICI',
      'SBI',
      'AXIS',
      'KOTAK',
      'INDUSIND',
      'YES BANK',
      'PNB',
      'BOI',
      'CANARA',
      'UNION BANK',
      'FEDERAL',
      'IDFC',
      'BANDHAN',
      'KARUR VYSYA',
      'SOUTH INDIAN',
      'INDIAN OVERSEAS',
      'CENTRAL BANK',
      'BANK OF BARODA',
      'BANK OF MAHARASHTRA',
      'PUNJAB AND SIND',
      'UCO BANK',
      'INDIAN BANK',
      'ALLAHABAD',
      'ANDHRA BANK',
      'CORPORATION BANK',
      'DENA BANK',
      'ORIENTAL BANK',
      'SYNDICATE BANK',
      'UNITED BANK',
      'VIJAYA BANK',
    ];
    
    // Check if SMS contains any bank-related keyword
    for (var keyword in keywords) {
      if (upperText.contains(keyword)) {
        print('[SMS_SERVICE] ✅ Keyword matched: "$keyword"');
        return true;
      }
    }
    
    // Additional pattern checks for transaction references
    final transactionPatterns = [
      RegExp(r'UTR[:\s]*[A-Z0-9]{10,}', caseSensitive: false),
      RegExp(r'RRN[:\s]*[A-Z0-9]{10,}', caseSensitive: false),
      RegExp(r'UPI[:\s]*REF[:\s]*[A-Z0-9]{10,}', caseSensitive: false),
      RegExp(r'REF[:\s]*NO[:\s]*[A-Z0-9]{10,}', caseSensitive: false),
      RegExp(r'TXN[:\s]*ID[:\s]*[A-Z0-9]{10,}', caseSensitive: false),
      RegExp(r'TRANSACTION[:\s]*ID[:\s]*[A-Z0-9]{10,}', caseSensitive: false),
      RegExp(r'[A-Z0-9]{12,}', caseSensitive: false), // Generic long alphanumeric (likely transaction ID)
    ];
    
    for (var pattern in transactionPatterns) {
      if (pattern.hasMatch(smsText)) {
        print('[SMS_SERVICE] ✅ Transaction pattern matched: ${pattern.pattern}');
        return true;
      }
    }
    
    print('[SMS_SERVICE] ❌ No bank-related keywords or patterns found');
    return false;
  }

  // Send SMS data to webhook
  Future<void> sendToWebhook({
    required String smsText,
    String? senderNumber,
    String? timestamp,
    String? senderName,
  }) async {
    print('[SMS_WEBHOOK] 🚀 Starting webhook call...');
    print('[SMS_WEBHOOK] 📍 URL: $webhookUrl');
    
    try {
      // Get the auth token
      final accessToken = await _authService.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        print('[SMS_WEBHOOK] ❌ No access token found! User may not be logged in.');
        onWebhookSent?.call('Error: Not authenticated');
        return;
      }
      print('[SMS_WEBHOOK] 🔐 Auth token found: ${accessToken.substring(0, 20)}...');

      // Extract transaction reference from SMS
      final transactionRef = extractTransactionReference(smsText);
      print('[SMS_WEBHOOK] 🔍 Transaction reference: ${transactionRef['type']} - ${transactionRef['number']}');

      final payload = {
        'smsText': smsText,
        if (senderNumber != null && senderNumber.isNotEmpty) 'senderNumber': senderNumber,
        if (timestamp != null && timestamp.isNotEmpty) 'timestamp': timestamp,
        if (senderName != null && senderName.isNotEmpty) 'senderName': senderName,
        // Only add UTR field for backend compatibility (remove extra fields that backend rejects)
        if (transactionRef['number'] != null) 'utrNumber': transactionRef['number'],
      };

      print('[SMS_WEBHOOK] 📦 Payload: ${json.encode(payload)}');

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'ngrok-skip-browser-warning': 'true',
      };
      print('[SMS_WEBHOOK] 📤 Headers: Content-Type, Authorization: Bearer ${accessToken.substring(0, 20)}...');

      final response = await http.post(
        Uri.parse(webhookUrl),
        headers: headers,
        body: json.encode(payload),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('[SMS_WEBHOOK] ⏱️ Request timeout after 10 seconds');
          throw Exception('Webhook request timeout');
        },
      );

      print('[SMS_WEBHOOK] 📡 Response received. Status: ${response.statusCode}');
      print('[SMS_WEBHOOK] 📄 Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        print('[SMS_WEBHOOK] ✅ SMS sent to webhook successfully! Status: ${response.statusCode}');
        onWebhookSent?.call('SMS sent to webhook successfully');
      } else {
        print('[SMS_WEBHOOK] ❌ Failed to send SMS to webhook: ${response.statusCode} - ${response.body}');
        onWebhookSent?.call('Failed: ${response.statusCode}');
      }
    } catch (e) {
      print('[SMS_WEBHOOK] ❌ Error sending SMS to webhook: $e');
      onWebhookSent?.call('Error: $e');
    }
  }

  // Request SMS permissions
  Future<bool> requestSmsPermissions() async {
    print('[SMS_PERMISSION] 🔐 Starting permission request process...');
    
    // Check SMS permission first
    var smsStatus = await Permission.sms.status;
    print('[SMS_PERMISSION] Initial SMS Permission Status: $smsStatus');
    
    // Request SMS permission if not granted
    if (!smsStatus.isGranted) {
      print('[SMS_PERMISSION] 📝 Requesting SMS permission...');
      smsStatus = await Permission.sms.request();
      print('[SMS_PERMISSION] SMS Permission Request Result: $smsStatus');
      
      // If permanently denied, try to open settings
      if (smsStatus.isPermanentlyDenied) {
        print('[SMS_PERMISSION] ⚠️ SMS permission permanently denied. Please grant from settings.');
        // Note: We can't open settings automatically here, user needs to manually grant
      }
    }
    
    // For SMS receiving, we primarily need READ_SMS permission
    // Phone permission is optional but helps with some devices
    // Let's focus on SMS permission only as it's the main requirement
    
    final finalSmsStatus = await Permission.sms.status;
    final isGranted = finalSmsStatus.isGranted;
    
    print('[SMS_PERMISSION] Final SMS Permission Status: $finalSmsStatus');
    print('[SMS_PERMISSION] Permission Granted: $isGranted');
    
    if (!isGranted) {
      print('[SMS_PERMISSION] ❌ SMS permission not granted. Status: $finalSmsStatus');
      print('[SMS_PERMISSION] 💡 Please go to: Settings > Apps > SMS Auto Reader > Permissions > SMS > Allow');
    }
    
    return isGranted;
  }

  // Check SMS permissions
  Future<bool> checkSmsPermissions() async {
    final smsStatus = await Permission.sms.status;
    final phoneStatus = await Permission.phone.status;
    return smsStatus.isGranted && phoneStatus.isGranted;
  }
}
