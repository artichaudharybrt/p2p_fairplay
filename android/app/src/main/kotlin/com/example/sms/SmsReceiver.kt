package com.example.sms

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.provider.Telephony
import android.telephony.SmsMessage
import android.util.Log
import io.flutter.plugin.common.EventChannel

class SmsReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "SMS_RECEIVER"
        @JvmStatic
        @Volatile
        var eventSink: EventChannel.EventSink? = null
        /** SMS that arrived when eventSink was null (e.g. app in background). Sent when Flutter connects. */
        @JvmStatic
        private val pendingSmsList = mutableListOf<Map<String, String>>()
        @JvmStatic
        fun getAndClearPendingSms(): List<Map<String, String>> {
            synchronized(pendingSmsList) {
                val copy = pendingSmsList.toList()
                pendingSmsList.clear()
                return copy
            }
        }
        @JvmStatic
        private fun addPendingSms(senderNumber: String, smsText: String) {
            synchronized(pendingSmsList) {
                pendingSmsList.add(mapOf("senderNumber" to senderNumber, "smsText" to smsText))
                if (pendingSmsList.size > 10) pendingSmsList.removeAt(0)
                Log.d(TAG, "📥 Pending SMS stored (total ${pendingSmsList.size}), will send when Flutter connects")
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        // Force multiple log levels to ensure visibility - ALL LEVELS
        android.util.Log.e(TAG, "📨📨📨 SmsReceiver: onReceive CALLED! 📨📨📨")
        android.util.Log.wtf(TAG, "📨 WTF: SmsReceiver onReceive")
        Log.v(TAG, "📨 VERBOSE: SmsReceiver onReceive")
        Log.d(TAG, "📨 DEBUG: SmsReceiver onReceive")
        Log.i(TAG, "📨 INFO: SmsReceiver triggered")
        Log.w(TAG, "📨 WARN: SmsReceiver triggered")
        Log.e(TAG, "📨 ERROR: SmsReceiver triggered (for visibility)")
        
        // Print to system.out as well
        System.out.println("SMS_RECEIVER: onReceive CALLED!")
        
        Log.d(TAG, "📨 Intent Action: ${intent.action}")
        Log.d(TAG, "📨 eventSink status: ${eventSink != null}")
        Log.d(TAG, "📨 Context: ${context.packageName}")
        
        val isSmsIntent = intent.action == Telephony.Sms.Intents.SMS_RECEIVED_ACTION ||
                intent.action == Telephony.Sms.Intents.SMS_DELIVER_ACTION
        if (isSmsIntent) {
            Log.d(TAG, "✅ SMS intent matched! action=${intent.action}")
            
            // Use Telephony.Sms.Intents.getMessagesFromIntent() - More reliable method
            try {
                val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
                Log.d(TAG, "📦 Messages count from getMessagesFromIntent: ${messages.size}")
                
                if (messages.isEmpty()) {
                    Log.e(TAG, "❌ getMessagesFromIntent returned empty array!")
                    // Fallback to manual PDU parsing
                    Log.d(TAG, "🔄 Trying manual PDU parsing as fallback...")
                } else {
                    // Process messages from getMessagesFromIntent
                    for ((index, smsMessage) in messages.withIndex()) {
                        Log.d(TAG, "📱 Processing message $index of ${messages.size}")
                        
                        val senderNumber = smsMessage.originatingAddress ?: ""
                        val messageBody = smsMessage.messageBody ?: ""
                        
                        Log.d(TAG, "📱 Sender Number: '$senderNumber' (length: ${senderNumber.length})")
                        Log.d(TAG, "📱 Message Body: '${messageBody.take(100)}' (length: ${messageBody.length})")
                        
                        // Try display methods if regular methods are empty
                        var finalSender = senderNumber
                        var finalMessage = messageBody
                        
                        if (senderNumber.isEmpty() || messageBody.isEmpty()) {
                            Log.w(TAG, "⚠️ Regular methods returned empty, trying display methods...")
                            try {
                                val displayMessageBody = smsMessage.displayMessageBody
                                val displayOriginatingAddress = smsMessage.displayOriginatingAddress
                                
                                if (finalSender.isEmpty() && displayOriginatingAddress != null) {
                                    finalSender = displayOriginatingAddress
                                    Log.d(TAG, "📱 Using display sender: '$finalSender'")
                                }
                                
                                if (finalMessage.isEmpty() && displayMessageBody != null && displayMessageBody.isNotEmpty()) {
                                    finalMessage = displayMessageBody
                                    Log.d(TAG, "📱 Using display message: '${finalMessage.take(50)}...'")
                                }
                            } catch (e: Exception) {
                                Log.e(TAG, "❌ Error using display methods: ${e.message}", e)
                            }
                        }
                        
                        if (finalSender.isEmpty() && finalMessage.isEmpty()) {
                            Log.e(TAG, "❌ Both sender and message are empty after all attempts! Skipping SMS.")
                            continue
                        }
                        
                        // Send SMS data to Flutter (or store as pending if eventSink null)
                        val smsData = mapOf(
                            "senderNumber" to finalSender,
                            "smsText" to finalMessage
                        )
                        if (eventSink != null) {
                            try {
                                Log.d(TAG, "📤 Sending SMS data to Flutter via EventChannel...")
                                Log.d(TAG, "📤 Final Sender: '$finalSender'")
                                Log.d(TAG, "📤 Final Message: '${finalMessage.take(100)}'")
                                eventSink?.success(smsData)
                                Log.d(TAG, "✅ SMS data sent to Flutter successfully!")
                            } catch (e: Exception) {
                                Log.e(TAG, "❌ Error sending SMS to Flutter: ${e.message}", e)
                            }
                        } else {
                            Log.w(TAG, "⚠️ eventSink is null - storing as pending (app may have been in background)")
                            addPendingSms(finalSender, finalMessage)
                        }
                        // Always try native webhook when Flutter may be detached (e.g. app removed from recents)
                        WebhookSender.sendIfBankSms(context.applicationContext, finalSender, finalMessage)
                    }
                    return // Successfully processed, no need for fallback
                }
            } catch (e: Exception) {
                Log.e(TAG, "❌ Error using getMessagesFromIntent: ${e.message}", e)
                Log.d(TAG, "🔄 Falling back to manual PDU parsing...")
            }
            
            // Fallback: Manual PDU parsing
            val bundle: Bundle? = intent.extras
            if (bundle == null) {
                Log.e(TAG, "❌ Bundle is null!")
                return
            }
            
            val pdus = bundle.get("pdus") as? Array<*>
            val format = bundle.getString("format")
            
            Log.d(TAG, "📦 PDUs count: ${pdus?.size ?: 0}")
            Log.d(TAG, "📦 Format: $format")
            
            if (pdus == null || pdus.isEmpty()) {
                Log.e(TAG, "❌ PDUs array is null or empty!")
                return
            }
            
            for ((index, pdu) in pdus.withIndex()) {
                Log.d(TAG, "📱 Processing PDU $index of ${pdus.size}")
                Log.d(TAG, "📱 PDU type: ${pdu?.javaClass?.name}")
                Log.d(TAG, "📱 PDU is ByteArray: ${pdu is ByteArray}")
                
                var smsMessage: SmsMessage? = null
                try {
                    smsMessage = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
                        Log.d(TAG, "📱 Using Android M+ API (with format: $format)")
                        if (pdu is ByteArray) {
                            SmsMessage.createFromPdu(pdu, format)
                        } else {
                            Log.e(TAG, "❌ PDU is not ByteArray!")
                            null
                        }
                    } else {
                        Log.d(TAG, "📱 Using legacy API (without format)")
                        @Suppress("DEPRECATION")
                        if (pdu is ByteArray) {
                            SmsMessage.createFromPdu(pdu)
                        } else {
                            Log.e(TAG, "❌ PDU is not ByteArray!")
                            null
                        }
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Error creating SmsMessage: ${e.message}", e)
                    smsMessage = null
                }
                
                if (smsMessage == null) {
                    Log.e(TAG, "❌ smsMessage is null! Skipping...")
                    continue
                }
                
                val senderNumber = smsMessage.originatingAddress ?: ""
                val messageBody = smsMessage.messageBody ?: ""
                
                Log.d(TAG, "📱 Sender Number: '$senderNumber' (length: ${senderNumber.length})")
                Log.d(TAG, "📱 Message Body: '${messageBody.take(100)}' (length: ${messageBody.length})")
                
                // Try alternative methods if regular methods return empty
                var finalSender = senderNumber
                var finalMessage = messageBody
                
                if (senderNumber.isEmpty() || messageBody.isEmpty()) {
                    Log.w(TAG, "⚠️ Regular methods returned empty, trying display methods...")
                    try {
                        val displayMessageBody = smsMessage.displayMessageBody
                        val displayOriginatingAddress = smsMessage.displayOriginatingAddress
                        Log.d(TAG, "📱 Display Sender: '$displayOriginatingAddress'")
                        Log.d(TAG, "📱 Display Message: '${displayMessageBody?.take(50) ?: "null"}'")
                        
                        if (finalSender.isEmpty() && displayOriginatingAddress != null) {
                            finalSender = displayOriginatingAddress
                            Log.d(TAG, "📱 Using display sender: '$finalSender'")
                        }
                        
                        if (finalMessage.isEmpty() && displayMessageBody != null && displayMessageBody.isNotEmpty()) {
                            finalMessage = displayMessageBody
                            Log.d(TAG, "📱 Using display message: '${finalMessage.take(50)}...'")
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Error using display methods: ${e.message}", e)
                    }
                }
                
                if (finalSender.isEmpty() && finalMessage.isEmpty()) {
                    Log.e(TAG, "❌ Both sender and message are empty after all attempts! Skipping SMS.")
                    continue
                }
                
                // Send SMS to Flutter or store as pending
                val smsData = mapOf(
                    "senderNumber" to finalSender,
                    "smsText" to finalMessage
                )
                if (eventSink != null) {
                    try {
                        Log.d(TAG, "📤 Sending SMS data to Flutter via EventChannel...")
                        Log.d(TAG, "📤 Final Sender: '$finalSender'")
                        Log.d(TAG, "📤 Final Message: '${finalMessage.take(100)}'")
                        eventSink?.success(smsData)
                        Log.d(TAG, "✅ SMS data sent to Flutter successfully!")
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Error sending SMS to Flutter: ${e.message}", e)
                    }
                } else {
                    Log.w(TAG, "⚠️ eventSink is null - storing as pending (app may have been in background)")
                    addPendingSms(finalSender, finalMessage)
                }
                WebhookSender.sendIfBankSms(context.applicationContext, finalSender, finalMessage)
            }
        } else {
            Log.d(TAG, "⚠️ Intent action not SMS_RECEIVED or SMS_DELIVER")
            Log.d(TAG, "⚠️ Received: ${intent.action}")
            Log.d(TAG, "⚠️ Received: ${intent.action}")
        }
    }
    
    // Add this to ensure receiver is registered
    init {
        Log.d(TAG, "🔧 SmsReceiver instance created")
    }
}
