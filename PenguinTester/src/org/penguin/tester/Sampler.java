/*
 * SPDX-FileCopyrightText: 2026 PenguinOS tundra
 * SPDX-License-Identifier: Apache-2.0
 */

package org.penguin.tester;

import android.app.usage.UsageEvents;
import android.app.usage.UsageStatsManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.BatteryManager;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.HardwarePropertiesManager;
import android.os.PowerManager;
import android.os.SystemClock;
import android.util.Log;

import java.io.File;
import java.io.FileWriter;
import java.nio.file.Files;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/** Writes one CSV row per minute (only while the CPU is awake: it never holds a wakelock) plus events. */
public final class Sampler {
    static final String TAG = "PenguinTester";
    static final long INTERVAL_MS = 60_000;
    static final String HEADER = "epoch,time,uptime_s,screen_on,level,status,plugged,current_ma,voltage_mv,"
            + "batt_temp_c,thermal_status,cpu_temp_c,gpu_temp_c,skin_temp_c,cpu0_mhz,cpu4_mhz,cpu7_mhz,"
            + "cpu4_cap_mhz,cpu7_cap_mhz,foreground\n";

    private static Sampler sInstance;
    private final Context mCtx;
    private final Handler mHandler;
    private String mLastFg = "";
    private long mLastFgQuery;

    static synchronized Sampler get(Context ctx) {
        if (sInstance == null) sInstance = new Sampler(ctx.getApplicationContext());
        return sInstance;
    }

    private Sampler(Context ctx) {
        mCtx = ctx.createDeviceProtectedStorageContext();
        HandlerThread t = new HandlerThread("PenguinTesterSampler");
        t.start();
        mHandler = new Handler(t.getLooper());
    }

    static File dir(Context ctx) {
        File d = new File(ctx.createDeviceProtectedStorageContext().getFilesDir(), "session");
        d.mkdirs();
        return d;
    }

    void start() {
        File s = new File(dir(mCtx), "samples.csv");
        if (!s.exists()) {
            append("samples.csv", HEADER);
            append("events.csv", "epoch,time,event\n");
            append("session.txt", "start=" + System.currentTimeMillis() / 1000 + "\n");
        }
        event("logger_start");
        IntentFilter f = new IntentFilter();
        f.addAction(Intent.ACTION_SCREEN_ON);
        f.addAction(Intent.ACTION_SCREEN_OFF);
        f.addAction(Intent.ACTION_POWER_CONNECTED);
        f.addAction(Intent.ACTION_POWER_DISCONNECTED);
        f.addAction(Intent.ACTION_SHUTDOWN);
        mCtx.registerReceiver(new BroadcastReceiver() {
            @Override
            public void onReceive(Context c, Intent i) {
                String a = i.getAction();
                event(a.substring(a.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT));
                mHandler.post(Sampler.this::sampleNow);
            }
        }, f, null, mHandler);
        mHandler.post(mTick);
    }

    private final Runnable mTick = new Runnable() {
        @Override
        public void run() {
            sampleNow();
            mHandler.postDelayed(this, INTERVAL_MS);
        }
    };

    void event(String what) {
        append("events.csv", System.currentTimeMillis() / 1000 + "," + now() + "," + what + "\n");
    }

    void sampleNow() {
        try {
            append("samples.csv", row(mCtx, foreground()) + "\n");
        } catch (Throwable e) {
            Log.w(TAG, "sample failed", e);
        }
    }

    static String row(Context ctx, String fg) {
        Intent b = ctx.registerReceiver(null, new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
        BatteryManager bm = ctx.getSystemService(BatteryManager.class);
        PowerManager pm = ctx.getSystemService(PowerManager.class);
        int level = b == null ? -1 : b.getIntExtra(BatteryManager.EXTRA_LEVEL, -1);
        int status = b == null ? -1 : b.getIntExtra(BatteryManager.EXTRA_STATUS, -1);
        int plugged = b == null ? -1 : b.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1);
        int mv = b == null ? -1 : b.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1);
        float bt = b == null ? -1 : b.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -10) / 10f;
        long ua = bm.getLongProperty(BatteryManager.BATTERY_PROPERTY_CURRENT_NOW);
        return System.currentTimeMillis() / 1000 + "," + now() + "," + SystemClock.elapsedRealtime() / 1000
                + "," + (pm.isInteractive() ? 1 : 0) + "," + level + "," + status + "," + plugged
                + "," + (ua / 1000) + "," + mv + "," + bt + "," + pm.getCurrentThermalStatus()
                + "," + temp(ctx, HardwarePropertiesManager.DEVICE_TEMPERATURE_CPU)
                + "," + temp(ctx, HardwarePropertiesManager.DEVICE_TEMPERATURE_GPU)
                + "," + temp(ctx, HardwarePropertiesManager.DEVICE_TEMPERATURE_SKIN)
                + "," + khz("policy0/scaling_cur_freq") + "," + khz("policy4/scaling_cur_freq")
                + "," + khz("policy7/scaling_cur_freq") + "," + khz("policy4/scaling_max_freq")
                + "," + khz("policy7/scaling_max_freq") + "," + fg;
    }

    static String temp(Context ctx, int type) {
        try {
            float[] t = ctx.getSystemService(HardwarePropertiesManager.class).getDeviceTemperatures(
                    type, HardwarePropertiesManager.TEMPERATURE_CURRENT);
            float m = Float.NaN;
            for (float v : t) if (!Float.isNaN(v) && (Float.isNaN(m) || v > m)) m = v;
            return Float.isNaN(m) ? "" : String.format(Locale.ROOT, "%.1f", m);
        } catch (Throwable e) {
            return "";
        }
    }

    static String khz(String node) {
        try {
            String v = new String(Files.readAllBytes(
                    new File("/sys/devices/system/cpu/cpufreq/" + node).toPath())).trim();
            return String.valueOf(Long.parseLong(v) / 1000);
        } catch (Throwable e) {
            return "";
        }
    }

    private String foreground() {
        long t = System.currentTimeMillis();
        try {
            UsageStatsManager u = mCtx.getSystemService(UsageStatsManager.class);
            UsageEvents ev = u.queryEvents(mLastFgQuery == 0 ? t - 600_000 : mLastFgQuery, t);
            UsageEvents.Event e = new UsageEvents.Event();
            while (ev.hasNextEvent()) {
                ev.getNextEvent(e);
                if (e.getEventType() == UsageEvents.Event.ACTIVITY_RESUMED) mLastFg = e.getPackageName();
            }
        } catch (Throwable ignored) {
        }
        mLastFgQuery = t;
        return mLastFg;
    }

    static String now() {
        return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.ROOT).format(new Date());
    }

    synchronized void append(String name, String s) {
        try (FileWriter w = new FileWriter(new File(dir(mCtx), name), true)) {
            w.write(s);
        } catch (Exception e) {
            Log.w(TAG, "write " + name, e);
        }
    }

    /** New session: keep nothing from the previous one and reset the framework's battery history. */
    void reset() {
        mHandler.post(() -> {
            for (File f : dir(mCtx).listFiles()) f.delete();
            Reports.dump("batterystats", new String[] {"--reset"}, null);
            Reports.dump("procstats", new String[] {"--clear"}, null);
            append("samples.csv", HEADER);
            append("events.csv", "epoch,time,event\n");
            append("session.txt", "start=" + System.currentTimeMillis() / 1000 + "\n");
            event("new_session");
            sampleNow();
        });
    }

    Handler handler() {
        return mHandler;
    }
}
