/*
 * SPDX-FileCopyrightText: 2026 PenguinOS tundra
 * SPDX-License-Identifier: Apache-2.0
 */

package org.penguin.tester;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

public class MainActivity extends Activity {
    private TextView mText;
    private Button mStress;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        int pad = (int) (16 * getResources().getDisplayMetrics().density);
        LinearLayout l = new LinearLayout(this);
        l.setOrientation(LinearLayout.VERTICAL);
        l.setPadding(pad, pad * 3, pad, pad);
        TextView intro = new TextView(this);
        intro.setText("Penguin Tester keeps a light log of battery, heat and performance while you use the "
                + "phone normally. Use it for 1-3 days, run the stress test once, then tap Export report "
                + "and send the zip. No personal data is collected.\n");
        l.addView(intro);
        mText = new TextView(this);
        mText.setTextIsSelectable(true);
        mText.setTypeface(android.graphics.Typeface.MONOSPACE);
        l.addView(mText);
        l.addView(button("Refresh", v -> refresh()));
        mStress = button("Stress test (4 min, phone gets warm)", v -> stress());
        l.addView(mStress);
        l.addView(button("Export report", v -> export()));
        l.addView(button("New session (clears the log)", v -> new AlertDialog.Builder(this)
                .setMessage("Start a new session? The current log is deleted (export it first).")
                .setPositiveButton("New session", (d, w) -> {
                    Sampler.get(this).reset();
                    mText.postDelayed(this::refresh, 1500);
                })
                .setNegativeButton(android.R.string.cancel, null).show()));
        ScrollView sv = new ScrollView(this);
        sv.addView(l);
        setContentView(sv);
    }

    private Button button(String label, android.view.View.OnClickListener c) {
        Button btn = new Button(this);
        btn.setText(label);
        btn.setOnClickListener(c);
        return btn;
    }

    @Override
    protected void onResume() {
        super.onResume();
        refresh();
    }

    private void refresh() {
        new Thread(() -> {
            String s = Reports.summary(this);
            runOnUiThread(() -> mText.setText(s));
        }).start();
    }

    private void stress() {
        if (Stress.sRunning) return;
        mStress.setEnabled(false);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        Sampler.get(this).event("stress_start");
        new Thread(() -> {
            Stress.run(this, p -> runOnUiThread(() -> mText.setText(p)));
            Sampler.get(this).event("stress_end");
            runOnUiThread(() -> {
                getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
                mStress.setEnabled(true);
                refresh();
            });
        }).start();
    }

    private void export() {
        mText.setText("Building report...");
        new Thread(() -> {
            try {
                Uri u = Reports.export(this);
                runOnUiThread(() -> {
                    mText.setText("Saved to Downloads/PenguinTester. Choose where to send it.");
                    Intent send = new Intent(Intent.ACTION_SEND).setType("application/zip")
                            .putExtra(Intent.EXTRA_STREAM, u)
                            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
                    startActivity(Intent.createChooser(send, "Send PenguinTester report"));
                });
            } catch (Exception e) {
                runOnUiThread(() -> mText.setText("Export failed: " + e));
            }
        }).start();
    }
}
