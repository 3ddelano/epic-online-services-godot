package com.godot.game;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;

import android.app.Activity;
import android.view.View;

import com.epicgames.mobile.eossdk.EOSSDK;

public class EOSGAndroidPlugin extends GodotPlugin {
    static {
        System.loadLibrary("EOSSDK");
    }

    public EOSGAndroidPlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "EOSG";
    }

    @Override
    public View onMainCreate(Activity activity) {
        EOSSDK.init(activity);
        return null;
    }
}
