package com.cylexample

import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.widget.ImageView
import com.facebook.react.ReactActivity
import com.facebook.react.ReactActivityDelegate
import com.facebook.react.defaults.DefaultNewArchitectureEntryPoint.fabricEnabled
import com.facebook.react.defaults.DefaultReactActivityDelegate

class MainActivity : ReactActivity() {

  /**
   * Returns the name of the main component registered from JavaScript. This is used to schedule
   * rendering of the component.
   */
  override fun getMainComponentName(): String = "CYLExample"

  override fun onCreate(savedInstanceState: Bundle?) {
    setTheme(R.style.AppTheme)
    super.onCreate(savedInstanceState)
    // A cold start only: a recreated activity shows its page at once.
    if (savedInstanceState == null) cylShowLaunchImage()
  }

  /**
   * The launch image over the whole window, scaled to fill it and centered, for a short time. A theme cannot draw it so:
   * a window background cannot crop-scale a bitmap, and Android 12+ draws only an icon on a color.
   */
  private fun cylShowLaunchImage() {
    val image = ImageView(this)
    image.setImageResource(R.drawable.cyl_launch_image)
    image.scaleType = ImageView.ScaleType.CENTER_CROP
    image.importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
    // Touches must not reach the page under the image.
    image.isClickable = true
    val decor = window.decorView as ViewGroup
    decor.addView(image, ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT))
    // The second starts when the image is about to be drawn: a delay counted from onCreate can end before it is seen.
    image.viewTreeObserver.addOnPreDrawListener(object : ViewTreeObserver.OnPreDrawListener {
      override fun onPreDraw(): Boolean {
        image.viewTreeObserver.removeOnPreDrawListener(this)
        image.postDelayed({ decor.removeView(image) }, 1000L)
        return true
      }
    })
  }

  /**
   * Returns the instance of the [ReactActivityDelegate]. We use [DefaultReactActivityDelegate]
   * which allows you to enable New Architecture with a single boolean flags [fabricEnabled]
   */
  override fun createReactActivityDelegate(): ReactActivityDelegate =
      DefaultReactActivityDelegate(this, mainComponentName, fabricEnabled)
}
