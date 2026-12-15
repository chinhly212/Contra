package com.tieuhongtuyen.vtranslate.pro;

import android.app.Activity;
import android.os.Bundle;

/**
 * Legacy compatibility activity.
 *
 * The app no longer presents an account-link or unlock screen at startup.
 * Account linking and sign-in will be handled by the dedicated account flow.
 */
public final class ContraAccessActivity extends Activity {
    public static void maybeLaunch(Activity activity) {
        if (activity != null) {
            ContraProManager.refreshAsync(activity, null);
        }
    }

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        // Prevent old explicit intents from reopening the retired access screen.
        finish();
    }
}
