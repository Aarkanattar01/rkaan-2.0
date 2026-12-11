
package com.example.rkaan_two

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.os.SystemClock
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import java.util.regex.Pattern

class RapidoAccessibilityService : AccessibilityService() {

    private val targetPackage = "com.rapido.rider"

    private val farePattern = Pattern.compile(
        "(?:₹|Rs\\.?|INR)\\s*([0-9]+(?:\\.[0-9]{1,2})?)",
        Pattern.CASE_INSENSITIVE
    )

    private var lastOfferKey = ""
    private var lastSentTime = 0L

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        if (event.packageName?.toString() != targetPackage) return

        val root = rootInActiveWindow ?: return
        val collectedText = StringBuilder()

        collectVisibleText(root, collectedText)

        val screenText = collectedText.toString().trim()
        if (screenText.isEmpty()) return

        val matcher = farePattern.matcher(screenText)
        if (!matcher.find()) return

        val fare = matcher.group(1)?.toDoubleOrNull() ?: return
        if (fare <= 0) return

        val offerKey = "$fare|$screenText"
        val now = SystemClock.elapsedRealtime()

        if (offerKey == lastOfferKey && now - lastSentTime < 5000) {
            return
        }

        lastOfferKey = offerKey
        lastSentTime = now

        val intent = Intent("com.example.rkaan_two.RIDE_DETECTED")
        intent.setPackage(packageName)
        intent.putExtra("fare", fare)
        intent.putExtra("screenText", screenText)

        sendBroadcast(intent)
    }

    private fun collectVisibleText(
        node: AccessibilityNodeInfo?,
        output: StringBuilder
    ) {
        if (node == null) return

        node.text?.toString()?.let {
            if (it.isNotBlank()) output.append(it).append(" ")
        }

        node.contentDescription?.toString()?.let {
            if (it.isNotBlank()) output.append(it).append(" ")
        }

        for (i in 0 until node.childCount) {
            collectVisibleText(node.getChild(i), output)
        }
    }

    override fun onInterrupt() {
        // Accessibility service interrupted.
    }
}
