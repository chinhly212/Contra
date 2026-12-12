package com.tieuhongtuyen.vtranslate.pro;

import android.app.Activity;
import android.os.Bundle;
import android.content.Intent;
import android.graphics.Typeface;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

public final class ContraAccessActivity extends Activity {
    public static void maybeLaunch(Activity activity) {
        if (ContraProManager.isLinked(activity)) {
            ContraProManager.refreshAsync(activity, null);
        } else {
            activity.startActivity(new Intent(activity, ContraAccessActivity.class));
        }
    }

    private TextView status;
    private EditText token;
    private Button submit;

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        int pad = (int) (24 * getResources().getDisplayMetrics().density);
        root.setPadding(pad, pad, pad, pad);
        root.setBackgroundColor(0xFFF4F4F5);

        TextView title = new TextView(this);
        title.setText("Liên kết tài khoản ConTra");
        title.setTextSize(22);
        title.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        title.setTextColor(0xFF18181B);
        root.addView(title);

        TextView detail = new TextView(this);
        detail.setText("Nhập mã liên kết một lần do trang Admin tạo. Mã có thời hạn 30 phút. Bạn vẫn có thể bỏ qua để tiếp tục dùng các tính năng miễn phí.");
        detail.setTextSize(14);
        detail.setTextColor(0xFF52525B);
        LinearLayout.LayoutParams dp = new LinearLayout.LayoutParams(-1, -2);
        dp.topMargin = pad / 2;
        root.addView(detail, dp);

        token = new EditText(this);
        token.setSingleLine(true);
        token.setHint("Mã liên kết");
        LinearLayout.LayoutParams tp = new LinearLayout.LayoutParams(-1, -2);
        tp.topMargin = pad;
        root.addView(token, tp);

        status = new TextView(this);
        status.setText("Kết nối bảo mật với Supabase sẽ được tạo tự động.");
        status.setTextSize(13);
        status.setTextColor(0xFF52525B);
        LinearLayout.LayoutParams sp = new LinearLayout.LayoutParams(-1, -2);
        sp.topMargin = pad / 2;
        root.addView(status, sp);

        submit = new Button(this);
        submit.setText("Liên kết và kiểm tra quyền");
        LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(-1, -2);
        bp.topMargin = pad;
        root.addView(submit, bp);
        submit.setOnClickListener(v -> submitToken());

        Button skip = new Button(this);
        skip.setText("Bỏ qua, dùng bản miễn phí");
        root.addView(skip);
        skip.setOnClickListener(v -> finish());

        setContentView(root);
    }

    private void submitToken() {
        String value = token.getText().toString().trim();
        if (value.isEmpty()) {
            status.setText("Bạn chưa nhập mã liên kết.");
            return;
        }
        submit.setEnabled(false);
        status.setText("Đang tạo phiên bảo mật và xác minh mã...");
        ContraProManager.linkAsync(this, value, (success, message) -> runOnUiThread(() -> {
            status.setText(message);
            submit.setEnabled(true);
            if (success) finish();
        }));
    }
}
