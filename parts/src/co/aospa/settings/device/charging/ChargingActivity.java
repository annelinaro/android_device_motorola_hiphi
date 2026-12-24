package co.aospa.settings.device.charging;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.Toast;

import co.aospa.settings.device.R;

public class ChargingActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_charging);
        setFinishOnTouchOutside(true);
        int last = ChargingControl.lastChoice(this);
        View fast = findViewById(R.id.charging_fast);
        View optimized = findViewById(R.id.charging_optimized);
        fast.setSelected(last == ChargingControl.POWER_FAST_MW);
        optimized.setSelected(last == ChargingControl.POWER_OPTIMIZED_MW);
        fast.setOnClickListener(v -> select(ChargingControl.POWER_FAST_MW));
        optimized.setOnClickListener(v -> select(ChargingControl.POWER_OPTIMIZED_MW));
    }

    private void select(int powerMw) {
        boolean ok = ChargingControl.apply(this, powerMw);
        Toast.makeText(this,
                ok ? R.string.charging_applied : R.string.charging_failed,
                Toast.LENGTH_SHORT).show();
        finish();
    }
}
