package com.example.sms

import android.content.Context
import android.util.Log
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors
import java.util.regex.Pattern

/**
 * Sends bank SMS to webhook from native side when Flutter engine is detached
 * (e.g. app removed from recents). Uses same URL, token (SharedPreferences), and payload as Flutter.
 */
object WebhookSender {
    private const val TAG = "WEBHOOK_NATIVE"
    private const val WEBHOOK_URL = "https://payment.inr.brtmultisoftware.com/api/v1/webhook/sms-received"
    private const val TOKEN_PREFS = "FlutterSharedPreferences"
    private const val TOKEN_KEY = "flutter.access_token"
    private const val TOKEN_KEY_ALT = "access_token"
    private val executor = Executors.newSingleThreadExecutor()

    private val BANK_KEYWORDS = arrayOf(
        "UPI REF NO", "UPI REF", "UPI", "UTR", "RRN", "NEFT", "RTGS", "IMPS", "BANK", "DEBIT", "CREDIT",
        "CREDITED", "DEBITED", "TRANSACTION", "PAYMENT", "RECEIVED", "SENT", "ACCOUNT", "A/C", "TRANSFER",
        "REFUND", "CASHBACK", "REWARD", "BALANCE", "BAL:", "AVL BAL", "AVAILABLE BALANCE", "TXN", "REF NO",
        "REFERENCE", "TRANSACTION ID", "TXN ID", "PAYTM", "PHONEPE", "GPAY", "GOOGLE PAY", "AMAZON PAY",
        "MOBIKWIK", "FREECHARGE", "WALLET", "HDFC", "ICICI", "SBI", "AXIS", "KOTAK", "INDUSIND", "YES BANK"
    )

    private val UTR_PATTERNS = arrayOf(
        Pattern.compile("UTR[:\\s]*([A-Z0-9]{10,})", Pattern.CASE_INSENSITIVE),
        Pattern.compile("RRN[:\\s]*([A-Z0-9]{10,})", Pattern.CASE_INSENSITIVE),
        Pattern.compile("UPI[:\\s]*REF[:\\s]*NO[:\\s]*([A-Z0-9]{10,})", Pattern.CASE_INSENSITIVE),
        Pattern.compile("UPI[:\\s]*REF[:\\s]*([A-Z0-9]{10,})", Pattern.CASE_INSENSITIVE),
        Pattern.compile("REF[:\\s]*NO[:\\s]*([A-Z0-9]{10,})", Pattern.CASE_INSENSITIVE),
        Pattern.compile("TXN[:\\s]*ID[:\\s]*([A-Z0-9]{10,})", Pattern.CASE_INSENSITIVE),
        Pattern.compile("\\b([A-Z0-9]{12,})\\b", Pattern.CASE_INSENSITIVE)
    )

    fun isBankRelatedSms(text: String): Boolean {
        val upper = text.uppercase()
        for (kw in BANK_KEYWORDS) {
            if (upper.contains(kw)) return true
        }
        for (p in UTR_PATTERNS) {
            if (p.matcher(text).find()) return true
        }
        return false
    }

    fun extractUtrNumber(text: String): String? {
        for (p in UTR_PATTERNS) {
            val m = p.matcher(text)
            if (m.find() && m.group(1) != null) return m.group(1)
        }
        return null
    }

    private fun getAccessToken(context: Context): String? {
        return try {
            val prefs = context.getSharedPreferences(TOKEN_PREFS, Context.MODE_PRIVATE)
            var token = prefs.getString(TOKEN_KEY, null) ?: prefs.getString(TOKEN_KEY_ALT, null)
            if (token.isNullOrBlank()) {
                val defaultPrefs = context.getSharedPreferences(context.packageName + "_preferences", Context.MODE_PRIVATE)
                token = defaultPrefs.getString(TOKEN_KEY, null) ?: defaultPrefs.getString(TOKEN_KEY_ALT, null)
            }
            token
        } catch (e: Exception) {
            Log.e(TAG, "getAccessToken error: ${e.message}", e)
            null
        }
    }

    /**
     * Send bank SMS to webhook on background thread. Call this when SMS is received
     * and Flutter might be detached (e.g. app removed from recents).
     */
    fun sendIfBankSms(context: Context, senderNumber: String, smsText: String) {
        if (!isBankRelatedSms(smsText)) {
            Log.d(TAG, "Not bank SMS, skip webhook")
            return
        }
        val token = getAccessToken(context)
        if (token.isNullOrBlank()) {
            Log.w(TAG, "No access token, skip webhook (user not logged in?)")
            return
        }
        executor.execute {
            sendWebhook(context, token, senderNumber, smsText)
        }
    }

    private fun sendWebhook(context: Context, token: String, senderNumber: String, smsText: String) {
        var conn: HttpURLConnection? = null
        try {
            val utr = extractUtrNumber(smsText)
            val payload = JSONObject().apply {
                put("smsText", smsText)
                put("senderNumber", senderNumber)
                put("timestamp", java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSSSSS", java.util.Locale.US).format(java.util.Date()))
                if (!utr.isNullOrEmpty()) put("utrNumber", utr)
            }
            val url = URL(WEBHOOK_URL)
            conn = url.openConnection() as HttpURLConnection
            conn.requestMethod = "POST"
            conn.setRequestProperty("Content-Type", "application/json")
            conn.setRequestProperty("Authorization", "Bearer $token")
            conn.setRequestProperty("ngrok-skip-browser-warning", "true")
            conn.doOutput = true
            conn.connectTimeout = 10000
            conn.readTimeout = 10000
            conn.outputStream.use { it.write(payload.toString().toByteArray(Charsets.UTF_8)) }
            val code = conn.responseCode
            val body = if (code in 200..299) conn.inputStream?.bufferedReader()?.readText() ?: "" else conn.errorStream?.bufferedReader()?.readText() ?: ""
            Log.d(TAG, "Webhook response: $code - $body")
            if (code in 200..299) {
                Log.i(TAG, "Webhook sent successfully (background)")
            } else {
                Log.e(TAG, "Webhook failed: $code")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Webhook error: ${e.message}", e)
        } finally {
            conn?.disconnect()
        }
    }
}
