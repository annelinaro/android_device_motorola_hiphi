package co.aospa.settings.device.charging;

import android.app.Service;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.BatteryManager;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;

public class ChargingMonitorService extends Service {
    private static final long CHECK_INTERVAL_MS = 5000;
    private final Handler handler = new Handler(Looper.getMainLooper());
    private int currentPowerMw = ChargingControl.POWER_FAST_MW;
    private final Runnable check = new Runnable() {
        @Override
        public void run() {
            if (!checkBattery()) {
                stopSelf();
                return;
            }
            handler.postDelayed(this, CHECK_INTERVAL_MS);
        }
    };
    private final BroadcastReceiver disconnectReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            stopSelf();
        }
    };

    @Override
    public void onCreate() {
        super.onCreate();
        registerReceiver(disconnectReceiver,
                new IntentFilter(Intent.ACTION_POWER_DISCONNECTED));
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        handler.removeCallbacks(check);
        handler.post(check);
        return START_STICKY;
    }

    @Override
    public void onDestroy() {
        handler.removeCallbacks(check);
        unregisterReceiver(disconnectReceiver);
        super.onDestroy();
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    private boolean checkBattery() {
        Intent battery = registerReceiver(null,
                new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
        if (battery == null
                || battery.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) == 0) {
            return false;
        }
        int temperature = battery.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 0);
        int targetPowerMw = currentPowerMw;
        if (temperature >= 650) {
            targetPowerMw = 18000;
        } else if (temperature >= 620) {
            targetPowerMw = 30000;
        } else if (temperature >= 600) {
            targetPowerMw = 45000;
        } else if (temperature < 550) {
            targetPowerMw = ChargingControl.POWER_FAST_MW;
        }
        if (targetPowerMw != currentPowerMw
                && ChargingControl.writePower(targetPowerMw)) {
            currentPowerMw = targetPowerMw;
        }
        return true;
    }
}
