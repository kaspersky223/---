D=app/src/main/java/com/example/calnotes
mkdir -p $D
cat > $D/MainActivity.java <<'EOF'
package com.example.calnotes;
import android.Manifest;
import android.animation.ArgbEvaluator;
import android.animation.ValueAnimator;
import android.app.Activity;
import android.app.TimePickerDialog;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Build;
import android.os.Bundle;
import android.view.*;
import android.widget.*;
import java.text.SimpleDateFormat;
import java.util.*;
public class MainActivity extends Activity {
    static final String[] MONTHS = {"Январь", "Февраль", "Март", "Апрель", "Май", "Июнь", "Июль", "Август", "Сентябрь", "Октябрь", "Ноябрь", "Декабрь"};
    static final String[] MONTHS_GEN = {"января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря"};
    static final String[] DAYS = {"Воскресенье", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота"};
    static final String[] DOW = {"Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"};
    static final int YELLOW = 0xFFFFD27A;
    static final int MATCH = ViewGroup.LayoutParams.MATCH_PARENT;
    static final int WRAP = ViewGroup.LayoutParams.WRAP_CONTENT;
    long selDay;
    Calendar month;
    int hour = 9, minute = 0;
    LinearLayout grid, notesBox;
    TextView monthTitle, dayTitle;
    EditText input;
    Button timeBtn;
    GradientDrawable bg;
    ValueAnimator anim;
    int dp(int v) {
        return Math.round(v * getResources().getDisplayMetrics().density);
    }
    GradientDrawable glass(int radiusDp) {
        GradientDrawable g = new GradientDrawable();
        g.setColor(0x33FFFFFF);
        g.setCornerRadius(dp(radiusDp));
        g.setStroke(dp(1), 0x44FFFFFF);
        return g;
    }
    TextView text(int sp, int color, boolean bold) {
        TextView t = new TextView(this);
        t.setTextSize(sp);
        t.setTextColor(color);
        if (bold) t.setTypeface(null, Typeface.BOLD);
        return t;
    }
    LinearLayout card() {
        LinearLayout l = new LinearLayout(this);
        l.setOrientation(LinearLayout.VERTICAL);
        l.setBackground(glass(28));
        l.setPadding(dp(16), dp(16), dp(16), dp(16));
        return l;
    }
    Button pill(String label) {
        Button b = new Button(this);
        b.setText(label);
        b.setAllCaps(false);
        b.setTextColor(Color.WHITE);
        b.setTextSize(16);
        b.setBackground(glass(28));
        b.setStateListAnimator(null);
        b.setPadding(dp(20), dp(12), dp(20), dp(12));
        return b;
    }
    void add(LinearLayout parent, View v, int topDp) {
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(MATCH, WRAP);
        lp.topMargin = dp(topDp);
        parent.addView(v, lp);
    }
    @Override
    protected void onCreate(Bundle s) {
        super.onCreate(s);
        if (Build.VERSION.SDK_INT >= 33
                && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, 1);
        }
        selDay = dayStart(System.currentTimeMillis());
        month = Calendar.getInstance();
        month.setTimeInMillis(selDay);
        month.set(Calendar.DAY_OF_MONTH, 1);
        FrameLayout frame = new FrameLayout(this);
        bg = new GradientDrawable(GradientDrawable.Orientation.TL_BR,
                new int[]{0xFF2E8BA6, 0xFF3B2F63, 0xFFC9845A});
        frame.setBackground(bg);
        ScrollView sv = new ScrollView(this);
        sv.setOverScrollMode(View.OVER_SCROLL_NEVER);
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(20), dp(24), dp(20), dp(40));
        sv.addView(root);
        frame.addView(sv, new FrameLayout.LayoutParams(MATCH, MATCH));
        TextView title = text(32, Color.WHITE, true);
        title.setText("Календарь заметок");
        root.addView(title);
        TextView sub = text(14, 0xB3FFFFFF, false);
        sub.setText("Выбери день и добавь напоминание");
        add(root, sub, 4);
        LinearLayout calCard = card();
        LinearLayout head = new LinearLayout(this);
        head.setGravity(Gravity.CENTER_VERTICAL);
        TextView prev = text(28, Color.WHITE, true);
        prev.setText("‹");
        prev.setPadding(dp(16), 0, dp(16), 0);
        TextView next = text(28, Color.WHITE, true);
        next.setText("›");
        next.setPadding(dp(16), 0, dp(16), 0);
        monthTitle = text(18, Color.WHITE, true);
        monthTitle.setGravity(Gravity.CENTER);
        head.addView(prev);
        head.addView(monthTitle, new LinearLayout.LayoutParams(0, WRAP, 1f));
        head.addView(next);
        prev.setOnClickListener(v -> {
            month.add(Calendar.MONTH, -1);
            buildGrid();
        });
        next.setOnClickListener(v -> {
            month.add(Calendar.MONTH, 1);
            buildGrid();
        });
        calCard.addView(head, new LinearLayout.LayoutParams(MATCH, WRAP));
        LinearLayout dow = new LinearLayout(this);
        for (String d : DOW) {
            TextView t = text(13, 0x99FFFFFF, false);
            t.setText(d);
            t.setGravity(Gravity.CENTER);
            dow.addView(t, new LinearLayout.LayoutParams(0, WRAP, 1f));
        }
        add(calCard, dow, 12);
        grid = new LinearLayout(this);
        grid.setOrientation(LinearLayout.VERTICAL);
        add(calCard, grid, 4);
        add(root, calCard, 20);
        LinearLayout notesCard = card();
        dayTitle = text(20, YELLOW, true);
        notesCard.addView(dayTitle);
        notesBox = new LinearLayout(this);
        notesBox.setOrientation(LinearLayout.VERTICAL);
        add(notesCard, notesBox, 8);
        add(root, notesCard, 16);
        LinearLayout addCard = card();
        input = new EditText(this);
        input.setHint("Что напомнить?");
        input.setHintTextColor(0x99FFFFFF);
        input.setTextColor(Color.WHITE);
        input.setTextSize(16);
        input.setBackground(glass(20));
        input.setPadding(dp(16), dp(14), dp(16), dp(14));
        addCard.addView(input, new LinearLayout.LayoutParams(MATCH, WRAP));
        LinearLayout row = new LinearLayout(this);
        timeBtn = pill("09:00");
        timeBtn.setOnClickListener(v -> new TimePickerDialog(this, (tp, h, mi) -> {
            hour = h;
            minute = mi;
            timeBtn.setText(String.format(Locale.getDefault(), "%02d:%02d", h, mi));
        }, hour, minute, true).show());
        Button addBtn = pill("Добавить");
        addBtn.setOnClickListener(v -> addNote());
        LinearLayout.LayoutParams tl = new LinearLayout.LayoutParams(WRAP, WRAP);
        tl.rightMargin = dp(10);
        row.addView(timeBtn, tl);
        row.addView(addBtn, new LinearLayout.LayoutParams(0, WRAP, 1f));
        add(addCard, row, 12);
        add(root, addCard, 16);
        setContentView(frame);
        buildGrid();
        refreshNotes();
        startBg();
    }
    void startBg() {
        final int[] a = {0xFF2E8BA6, 0xFF3B2F63, 0xFFC9845A};
        final int[] z = {0xFF1D4F73, 0xFF7A3F6B, 0xFFD9A05A};
        final ArgbEvaluator ev = new ArgbEvaluator();
        anim = ValueAnimator.ofFloat(0f, 1f);
        anim.setDuration(9000);
        anim.setRepeatCount(ValueAnimator.INFINITE);
        anim.setRepeatMode(ValueAnimator.REVERSE);
        anim.addUpdateListener(an -> {
            float t = (float) an.getAnimatedValue();
            int c0 = (int) ev.evaluate(t, a[0], z[0]);
            int c1 = (int) ev.evaluate(t, a[1], z[1]);
            int c2 = (int) ev.evaluate(t, a[2], z[2]);
            bg.setColors(new int[]{c0, c1, c2});
            getWindow().setStatusBarColor(c0);
            getWindow().setNavigationBarColor(c2);
        });
        anim.start();
    }
    @Override
    protected void onDestroy() {
        if (anim != null) anim.cancel();
        super.onDestroy();
    }
    static long dayStart(long t) {
        Calendar c = Calendar.getInstance();
        c.setTimeInMillis(t);
        c.set(Calendar.HOUR_OF_DAY, 0);
        c.set(Calendar.MINUTE, 0);
        c.set(Calendar.SECOND, 0);
        c.set(Calendar.MILLISECOND, 0);
        return c.getTimeInMillis();
    }
    void buildGrid() {
        grid.removeAllViews();
        monthTitle.setText(MONTHS[month.get(Calendar.MONTH)] + " " + month.get(Calendar.YEAR));
        Calendar first = (Calendar) month.clone();
        first.set(Calendar.DAY_OF_MONTH, 1);
        int offset = (first.get(Calendar.DAY_OF_WEEK) + 5) % 7;
        int days = first.getActualMaximum(Calendar.DAY_OF_MONTH);
        Set<Long> has = new HashSet<>();
        for (Note n : Store.all(this)) has.add(dayStart(n.when));
        long today = dayStart(System.currentTimeMillis());
        int day = 1;
        for (int w = 0; w < 6 && day <= days; w++) {
            LinearLayout row = new LinearLayout(this);
            for (int i = 0; i < 7; i++) {
                FrameLayout cell = new FrameLayout(this);
                row.addView(cell, new LinearLayout.LayoutParams(0, dp(46), 1f));
                if ((w == 0 && i < offset) || day > days) continue;
                final int dd = day++;
                Calendar dc = (Calendar) first.clone();
                dc.set(Calendar.DAY_OF_MONTH, dd);
                final long ds = dc.getTimeInMillis();
                boolean sel = ds == selDay;
                TextView tv = text(16, sel ? 0xFF1B2A3A : Color.WHITE, sel);
                tv.setText(String.valueOf(dd));
                tv.setGravity(Gravity.CENTER);
                if (sel) {
                    GradientDrawable o = new GradientDrawable();
                    o.setShape(GradientDrawable.OVAL);
                    o.setColor(YELLOW);
                    tv.setBackground(o);
                } else if (ds == today) {
                    GradientDrawable o = new GradientDrawable();
                    o.setShape(GradientDrawable.OVAL);
                    o.setColor(0x00000000);
                    o.setStroke(dp(2), YELLOW);
                    tv.setBackground(o);
                }
                if (has.contains(ds)) {
                    GradientDrawable dot = new GradientDrawable();
                    dot.setShape(GradientDrawable.OVAL);
                    dot.setColor(sel ? 0xFF1B2A3A : YELLOW);
                    dot.setSize(dp(5), dp(5));
                    tv.setCompoundDrawablesWithIntrinsicBounds(null, null, null, dot);
                    tv.setCompoundDrawablePadding(dp(1));
                }
                tv.setOnClickListener(v -> {
                    selDay = ds;
                    buildGrid();
                    refreshNotes();
                });
                cell.addView(tv, new FrameLayout.LayoutParams(dp(42), dp(42), Gravity.CENTER));
            }
            grid.addView(row, new LinearLayout.LayoutParams(MATCH, WRAP));
        }
    }
    void refreshNotes() {
        Calendar c = Calendar.getInstance();
        c.setTimeInMillis(selDay);
        dayTitle.setText(DAYS[c.get(Calendar.DAY_OF_WEEK) - 1] + ", "
                + c.get(Calendar.DAY_OF_MONTH) + " " + MONTHS_GEN[c.get(Calendar.MONTH)]);
        notesBox.removeAllViews();
        Calendar e = (Calendar) c.clone();
        e.add(Calendar.DAY_OF_MONTH, 1);
        long end = e.getTimeInMillis();
        List<Note> l = Store.all(this);
        Collections.sort(l, (x, y) -> Long.compare(x.when, y.when));
        boolean any = false;
        for (final Note n : l) {
            if (n.when < selDay || n.when >= end) continue;
            any = true;
            LinearLayout r = new LinearLayout(this);
            r.setGravity(Gravity.CENTER_VERTICAL);
            TextView tm = text(16, YELLOW, true);
            tm.setText(new SimpleDateFormat("HH:mm", Locale.getDefault()).format(new Date(n.when)));
            tm.setMinWidth(dp(64));
            TextView tx = text(16, Color.WHITE, false);
            tx.setText(n.text);
            TextView del = text(18, 0xAAFFFFFF, false);
            del.setText("✕");
            del.setPadding(dp(12), dp(8), dp(4), dp(8));
            del.setOnClickListener(v -> {
                Store.cancel(this, n);
                List<Note> all = Store.all(this);
                all.removeIf(q -> q.id == n.id);
                Store.save(this, all);
                buildGrid();
                refreshNotes();
            });
            r.addView(tm);
            r.addView(tx, new LinearLayout.LayoutParams(0, WRAP, 1f));
            r.addView(del);
            add(notesBox, r, 6);
        }
        if (!any) {
            TextView empty = text(15, 0x99FFFFFF, false);
            empty.setText("На этот день ничего нет");
            notesBox.addView(empty);
        }
    }
    void addNote() {
        String t = input.getText().toString().trim();
        if (t.isEmpty()) return;
        Calendar c = Calendar.getInstance();
        c.setTimeInMillis(selDay);
        c.set(Calendar.HOUR_OF_DAY, hour);
        c.set(Calendar.MINUTE, minute);
        c.set(Calendar.SECOND, 0);
        c.set(Calendar.MILLISECOND, 0);
        if (c.getTimeInMillis() <= System.currentTimeMillis()) {
            Toast.makeText(this, "Это время уже прошло", Toast.LENGTH_SHORT).show();
            return;
        }
        Note n = new Note();
        n.id = System.currentTimeMillis();
        n.when = c.getTimeInMillis();
        n.text = t;
        List<Note> l = Store.all(this);
        l.add(n);
        Store.save(this, l);
        Store.schedule(this, n);
        input.setText("");
        Toast.makeText(this, "Напоминание создано", Toast.LENGTH_SHORT).show();
        buildGrid();
        refreshNotes();
    }
}
EOF
