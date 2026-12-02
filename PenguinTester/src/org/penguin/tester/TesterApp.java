/*
 * SPDX-FileCopyrightText: 2026 PenguinOS tundra
 * SPDX-License-Identifier: Apache-2.0
 */

package org.penguin.tester;

import android.app.Application;

/** Persistent system app: the logger starts with the phone. */
public class TesterApp extends Application {
    @Override
    public void onCreate() {
        super.onCreate();
        Sampler.get(this).start();
    }
}
