package com.cyl.refresh.r8check;

import android.app.Activity;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.util.Log;
import android.widget.ScrollView;

import com.cyl.placeholder.CYLPlaceholderResourceMonitor;
import com.cyl.placeholder.CYLPlaceholderView;
import com.cyl.refresh.CYLRefreshComponentKt;
import com.cyl.refresh.CYLRefreshDrawnFooter;
import com.cyl.refresh.CYLRefreshPhoenixHeader;
import com.cyl.refresh.layout.CYLRefreshLayout;

/** Keeps the refresh layout reachable, so R8 reads what it refers to, and runs what the libraries find by name. */
public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        CYLRefreshLayout layout = new CYLRefreshLayout(this);
        // The footer finds the header's Context constructor by name; nothing else here calls it.
        CYLRefreshComponentKt.setCyl_footer(layout, new CYLRefreshDrawnFooter(this, CYLRefreshPhoenixHeader.class));

        // The monitor finds the animation engine and the view's setter by name, and answers false when R8 renamed one.
        CYLPlaceholderResourceMonitor.setEnabled(true);
        boolean engineHook = CYLPlaceholderResourceMonitor.installEngineListener();
        boolean viewHook = CYLPlaceholderResourceMonitor.attach(new CYLPlaceholderView(this));
        String result = "engine hook " + engineHook + ", view hook " + viewHook;
        Log.i("CYLR8Check", result);

        ScrollView content = new ScrollView(this);
        content.addView(new CYLPlaceholderView(this, (Drawable) null, result));
        layout.setRefreshContent(content);
        setContentView(layout);
    }
}
