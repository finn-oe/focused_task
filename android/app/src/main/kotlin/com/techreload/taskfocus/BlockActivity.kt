package com.techreload.taskfocus

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.window.OnBackInvokedDispatcher

/** Covers a blocked app: says why, and leads home or back to Focused Task. Colours come from the system theme. */
class BlockActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val padding = (24 * resources.displayMetrics.density).toInt()

        val message = TextView(this).apply {
            text = intent.getStringExtra(EXTRA_MESSAGE)
            textSize = 22f
            gravity = Gravity.CENTER
        }
        val back = Button(this).apply {
            text = intent.getStringExtra(EXTRA_BACK)
            setOnClickListener { openApp() }
        }
        val close = Button(this).apply {
            text = intent.getStringExtra(EXTRA_CLOSE)
            setOnClickListener { goHome() }
        }

        // The message scrolls if large text needs it; the buttons stay at the bottom.
        val scroll = ScrollView(this).apply {
            isFillViewport = true
            addView(FrameLayout(context).apply { addView(message, FrameLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT, Gravity.CENTER)) })
        }
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(padding, padding, padding, padding)
            addView(scroll, LinearLayout.LayoutParams(MATCH_PARENT, 0, 1f))
            addView(back, LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT))
            addView(close, LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT))
        }
        // Keeps clear of the system bars.
        setContentView(FrameLayout(this).apply {
            fitsSystemWindows = true
            addView(content, FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT))
        })

        // Back must not return to the blocked app.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            onBackInvokedDispatcher.registerOnBackInvokedCallback(OnBackInvokedDispatcher.PRIORITY_DEFAULT) { goHome() }
        }
    }

    @Deprecated("Used up to Android 12")
    override fun onBackPressed() = goHome()

    private fun goHome() {
        startActivity(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        finish()
    }

    private fun openApp() {
        packageManager.getLaunchIntentForPackage(packageName)?.let { startActivity(it) }
        finish()
    }

    companion object {
        const val EXTRA_MESSAGE = "message"
        const val EXTRA_CLOSE = "close"
        const val EXTRA_BACK = "back"
    }
}
