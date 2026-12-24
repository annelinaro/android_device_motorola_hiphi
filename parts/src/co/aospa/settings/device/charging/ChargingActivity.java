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
        String last = ChargingControl.lastMode(this);
        View fast = findViewById(R.id.charging_fast);
        View optimized = findViewById(R.id.charging_optimized);
        View extreme = findViewById(R.id.charging_extreme);
        fast.setSelected(ChargingControl.MODE_FAST.equals(last));
        optimized.setSelected(ChargingControl.MODE_OPTIMIZED.equals(last));
        extreme.setSelected(ChargingControl.MODE_EXTREME.equals(last));
        fast.setOnClickListener(v -> select(ChargingControl.MODE_FAST));
        optimized.setOnClickListener(v -> select(ChargingControl.MODE_OPTIMIZED));
        extreme.setOnClickListener(v -> select(ChargingControl.MODE_EXTREME));
    }

    private void select(String mode) {
        boolean ok = ChargingControl.apply(this, mode);
        Toast.makeText(this,
                ok ? R.string.charging_applied : R.string.charging_failed,
                Toast.LENGTH_SHORT).show();
        finish();
    }
}
