package co.aospa.settings.device.charging;

import android.content.Context;
import android.content.SharedPreferences;

import java.io.FileWriter;
import java.io.IOException;

final class ChargingControl {
    static final int POWER_FAST_MW = 68000;
    static final int POWER_OPTIMIZED_MW = 30000;
    private static final String PD_PMAX_NODE =
            "/sys/devices/platform/soc/soc:mmi,charger/pd_pmax";
    private static final String PREFS = "charging";
    private static final String KEY_LAST_CHOICE = "last_choice_mw";

    private ChargingControl() {
    }

    static boolean apply(Context context, int powerMw) {
        try (FileWriter writer = new FileWriter(PD_PMAX_NODE)) {
            writer.write(Integer.toString(powerMw));
        } catch (IOException e) {
            return false;
        }
        prefs(context).edit().putInt(KEY_LAST_CHOICE, powerMw).apply();
        return true;
    }

    static int lastChoice(Context context) {
        return prefs(context).getInt(KEY_LAST_CHOICE, POWER_FAST_MW);
    }

    private static SharedPreferences prefs(Context context) {
        return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }
}
