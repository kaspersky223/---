D=app/src/main/java/com/example/calnotes
cat > $D/TimeDialog.java <<'EOF'
package com.example.calnotes;
import android.app.Dialog;
import android.content.Context;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.GradientDrawable;
import android.text.InputFilter;
import android.text.InputType;
import android.view.Gravity;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.Locale;
public class TimeDialog {
    public interface OnPick { void picked(int h, int m); }
    static final int MATCH = ViewGroup.LayoutParams.MATCH_PARENT;
    static final int WRAP = ViewGroup.LayoutParams.WRAP_CONTENT;
    static int dp(Context c, int v) {
        return Math.round(v * c.getResources().getDisplayMetrics().density);
    }
    static String two(int v) {
        return String.format(Locale.getDefault(), "%02d", v);
    }
    static TextView tv(Context c, int sp, int color, boolean bold) {
        TextView t = new TextView(c);
        t.setTextSize(sp);
        t.setTextColor(color);
        if (bold) t.setTypeface(null, Typeface.BOLD);
        return t;
    }
    static int parse(String s, int max) {
        try {
            int v = Integer.parseInt(s.trim());
            return Math.max(0, Math.min(max, v));
        } catch (Exception e) {
            return 0;
        }
    }
    static EditText field(Context c, int val) {
        EditText e = new EditText(c);
        e.setInputType(InputType.TYPE_CLASS_NUMBER);
        e.setFilters(new InputFilter[]{new InputFilter.LengthFilter(2)});
        e.setText(two(val));
        e.setTextSize(40);
        e.setTextColor(Color.WHITE);
        e.setTypeface(null, Typeface.BOLD);
        e.setGravity(Gravity.CENTER);
        e.setSelectAllOnFocus(true);
        GradientDrawable g = new GradientDrawable();
        g.setColor(0x33FFFFFF);
        g.setCornerRadius(dp(c, 20));
        g.setStroke(dp(c, 1), 0x55FFFFFF);
        e.setBackground(g);
        e.setLayoutParams(new LinearLayout.LayoutParams(dp(c, 96), dp(c, 84)));
        return e;
    }
    static Button pill(Context c, String label, int bgColor, int fg, int sp, int padV, int padH) {
        Button b = new Button(c);
        b.setText(label);
        b.setAllCaps(false);
        b.setTextColor(fg);
        b.setTextSize(sp);
        b.setStateListAnimator(null);
        b.setMinHeight(0);
        b.setMinimumHeight(0);
        b.setMinWidth(0);
        b.setMinimumWidth(0);
        GradientDrawable g = new GradientDrawable();
        g.setColor(bgColor);
        g.setCornerRadius(dp(c, 28));
        g.setStroke(dp(c, 1), 0x33FFFFFF);
        b.setBackground(g);
        b.setPadding(dp(c, padH), dp(c, padV), dp(c, padH), dp(c, padV));
        return b;
    }
    public static void show(final Context c, int h, int m, final OnPick cb) {
        final Dialog d = new Dialog(c);
        d.requestWindowFeature(Window.FEATURE_NO_TITLE);
        LinearLayout root = new LinearLayout(c);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(c, 24), dp(c, 24), dp(c, 24), dp(c, 20));
        GradientDrawable bg = new GradientDrawable(GradientDrawable.Orientation.TL_BR,
                new int[]{0xFF2A6F8C, 0xFF4A3470, 0xFFB87450});
        bg.setCornerRadius(dp(c, 32));
        bg.setStroke(dp(c, 1), 0x44FFFFFF);
        root.setBackground(bg);

        TextView title = tv(c, 24, 0xFFFFD27A, true);
        title.setText("Время");
        root.addView(title);
        TextView sub = tv(c, 14, 0xB3FFFFFF, false);
        sub.setText("Введи время напоминания");
        root.addView(sub);

        final EditText eh = field(c, h);
        final EditText em = field(c, m);
        TextView colon = tv(c, 40, Color.WHITE, true);
        colon.setText(":");
        colon.setPadding(dp(c, 12), 0, dp(c, 12), dp(c, 6));
        LinearLayout row = new LinearLayout(c);
        row.setGravity(Gravity.CENTER);
        row.addView(eh);
        row.addView(colon);
        row.addView(em);
        LinearLayout.LayoutParams rp = new LinearLayout.LayoutParams(MATCH, WRAP);
        rp.topMargin = dp(c, 20);
        root.addView(row, rp);

        HorizontalScrollView hs = new HorizontalScrollView(c);
        hs.setHorizontalScrollBarEnabled(false);
        LinearLayout chips = new LinearLayout(c);
        int[][] presets = {{8, 0}, {9, 0}, {12, 0}, {15, 0}, {18, 0}, {21, 0}};
        for (final int[] p : presets) {
            Button b = pill(c, two(p[0]) + ":" + two(p[1]), 0x33FFFFFF, Color.WHITE, 13, 6, 14);
            b.setOnClickListener(v -> {
                eh.setText(two(p[0]));
                em.setText(two(p[1]));
            });
            LinearLayout.LayoutParams cp = new LinearLayout.LayoutParams(WRAP, WRAP);
            cp.rightMargin = dp(c, 8);
            chips.addView(b, cp);
        }
        hs.addView(chips);
        LinearLayout.LayoutParams hp = new LinearLayout.LayoutParams(MATCH, WRAP);
        hp.topMargin = dp(c, 18);
        root.addView(hs, hp);

        LinearLayout btns = new LinearLayout(c);
        btns.setGravity(Gravity.END);
        Button cancel = pill(c, "Отмена", 0x33FFFFFF, Color.WHITE, 16, 12, 24);
        Button ok = pill(c, "Ок", 0xFFFFD27A, 0xFF1B2A3A, 16, 12, 28);
        cancel.setOnClickListener(v -> d.dismiss());
        ok.setOnClickListener(v -> {
            cb.picked(parse(eh.getText().toString(), 23), parse(em.getText().toString(), 59));
            d.dismiss();
        });
        LinearLayout.LayoutParams cl = new LinearLayout.LayoutParams(WRAP, WRAP);
        cl.rightMargin = dp(c, 10);
        btns.addView(cancel, cl);
        btns.addView(ok);
        LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(MATCH, WRAP);
        bp.topMargin = dp(c, 22);
        root.addView(btns, bp);

        d.setContentView(root);
        Window w = d.getWindow();
        w.setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
        w.setLayout((int) (c.getResources().getDisplayMetrics().widthPixels * 0.9f), WRAP);
        w.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_VISIBLE);
        d.show();
        eh.requestFocus();
    }
}
EOF
python3 - <<'PY'
import re
p = 'app/src/main/java/com/example/calnotes/MainActivity.java'
s = open(p, encoding='utf-8').read()
new = '''timeBtn.setOnClickListener(v -> TimeDialog.show(this, hour, minute, (h, mi) -> {
            hour = h;
            minute = mi;
            timeBtn.setText(String.format(Locale.getDefault(), "%02d:%02d", h, mi));
        }));'''
s2 = re.sub(r'timeBtn\.setOnClickListener\(v -> new TimePickerDialog\(.*?\.show\(\)\);', lambda m: new, s, flags=re.S)
assert s2 != s, 'patch failed'
open(p, 'w', encoding='utf-8').write(s2)
PY
