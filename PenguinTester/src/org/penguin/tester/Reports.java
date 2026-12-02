/*
 * SPDX-FileCopyrightText: 2026 PenguinOS tundra
 * SPDX-License-Identifier: Apache-2.0
 */

package org.penguin.tester;

import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.os.IBinder;
import android.os.ServiceManager;
import android.os.SystemProperties;
import android.provider.MediaStore;
import android.util.Log;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.FileReader;
import java.io.InputStream;
import java.io.OutputStream;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

/** Builds the report zip (Downloads/PenguinTester) and the on-screen summary. */
public final class Reports {
    private static final String TAG = Sampler.TAG;
    private static final String[][] DUMPS = {
        {"batterystats", ""}, {"batterystats", "--checkin"}, {"thermalservice", ""}, {"power", ""},
        {"cpuinfo", ""}, {"meminfo", "-s"}, {"procstats", "--hours 72"}, {"deviceidle", ""},
        {"display", ""}, {"SurfaceFlinger", "--timestats -dump"}, {"alarm", ""}, {"activity", "exit-info"},
    };

    /** dumpsys equivalent through the binder; out == null discards. */
    static void dump(String service, String[] args, File out) {
        try {
            IBinder b = ServiceManager.getService(service);
            if (b == null) return;
            File f = out != null ? out : File.createTempFile("d", null);
            try (FileOutputStream o = new FileOutputStream(f)) {
                b.dump(o.getFD(), args);
            }
            if (out == null) f.delete();
        } catch (Throwable e) {
            Log.w(TAG, "dump " + service, e);
        }
    }

    static void exec(File out, String... cmd) {
        try {
            Process p = new ProcessBuilder(cmd).redirectErrorStream(true).redirectOutput(out).start();
            p.waitFor();
        } catch (Throwable e) {
            Log.w(TAG, "exec " + cmd[0], e);
        }
    }

    /** Returns the content Uri of the zip in Downloads/PenguinTester. */
    static Uri export(Context ctx) throws Exception {
        File work = new File(ctx.createDeviceProtectedStorageContext().getCacheDir(), "report");
        if (work.exists()) for (File f : work.listFiles()) f.delete();
        work.mkdirs();
        for (String[] d : DUMPS) {
            String name = ("dumpsys_" + d[0] + "_" + d[1]).replaceAll("[^A-Za-z0-9_]+", "_") + ".txt";
            dump(d[0], d[1].isEmpty() ? new String[0] : d[1].split(" "), new File(work, name));
        }
        exec(new File(work, "logcat_crash.txt"), "logcat", "-d", "-b", "crash");
        exec(new File(work, "logcat_events.txt"), "logcat", "-d", "-b", "events");
        exec(new File(work, "logcat_main_errors.txt"), "logcat", "-d", "-b", "main,system", "*:E");
        exec(new File(work, "kernel_wakeups.txt"), "cat", "/sys/power/suspend_stats/success",
                "/sys/power/suspend_stats/fail", "/sys/power/suspend_stats/last_failed_dev");
        try (FileOutputStream o = new FileOutputStream(new File(work, "summary.txt"))) {
            o.write((header() + summary(ctx)).getBytes());
        }

        String name = "PenguinTester-" + Build.DEVICE + "-"
                + new SimpleDateFormat("yyyyMMdd-HHmm", Locale.ROOT).format(new Date()) + ".zip";
        ContentValues v = new ContentValues();
        v.put(MediaStore.Downloads.DISPLAY_NAME, name);
        v.put(MediaStore.Downloads.MIME_TYPE, "application/zip");
        v.put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/PenguinTester");
        ContentResolver cr = ctx.getContentResolver();
        Uri uri = cr.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, v);
        try (OutputStream os = cr.openOutputStream(uri); ZipOutputStream z = new ZipOutputStream(os)) {
            File[] session = Sampler.dir(ctx).listFiles();
            if (session != null) for (File f : session) add(z, "session/" + f.getName(), f);
            for (File f : work.listFiles()) add(z, f.getName(), f);
        }
        return uri;
    }

    private static void add(ZipOutputStream z, String name, File f) throws Exception {
        z.putNextEntry(new ZipEntry(name));
        try (InputStream in = new FileInputStream(f)) {
            in.transferTo(z);
        }
        z.closeEntry();
    }

    static String header() {
        return "PenguinTester report " + Sampler.now() + "\n"
                + Build.FINGERPRINT + "\n" + SystemProperties.get("ro.build.date") + " | kernel "
                + System.getProperty("os.version") + " | selinux " + (SystemProperties.get("ro.boot.selinux", "enforcing")) + "\n\n";
    }

    /** Drain per screen state, heat, throttling, top apps. */
    static String summary(Context ctx) {
        List<String[]> rows = new ArrayList<>();
        try (BufferedReader r = new BufferedReader(new FileReader(new File(Sampler.dir(ctx), "samples.csv")))) {
            String l = r.readLine();
            while ((l = r.readLine()) != null) rows.add(l.split(",", -1));
        } catch (Exception e) {
            return "no samples yet\n";
        }
        if (rows.size() < 2) return "collecting... (" + rows.size() + " samples)\n";
        double[] hours = new double[2], drop = new double[2], ma = new double[2];
        int[] n = new int[2];
        double cpuMax = 0, gpuMax = 0, skinMax = 0, battMax = 0;
        int throttled = 0, capRows = 0, maxThermal = 0, capFull = 0;
        Map<String, Integer> fg = new HashMap<>();
        for (String[] a : rows) capFull = Math.max(capFull, i(a[18]));
        for (int k = 0; k + 1 < rows.size(); k++) {
            String[] a = rows.get(k), b = rows.get(k + 1);
            double dt = (l(b[0]) - l(a[0])) / 3600.0;
            if (dt <= 0 || dt > 0.5) continue;
            boolean discharging = "0".equals(a[6]);
            int s = "1".equals(a[3]) ? 1 : 0;
            if (discharging) {
                hours[s] += dt;
                drop[s] += Math.max(0, i(a[4]) - i(b[4]));
                ma[s] += Math.abs(l(a[7]));
                n[s]++;
            }
            if (s == 1 && !a[19].isEmpty()) fg.merge(a[19], 1, Integer::sum);
        }
        for (String[] a : rows) {
            cpuMax = Math.max(cpuMax, d(a[11]));
            gpuMax = Math.max(gpuMax, d(a[12]));
            skinMax = Math.max(skinMax, d(a[13]));
            battMax = Math.max(battMax, d(a[9]));
            maxThermal = Math.max(maxThermal, i(a[10]));
            if (!a[18].isEmpty()) {
                capRows++;
                if (i(a[18]) < capFull) throttled++;
            }
        }
        double span = (l(rows.get(rows.size() - 1)[0]) - l(rows.get(0)[0])) / 3600.0;
        StringBuilder sb = new StringBuilder();
        sb.append(String.format(Locale.ROOT, "Logged %.1f h (%d samples)\n\n", span, rows.size()));
        String[] label = {"Screen off", "Screen on"};
        for (int s = 1; s >= 0; s--) {
            if (hours[s] < 0.02) continue;
            double rate = drop[s] / hours[s];
            sb.append(String.format(Locale.ROOT, "%s: %.1f h, %.0f%% used, %.2f%%/h, avg %.0f mA%s\n", label[s],
                    hours[s], drop[s], rate, n[s] > 0 ? ma[s] / n[s] : 0,
                    rate > 0 ? String.format(Locale.ROOT, " (~%.0f h per full charge)", 100 / rate) : ""));
        }
        sb.append(String.format(Locale.ROOT, "\nPeak temps: CPU %.1f C, GPU %.1f C, skin %.1f C, battery %.1f C\n",
                cpuMax, gpuMax, skinMax, battMax));
        sb.append(String.format(Locale.ROOT, "Prime core throttled in %.1f%% of samples, worst thermal status %d/6\n",
                capRows > 0 ? 100.0 * throttled / capRows : 0, maxThermal));
        if (!fg.isEmpty()) {
            sb.append("\nMost used apps (screen-on minutes):\n");
            fg.entrySet().stream().sorted((x, y) -> y.getValue() - x.getValue()).limit(6)
                    .forEach(e -> sb.append("  ").append(e.getKey()).append(": ").append(e.getValue()).append("\n"));
        }
        File stress = new File(Sampler.dir(ctx), "stress.txt");
        if (stress.exists()) sb.append("\nLast stress test: ").append(Stress.lastResult(ctx)).append("\n");
        return sb.toString();
    }

    static long l(String s) {
        try { return Long.parseLong(s.trim()); } catch (Exception e) { return 0; }
    }

    static int i(String s) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return 0; }
    }

    static double d(String s) {
        try { return Double.parseDouble(s.trim()); } catch (Exception e) { return 0; }
    }
}
