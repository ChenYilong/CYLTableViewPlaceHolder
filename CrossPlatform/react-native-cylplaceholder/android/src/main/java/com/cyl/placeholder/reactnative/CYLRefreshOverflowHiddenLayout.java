package com.cyl.placeholder.reactnative;

import android.content.Context;
import android.graphics.Rect;

import com.cyl.refresh.layout.CYLRefreshLayout;
import com.facebook.react.uimanager.ReactOverflowViewWithInset;

/**
 * A {@link CYLRefreshLayout} that tells React Native's hit testing nothing outside its bounds takes touches: the resting
 * header lies above the container, over the views the app put there, and would otherwise take their taps. Drawing is not
 * changed. Java, because React Native declares this interface in Java up to some versions and in Kotlin in later ones.
 */
public abstract class CYLRefreshOverflowHiddenLayout extends CYLRefreshLayout implements ReactOverflowViewWithInset {
    protected CYLRefreshOverflowHiddenLayout(Context context) {
        super(context);
    }

    @Override
    public String getOverflow() {
        return "hidden";
    }

    @Override
    public Rect getOverflowInset() {
        return new Rect();
    }

    @Override
    public void setOverflowInset(int left, int top, int right, int bottom) {
    }
}
