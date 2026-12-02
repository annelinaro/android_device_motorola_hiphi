/*
 * SPDX-FileCopyrightText: 2026 PenguinOS tundra
 * SPDX-License-Identifier: Apache-2.0
 */

package org.penguin.tester;

import android.content.Context;
import android.os.SystemClock;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.FileWriter;
import java.util.Locale;
import java.util.function.Consumer;

/** 3-minute all-core load: CPU temperature / frequency cap curve, then 1 minute cool-down. */
public final class Stress {
    static final int LOAD_S = 180, COOL_S = 60, STEP_S = 5;
    static volatile boolean sRunning;

    static void run(Context ctx, Consumer<String> progress) {
        if (sRunning) return;
        sRunning = true;
        File out = new File(Sampler.dir(ctx), "stress.txt");
        int cores = Runtime.getRuntime().availableProcessors();
        long end = SystemClock.elapsedRealtime() + LOAD_S * 1000L;
        Thread[] t = new Thread[cores];
        for (int k = 0; k < cores; k++) {
            t[k] = new Thread(() -> {
                double x = 1;
                while (SystemClock.elapsedRealtime() < end) x = Math.sqrt(x + 1.000001) * 1.0000001;
            });
            t[k].start();
        }
        double peak = 0, endTemp = 0;
        int minCap = Integer.MAX_VALUE, fullCap = 0;
        try (FileWriter w = new FileWriter(out)) {
            w.write("# " + Sampler.now() + " " + cores + " threads " + LOAD_S + " s load + " + COOL_S + " s cool-down\n");
            w.write("t_s,phase,cpu_temp_c,batt_temp_c,thermal_status,cpu4_mhz,cpu7_mhz,cpu4_cap_mhz,cpu7_cap_mhz\n");
            for (int s = 0; s <= LOAD_S + COOL_S; s += STEP_S) {
                String[] r = Sampler.row(ctx, "").split(",", -1);
                double cpu = Reports.d(r[11]);
                int cap = Reports.i(r[18]);
                if (s <= LOAD_S) {
                    peak = Math.max(peak, cpu);
                    if (cap > 0) minCap = Math.min(minCap, cap);
                    fullCap = Math.max(fullCap, cap);
                }
                endTemp = cpu;
                w.write(s + "," + (s <= LOAD_S ? "load" : "cool") + "," + r[11] + "," + r[9] + "," + r[10]
                        + "," + r[15] + "," + r[16] + "," + r[17] + "," + r[18] + "\n");
                w.flush();
                progress.accept(String.format(Locale.ROOT, "%s %d/%d s  CPU %.1f C  prime cap %s MHz",
                        s <= LOAD_S ? "Load" : "Cooling", s, LOAD_S + COOL_S, cpu, r[18]));
                SystemClock.sleep(STEP_S * 1000L);
            }
            String res = String.format(Locale.ROOT,
                    "peak CPU %.1f C, prime cap %d -> %d MHz, %.1f C after cool-down", peak, fullCap,
                    minCap == Integer.MAX_VALUE ? 0 : minCap, endTemp);
            w.write("# result: " + res + "\n");
        } catch (Exception e) {
            progress.accept("stress failed: " + e);
        } finally {
            sRunning = false;
        }
    }

    static String lastResult(Context ctx) {
        try (BufferedReader r = new BufferedReader(new FileReader(new File(Sampler.dir(ctx), "stress.txt")))) {
            String l, last = "";
            while ((l = r.readLine()) != null) if (l.startsWith("# result: ")) last = l.substring(10);
            return last.isEmpty() ? "not finished" : last;
        } catch (Exception e) {
            return "none";
        }
    }
}
