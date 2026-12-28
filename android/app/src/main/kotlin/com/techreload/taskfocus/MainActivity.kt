package com.techreload.taskfocus

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        FocusGuardChannel(this).register(flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onDestroy() {
        // The app was closed: nothing can stop the blocker or Do Not Disturb any more, so they end here.
        if (isFinishing) {
            BlockerService.stop(this)
            DoNotDisturb.set(this, false)
        }
        super.onDestroy()
    }
}
