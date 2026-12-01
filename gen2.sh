D=app/src/main/java/com/example/calnotes
mkdir -p $D
cat > $D/Note.java <<'EOF'
package com.example.calnotes;
public class Note {
    public long id;
    public long when;
    public String text;
}
EOF
cat > $D/Store.java <<'EOF'
package com.example.calnotes;
import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import org.json.JSONArray;
import org.json.JSONObject;
import java.util.ArrayList;
import java.util.List;
public class Store {
    static SharedPreferences sp(Context c) {
        return c.getSharedPreferences("notes", Context.MODE_PRIVATE);
    }
    public static List<Note> all(Context c) {
        List<Note> r = new ArrayList<>();
        try {
            JSONArray a = new JSONArray(sp(c).getString("list", "[]"));
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                Note n = new Note();
                n.id = o.getLong("id");
                n.when = o.getLong("when");
                n.text = o.getString("text");
                r.add(n);
            }
        } catch (Exception e) { }
        return r;
    }
    public static void save(Context c, List<Note> l) {
        JSONArray a = new JSONArray();
        try {
            for (Note n : l) {
                JSONObject o = new JSONObject();
                o.put("id", n.id);
                o.put("when", n.when);
                o.put("text", n.text);
                a.put(o);
            }
        } catch (Exception e) { }
        sp(c).edit().putString("list", a.toString()).apply();
    }
    static PendingIntent pi(Context c, Note n) {
        Intent i = new Intent(c, AlarmReceiver.class);
        i.putExtra("id", n.id);
        i.putExtra("text", n.text);
        return PendingIntent.getBroadcast(c, (int) (n.id % Integer.MAX_VALUE), i,
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }
    public static void schedule(Context c, Note n) {
        if (n.when <= System.currentTimeMillis()) return;
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        PendingIntent p = pi(c, n);
        if (Build.VERSION.SDK_INT >= 31 && !am.canScheduleExactAlarms()) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, n.when, p);
        } else {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, n.when, p);
        }
    }
    public static void cancel(Context c, Note n) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        am.cancel(pi(c, n));
    }
}
EOF
cat > $D/AlarmReceiver.java <<'EOF'
package com.example.calnotes;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
public class AlarmReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent i) {
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        nm.createNotificationChannel(new NotificationChannel("notes", "Напоминания", NotificationManager.IMPORTANCE_HIGH));
        PendingIntent open = PendingIntent.getActivity(c, 0, new Intent(c, MainActivity.class), PendingIntent.FLAG_IMMUTABLE);
        Notification n = new Notification.Builder(c, "notes")
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle("📅 Напоминание")
                .setContentText(i.getStringExtra("text"))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build();
        nm.notify((int) (i.getLongExtra("id", 0) % Integer.MAX_VALUE), n);
    }
}
EOF
cat > $D/BootReceiver.java <<'EOF'
package com.example.calnotes;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
public class BootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent i) {
        for (Note n : Store.all(c)) Store.schedule(c, n);
    }
}
EOF
