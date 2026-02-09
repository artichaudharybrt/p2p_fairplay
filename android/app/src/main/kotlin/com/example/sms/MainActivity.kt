package com.example.sms

import android.content.Intent
import android.content.IntentFilter
import android.database.ContentObserver
import android.os.Build
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.sharedpreferences.SharedPreferencesPlugin

class MainActivity : FlutterActivity() {
    private val TAG = "SMS_MAIN_ACTIVITY"
    private val SMS_CHANNEL = "com.example.sms/sms_receiver"
    private val SMS_LIFECYCLE_CHANNEL = "com.example.sms/sms_lifecycle"
    private var eventSink: EventChannel.EventSink? = null
    private var smsReceiver: SmsReceiver? = null
    private var smsContentObserver: ContentObserver? = null
    private var mmsContentObserver: ContentObserver? = null
    private var lastSentSmsId: Long = -1L
    private var lastSentSmsDate: Long = -1L
    private var lastSentMmsId: Long = -1L
    private var lastSentMmsDate: Long = -1L
    private val smsPollHandler = Handler(Looper.getMainLooper())
    private var smsPollRunnable: Runnable? = null
    private val SMS_POLL_INTERVAL_MS = 4000L

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        Log.d(TAG, "🚀 MainActivity: onCreate called")
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Manually register SharedPreferencesPlugin (workaround for GeneratedPluginRegistrant Java/Kotlin interop issue)
        flutterEngine.plugins.add(SharedPreferencesPlugin())
        
        Log.d(TAG, "🚀 MainActivity: configureFlutterEngine called")
        
        // Setup EventChannel for SMS receiving
        Log.d(TAG, "📡 Setting up EventChannel: $SMS_CHANNEL")
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    Log.d(TAG, "👂 EventChannel: onListen called")
                    Log.d(TAG, "👂 EventChannel: events = ${events != null}")
                    eventSink = events
                    SmsReceiver.eventSink = events
                    Log.d(TAG, "✅ EventChannel: eventSink set successfully")
                    Log.d(TAG, "✅ EventChannel: SmsReceiver.eventSink = ${SmsReceiver.eventSink != null}")
                    
                    // Send any SMS that arrived while app was in background (eventSink was null)
                    try {
                        val pending = SmsReceiver.getAndClearPendingSms()
                        if (pending.isNotEmpty()) {
                            Log.d(TAG, "📥 Sending ${pending.size} pending SMS to Flutter...")
                            for (sms in pending) {
                                events?.success(sms)
                            }
                            Log.d(TAG, "✅ Pending SMS sent to Flutter")
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Error sending pending SMS: ${e.message}", e)
                    }
                    
                    // Test if eventSink is working
                    try {
                        Log.d(TAG, "🧪 Testing eventSink with test message...")
                        events?.success(mapOf("test" to "EventChannel connected"))
                        Log.d(TAG, "✅ EventSink test message sent")
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ Error testing eventSink: ${e.message}", e)
                    }
                    
                    // ContentObserver fallback: when BroadcastReceiver doesn't get SMS (OEM/RCS),
                    // we detect new SMS from system SMS database and send to Flutter
                    registerSmsContentObserver(events)
                    // MMS/RCS ContentObserver: RCS messages use MMS provider, not SMS broadcast
                    registerMmsContentObserver(events)
                    // Polling fallback: some OEMs don't fire ContentObserver for new SMS/MMS – poll inbox every few seconds
                    startSmsPolling()
                    // Foreground service: app ko background mein bhi chalne do (recent se hataane ke baad bhi)
                    startSmsMonitorForegroundService()
                }

                override fun onCancel(arguments: Any?) {
                    Log.d(TAG, "❌ EventChannel: onCancel called")
                    stopSmsPolling()
                    // Do NOT stop foreground service here – keep process alive when app in background/swiped from recents.
                    // Service is stopped only on logout via MethodChannel.
                    unregisterSmsContentObserver()
                    unregisterMmsContentObserver()
                    eventSink = null
                    SmsReceiver.eventSink = null
                }
            }
        )

        // MethodChannel: Flutter can ask to stop foreground service (e.g. on logout)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_LIFECYCLE_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "stopSmsMonitorService") {
                stopSmsMonitorForegroundService()
                result.success(null)
            } else {
                result.notImplemented()
            }
        }

        // Register SMS BroadcastReceiver
        Log.d(TAG, "📨 Registering SMS BroadcastReceiver...")
        smsReceiver = SmsReceiver()
        val filter = IntentFilter(android.provider.Telephony.Sms.Intents.SMS_RECEIVED_ACTION)
        filter.priority = 1000
        registerReceiver(smsReceiver, filter)
        Log.d(TAG, "✅ SMS BroadcastReceiver registered successfully with priority 1000")
    }

    override fun onDestroy() {
        Log.d(TAG, "🛑 MainActivity: onDestroy called, unregistering receiver")
        stopSmsPolling()
        unregisterSmsContentObserver()
        unregisterMmsContentObserver()
        super.onDestroy()
        smsReceiver?.let {
            unregisterReceiver(it)
            Log.d(TAG, "✅ SMS BroadcastReceiver unregistered")
        }
    }
    
    /** Polling fallback when ContentObserver doesn't fire on some OEMs – check inbox every few seconds */
    private fun startSmsPolling() {
        stopSmsPolling()
        var runnableRef: Runnable? = null
        runnableRef = object : Runnable {
            override fun run() {
                val self = runnableRef!!
                Thread {
                    try {
                        val ctx = applicationContext
                        // Use content://sms/inbox – more reliable on some OEMs
                        // Try content://sms with type=1 (inbox) – some OEMs don't update content://sms/inbox
                        val cursor = ctx.contentResolver.query(
                            Telephony.Sms.CONTENT_URI,
                            arrayOf(Telephony.Sms._ID, Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
                            "type = ?",
                            arrayOf("1"),
                            "${Telephony.Sms.DATE} DESC"
                        )
                        if (cursor == null) {
                            Log.w(TAG, "📬 Polling: query returned null (check READ_SMS permission)")
                            scheduleNextPoll(self)
                            return@Thread
                        }
                        cursor.use {
                            if (!it.moveToFirst()) {
                                Log.d(TAG, "📬 Polling: inbox empty")
                                scheduleNextPoll(self)
                                return@Thread
                            }
                            val idCol = it.getColumnIndex(Telephony.Sms._ID)
                            val addrCol = it.getColumnIndex(Telephony.Sms.ADDRESS)
                            val bodyCol = it.getColumnIndex(Telephony.Sms.BODY)
                            val dateCol = it.getColumnIndex(Telephony.Sms.DATE)
                            if (idCol < 0 || addrCol < 0 || bodyCol < 0 || dateCol < 0) {
                                Log.w(TAG, "📬 Polling: column index -1")
                                scheduleNextPoll(self)
                                return@Thread
                            }
                            val id = it.getLong(idCol)
                            val date = it.getLong(dateCol)
                            val address = it.getString(addrCol) ?: ""
                            val body = it.getString(bodyCol) ?: ""
                            Log.d(TAG, "📬 Polling: latest id=$id date=$date lastSentDate=$lastSentSmsDate addr=${address.take(6)}...")
                            // Detect new SMS by date (OEM may not change id)
                            if (date > lastSentSmsDate) {
                                lastSentSmsId = id
                                lastSentSmsDate = date
                                val smsData = mapOf("senderNumber" to address, "smsText" to body)
                                Log.d(TAG, "📬 Polling: NEW SMS id=$id date=$date from $address, sending to Flutter")
                                runOnUiThread {
                                    try {
                                        SmsReceiver.eventSink?.success(smsData)
                                        Log.d(TAG, "📬 Polling: SMS sent to Flutter")
                                    } catch (e: Exception) {
                                        Log.e(TAG, "📬 Polling: Error sending: ${e.message}", e)
                                    }
                                }
                            }
                        }
                        // MMS/RCS polling: RCS messages use MMS provider (content://mms), not SMS broadcast
                        try {
                            val (mmsId, mmsDate) = getLatestMmsIdAndDate(ctx)
                            if (mmsId >= 0 && mmsDate > lastSentMmsDate) {
                                val mmsPair = getMmsSenderAndBody(ctx, mmsId)
                                if (mmsPair != null && (mmsPair.first.isNotEmpty() || mmsPair.second.isNotEmpty())) {
                                    lastSentMmsId = mmsId
                                    lastSentMmsDate = mmsDate
                                    val smsData = mapOf("senderNumber" to mmsPair.first, "smsText" to mmsPair.second)
                                    Log.d(TAG, "📬 Polling: NEW MMS/RCS id=$mmsId date=$mmsDate from ${mmsPair.first.take(6)}..., sending to Flutter")
                                    runOnUiThread {
                                        try {
                                            SmsReceiver.eventSink?.success(smsData)
                                            Log.d(TAG, "📬 Polling: MMS/RCS sent to Flutter")
                                        } catch (e: Exception) {
                                            Log.e(TAG, "📬 Polling: Error sending MMS: ${e.message}", e)
                                        }
                                    }
                                }
                            }
                        } catch (e: Exception) {
                            Log.e(TAG, "📬 MMS polling error: ${e.message}", e)
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "📬 Polling error: ${e.message}", e)
                    }
                    scheduleNextPoll(self)
                }.start()
            }
        }
        smsPollRunnable = runnableRef
        smsPollHandler.postDelayed(runnableRef!!, SMS_POLL_INTERVAL_MS)
        Log.d(TAG, "✅ SMS+MMS polling started (every ${SMS_POLL_INTERVAL_MS / 1000}s fallback for OEM/RCS)")
    }
    
    private fun scheduleNextPoll(runnable: Runnable) {
        runOnUiThread {
            if (smsPollRunnable == runnable) {
                smsPollHandler.postDelayed(runnable, SMS_POLL_INTERVAL_MS)
            }
        }
    }
    
    private fun stopSmsPolling() {
        smsPollRunnable?.let { smsPollHandler.removeCallbacks(it) }
        smsPollRunnable = null
        Log.d(TAG, "✅ SMS polling stopped")
    }
    
    /** Fallback when SMS_RECEIVED broadcast is not delivered (OEM/RCS). Watch SMS DB for new inserts. */
    private fun registerSmsContentObserver(events: EventChannel.EventSink?) {
        unregisterSmsContentObserver()
        val ctx = applicationContext
        val (id, date) = getLatestSmsIdAndDate(ctx)
        lastSentSmsId = id
        lastSentSmsDate = date
        Log.d(TAG, "📬 ContentObserver: lastSentSmsId = $lastSentSmsId lastSentSmsDate = $lastSentSmsDate (won't send older SMS)")
        smsContentObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean, uri: Uri?) {
                super.onChange(selfChange, uri)
                Log.d(TAG, "📬 ContentObserver: onChange called uri=$uri")
                Thread {
                    try {
                        // Small delay so new SMS insert is committed before we query (Xiaomi/Android 15)
                        Thread.sleep(400)
                        val cursor = ctx.contentResolver.query(
                            Telephony.Sms.CONTENT_URI,
                            arrayOf(Telephony.Sms._ID, Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
                            "type = ?",
                            arrayOf("1"),
                            "${Telephony.Sms.DATE} DESC"
                        ) ?: return@Thread
                        cursor.use {
                            if (it.moveToFirst()) {
                                val idCol = it.getColumnIndex(Telephony.Sms._ID)
                                val addrCol = it.getColumnIndex(Telephony.Sms.ADDRESS)
                                val bodyCol = it.getColumnIndex(Telephony.Sms.BODY)
                                if (idCol < 0 || addrCol < 0 || bodyCol < 0) return@use
                                val id = it.getLong(idCol)
                                if (id != lastSentSmsId) {
                                    val address = it.getString(addrCol) ?: ""
                                    val body = it.getString(bodyCol) ?: ""
                                    if (address.isNotEmpty() || body.isNotEmpty()) {
                                        lastSentSmsId = id
                                        val smsData = mapOf("senderNumber" to address, "smsText" to body)
                                        Log.d(TAG, "📬 ContentObserver: new SMS id=$id from $address, sending to Flutter")
                                        runOnUiThread {
                                            try {
                                                SmsReceiver.eventSink?.success(smsData)
                                                Log.d(TAG, "📬 ContentObserver: SMS sent to Flutter")
                                            } catch (e: Exception) {
                                                Log.e(TAG, "📬 ContentObserver: Error sending to Flutter: ${e.message}", e)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "📬 ContentObserver: Error: ${e.message}", e)
                    }
                }.start()
            }
        }
        ctx.contentResolver.registerContentObserver(Telephony.Sms.CONTENT_URI, true, smsContentObserver!!)
        Log.d(TAG, "✅ ContentObserver registered (SMS DB fallback for when broadcast not delivered)")
    }
    
    private fun unregisterSmsContentObserver() {
        smsContentObserver?.let { observer ->
            try {
                applicationContext.contentResolver.unregisterContentObserver(observer)
                Log.d(TAG, "✅ ContentObserver unregistered")
            } catch (e: Exception) {
                Log.e(TAG, "Error unregistering ContentObserver: ${e.message}", e)
            }
            smsContentObserver = null
        }
        lastSentSmsId = -1L
        lastSentSmsDate = -1L
    }
    
    private fun getLatestSmsIdAndDate(context: android.content.Context): Pair<Long, Long> {
        return try {
            val cursor = context.contentResolver.query(
                Telephony.Sms.CONTENT_URI,
                arrayOf(Telephony.Sms._ID, Telephony.Sms.DATE),
                "type = ?",
                arrayOf("1"),
                "${Telephony.Sms.DATE} DESC"
            ) ?: return Pair(-1L, -1L)
            cursor.use {
                if (!it.moveToFirst()) return Pair(-1L, -1L)
                val idCol = it.getColumnIndex(Telephony.Sms._ID)
                val dateCol = it.getColumnIndex(Telephony.Sms.DATE)
                if (idCol < 0 || dateCol < 0) return Pair(-1L, -1L)
                Pair(it.getLong(idCol), it.getLong(dateCol))
            }
        } catch (e: Exception) {
            Log.e(TAG, "getLatestSmsIdAndDate error: ${e.message}", e)
            Pair(-1L, -1L)
        }
    }
    
    /** Latest MMS inbox message id and date – for RCS/MMS polling (RCS uses MMS provider). */
    private fun getLatestMmsIdAndDate(context: android.content.Context): Pair<Long, Long> {
        return try {
            val uri = Telephony.Mms.CONTENT_URI
            val cursor = context.contentResolver.query(
                uri,
                arrayOf(Telephony.Mms._ID, Telephony.Mms.DATE),
                "${Telephony.Mms.MESSAGE_BOX} = ?",
                arrayOf(Telephony.Mms.MESSAGE_BOX_INBOX.toString()),
                "${Telephony.Mms.DATE} DESC"
            ) ?: return Pair(-1L, -1L)
            cursor.use {
                if (!it.moveToFirst()) return Pair(-1L, -1L)
                val idCol = it.getColumnIndex(Telephony.Mms._ID)
                val dateCol = it.getColumnIndex(Telephony.Mms.DATE)
                if (idCol < 0 || dateCol < 0) return Pair(-1L, -1L)
                Pair(it.getLong(idCol), it.getLong(dateCol))
            }
        } catch (e: Exception) {
            Log.e(TAG, "getLatestMmsIdAndDate error: ${e.message}", e)
            Pair(-1L, -1L)
        }
    }
    
    /** Get sender address and body for an MMS (and RCS) message. Address from addr table (type=FROM), body from retrieve_text or Part table. */
    private fun getMmsSenderAndBody(context: android.content.Context, mmsId: Long): Pair<String, String>? {
        return try {
            var address = ""
            var body = ""
            // Sender: content://mms/{id}/addr, type 137 = FROM
            val addrUri = Uri.parse("content://mms/$mmsId/addr")
            context.contentResolver.query(addrUri, null, "type = 137", null, null)?.use { c ->
                if (c.moveToFirst()) {
                    val col = c.getColumnIndex("address")
                    if (col >= 0) address = c.getString(col) ?: ""
                }
            }
            // Body: first try RETRIEVE_TEXT from MMS row
            val mmsUri = Uri.parse("content://mms/$mmsId")
            context.contentResolver.query(mmsUri, arrayOf("retrieve_text", "retrieve_text_charset"), null, null, null)?.use { c ->
                if (c.moveToFirst()) {
                    val col = c.getColumnIndex("retrieve_text")
                    if (col >= 0) body = c.getString(col) ?: ""
                }
            }
            // If no body, get from Part table (text/plain part) – column is msg_id per Telephony.Mms.Part
            if (body.isEmpty()) {
                val partUri = Uri.parse("content://mms/part")
                context.contentResolver.query(partUri, arrayOf("_id", "text", "content_type", "ct"), "msg_id = ?", arrayOf(mmsId.toString()), null)?.use { c ->
                    while (c.moveToNext() && body.isEmpty()) {
                        val ctCol = c.getColumnIndex("content_type")
                        val ctCol2 = c.getColumnIndex("ct")
                        val ct = (if (ctCol >= 0) c.getString(ctCol) else null) ?: (if (ctCol2 >= 0) c.getString(ctCol2) else "") ?: ""
                        if (ct.contains("text/plain", ignoreCase = true) || ct.contains("text/", ignoreCase = true)) {
                            val textCol = c.getColumnIndex("text")
                            if (textCol >= 0) body = c.getString(textCol) ?: ""
                        }
                    }
                }
            }
            // Some providers use different Part URI: content://mms/{id}/part
            if (body.isEmpty()) {
                val partUri = Uri.parse("content://mms/$mmsId/part")
                context.contentResolver.query(partUri, arrayOf("text", "ct"), null, null, null)?.use { c ->
                    if (c.moveToFirst()) {
                        val textCol = c.getColumnIndex("text")
                        val ctCol = c.getColumnIndex("ct")
                        if (textCol >= 0) body = c.getString(textCol) ?: ""
                        if (body.isEmpty() && c.moveToFirst()) {
                            val ct = if (ctCol >= 0) c.getString(ctCol) else ""
                            if (ct.contains("text", ignoreCase = true) && textCol >= 0) body = c.getString(textCol) ?: ""
                        }
                    }
                }
            }
            Pair(address, body)
        } catch (e: Exception) {
            Log.e(TAG, "getMmsSenderAndBody error: ${e.message}", e)
            null
        }
    }
    
    /** MMS/RCS ContentObserver: when new MMS (or RCS) arrives, it goes to content://mms – we detect and send to Flutter. */
    private fun registerMmsContentObserver(events: EventChannel.EventSink?) {
        unregisterMmsContentObserver()
        val ctx = applicationContext
        val (id, date) = getLatestMmsIdAndDate(ctx)
        lastSentMmsId = id
        lastSentMmsDate = date
        Log.d(TAG, "📬 MMS ContentObserver: lastSentMmsId = $lastSentMmsId lastSentMmsDate = $lastSentMmsDate (won't send older MMS/RCS)")
        mmsContentObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean, uri: Uri?) {
                super.onChange(selfChange, uri)
                Log.d(TAG, "📬 MMS ContentObserver: onChange called uri=$uri")
                Thread {
                    try {
                        Thread.sleep(400)
                        val (mmsId, mmsDate) = getLatestMmsIdAndDate(ctx)
                        if (mmsId >= 0 && mmsId != lastSentMmsId && mmsDate >= lastSentMmsDate) {
                            val mmsPair = getMmsSenderAndBody(ctx, mmsId)
                            if (mmsPair != null && (mmsPair.first.isNotEmpty() || mmsPair.second.isNotEmpty())) {
                                lastSentMmsId = mmsId
                                lastSentMmsDate = mmsDate
                                val smsData = mapOf("senderNumber" to mmsPair.first, "smsText" to mmsPair.second)
                                Log.d(TAG, "📬 MMS ContentObserver: new MMS/RCS id=$mmsId from ${mmsPair.first.take(6)}..., sending to Flutter")
                                runOnUiThread {
                                    try {
                                        SmsReceiver.eventSink?.success(smsData)
                                        Log.d(TAG, "📬 MMS ContentObserver: MMS/RCS sent to Flutter")
                                    } catch (e: Exception) {
                                        Log.e(TAG, "📬 MMS ContentObserver: Error: ${e.message}", e)
                                    }
                                }
                            }
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "📬 MMS ContentObserver: Error: ${e.message}", e)
                    }
                }.start()
            }
        }
        ctx.contentResolver.registerContentObserver(Telephony.Mms.CONTENT_URI, true, mmsContentObserver!!)
        Log.d(TAG, "✅ MMS ContentObserver registered (RCS/MMS fallback – RCS uses MMS provider)")
    }
    
    private fun unregisterMmsContentObserver() {
        mmsContentObserver?.let { observer ->
            try {
                applicationContext.contentResolver.unregisterContentObserver(observer)
                Log.d(TAG, "✅ MMS ContentObserver unregistered")
            } catch (e: Exception) {
                Log.e(TAG, "Error unregistering MMS ContentObserver: ${e.message}", e)
            }
            mmsContentObserver = null
        }
        lastSentMmsId = -1L
        lastSentMmsDate = -1L
    }

    /** Start foreground service so app process stays alive when user removes app from recents */
    private fun startSmsMonitorForegroundService() {
        try {
            val intent = Intent(this, SmsMonitorForegroundService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            Log.d(TAG, "✅ SmsMonitorForegroundService started - app will run in background")
        } catch (e: Exception) {
            Log.e(TAG, "Error starting SmsMonitorForegroundService: ${e.message}", e)
        }
    }

    private fun stopSmsMonitorForegroundService() {
        try {
            stopService(Intent(this, SmsMonitorForegroundService::class.java))
            Log.d(TAG, "✅ SmsMonitorForegroundService stopped")
        } catch (e: Exception) {
            Log.e(TAG, "Error stopping SmsMonitorForegroundService: ${e.message}", e)
        }
    }
}
