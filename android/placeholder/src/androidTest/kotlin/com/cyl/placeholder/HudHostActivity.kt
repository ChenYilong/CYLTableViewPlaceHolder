package com.cyl.placeholder

import android.app.Activity
import android.os.Bundle
import android.widget.FrameLayout

/**
 * A bare activity that holds the HUD's container in the instrumented tests (src/androidTest); not part of the library.
 */
class HudHostActivity : Activity() {
    /** The container the HUD is added to. */
    lateinit var container: FrameLayout
        private set

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        container = FrameLayout(this)
        setContentView(container)
    }
}
