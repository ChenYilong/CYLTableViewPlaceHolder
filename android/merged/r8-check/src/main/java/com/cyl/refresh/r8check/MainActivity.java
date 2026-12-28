package com.cyl.refresh.r8check;

import android.app.Activity;
import android.os.Bundle;
import android.widget.ScrollView;

import com.cyl.refresh.layout.CYLRefreshLayout;

/** Keeps the refresh layout reachable, so R8 reads what it refers to. */
public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        CYLRefreshLayout layout = new CYLRefreshLayout(this);
        layout.setRefreshContent(new ScrollView(this));
        setContentView(layout);
    }
}
