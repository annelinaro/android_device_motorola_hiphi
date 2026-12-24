package co.aospa.settings.device.charging;

import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;

import java.io.FileWriter;
import java.io.IOException;

final class ChargingControl {
    static final int POWER_FAST_MW = 68000;
    static final int POWER_OPTIMIZED_MW = 30000;
    static final String MODE_FAST = "fast";
    static final String MODE_OPTIMIZED = "optimized";
    static final String MODE_EXTREME = "extreme";
    private static final String PD_PMAX_NODE =
            "/sys/devices/platform/soc/soc:mmi,charger/pd_pmax";
    private static final String PREFS = "charging";
    private static final String KEY_LAST_MODE = "last_mode";

    private ChargingControl() {
    }

    static boolean apply(Context context, String mode) {
        int powerMw = MODE_OPTIMIZED.equals(mode) ? POWER_OPTIMIZED_MW : POWER_FAST_MW;
        if (!writePower(powerMw)) {
            return false;
        }
        prefs(context).edit().putString(KEY_LAST_MODE, mode).apply();
        Intent monitor = new Intent(context, ChargingMonitorService.class);
        if (MODE_EXTREME.equals(mode)) {
            context.startService(monitor);
        } else {
            context.stopService(monitor);
        }
        return true;
    }

    static boolean writePower(int powerMw) {
        try (FileWriter writer = new FileWriter(PD_PMAX_NODE)) {
            writer.write(Integer.toString(powerMw));
            return true;
        } catch (IOException e) {
            return false;
        }
    }

    static String lastMode(Context context) {
        return prefs(context).getString(KEY_LAST_MODE, MODE_FAST);
    }

    private static SharedPreferences prefs(Context context) {
        return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }
}
