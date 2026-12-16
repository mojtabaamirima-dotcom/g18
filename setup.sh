#!/bin/bash
set -e
mkdir -p proj/app/src/main/java/com/bal/widget
mkdir -p proj/app/src/main/res/layout
mkdir -p proj/app/src/main/res/xml
mkdir -p proj/app/src/main/res/drawable
cd proj

cat > settings.gradle <<'EOF'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = 'BalanceWidget'
include ':app'
EOF

cat > build.gradle <<'EOF'
plugins {
    id 'com.android.application' version '8.5.2' apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx2g
android.nonTransitiveRClass=true
EOF

cat > app/build.gradle <<'EOF'
plugins {
    id 'com.android.application'
}
android {
    namespace 'com.bal.widget'
    compileSdk 34
    defaultConfig {
        applicationId 'com.bal.widget'
        minSdk 26
        targetSdk 34
        versionCode 4
        versionName '2.0'
    }
}
tasks.withType(JavaCompile).configureEach {
    options.encoding = 'UTF-8'
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.READ_SMS"/>
<uses-permission android:name="android.permission.RECEIVE_SMS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<application android:label="Balance Widget">
<activity android:name=".MainActivity" android:exported="true">
<intent-filter>
<action android:name="android.intent.action.MAIN"/>
<category android:name="android.intent.category.LAUNCHER"/>
</intent-filter>
</activity>
<receiver android:name=".Core$Widget" android:exported="true">
<intent-filter>
<action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
</intent-filter>
<meta-data android:name="android.appwidget.provider" android:resource="@xml/widget_info"/>
</receiver>
<receiver android:name=".Core$Sms" android:exported="true" android:permission="android.permission.BROADCAST_SMS">
<intent-filter android:priority="999">
<action android:name="android.provider.Telephony.SMS_RECEIVED"/>
</intent-filter>
</receiver>
<receiver android:name=".Core$Boot" android:exported="true">
<intent-filter>
<action android:name="android.intent.action.BOOT_COMPLETED"/>
</intent-filter>
</receiver>
<service android:name=".Core$Job" android:exported="false"
android:permission="android.permission.BIND_JOB_SERVICE"/>
<service android:name=".Core$Svc" android:exported="false"
android:foregroundServiceType="specialUse">
<property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
android:value="price widget refresh"/>
</service>
</application>
</manifest>
EOF

cat > app/src/main/res/xml/widget_info.xml <<'EOF'
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
android:minWidth="180dp"
android:minHeight="110dp"
android:targetCellWidth="3"
android:targetCellHeight="2"
android:updatePeriodMillis="1800000"
android:initialLayout="@layout/widget"
android:resizeMode="horizontal|vertical"
android:widgetCategory="home_screen"/>
EOF

cat > app/src/main/res/drawable/glass.xml <<'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android"
android:shape="rectangle">
<gradient
android:startColor="#4DFFFFFF"
android:endColor="#14FFFFFF"
android:angle="315"/>
<stroke android:width="1.5dp" android:color="#99FFFFFF"/>
<corners android:radius="24dp"/>
</shape>
EOF

cat > app/src/main/res/layout/widget.xml <<'EOF'
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
android:id="@+id/root"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:orientation="vertical"
android:background="@drawable/glass"
android:paddingLeft="16dp"
android:paddingRight="16dp"
android:paddingTop="8dp"
android:paddingBottom="8dp">
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<TextView
android:layout_width="0dp"
android:layout_height="wrap_content"
android:layout_weight="1"
android:text="مانده"
android:textColor="#CCFFFFFF"
android:textSize="13sp"
android:gravity="start"/>
<TextView
android:id="@+id/v1"
android:layout_width="0dp"
android:layout_height="wrap_content"
android:layout_weight="2"
android:text="..."
android:textColor="#FFFFFF"
android:textSize="18sp"
android:textStyle="bold"
android:maxLines="1"
android:gravity="end"/>
</LinearLayout>
<FrameLayout
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<TextView
android:layout_width="0dp"
android:layout_height="wrap_content"
android:layout_weight="1"
android:text="طلا ۱۸"
android:textColor="#CCFFFFFF"
android:textSize="13sp"
android:gravity="start"/>
<TextView
android:id="@+id/v2"
android:layout_width="0dp"
android:layout_height="wrap_content"
android:layout_weight="2"
android:text="..."
android:textColor="#FFFFFF"
android:textSize="18sp"
android:textStyle="bold"
android:maxLines="1"
android:gravity="end"/>
</LinearLayout>
<FrameLayout
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<TextView
android:layout_width="0dp"
android:layout_height="wrap_content"
android:layout_weight="1"
android:text="دلار"
android:textColor="#CCFFFFFF"
android:textSize="13sp"
android:gravity="start"/>
<TextView
android:id="@+id/v3"
android:layout_width="0dp"
android:layout_height="wrap_content"
android:layout_weight="2"
android:text="..."
android:textColor="#FFFFFF"
android:textSize="18sp"
android:textStyle="bold"
android:maxLines="1"
android:gravity="end"/>
</LinearLayout>
</LinearLayout>
EOF

cat > app/src/main/java/com/bal/widget/MainActivity.java <<'EOF'
package com.bal.widget;

import android.Manifest;
import android.app.Activity;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.widget.TextView;

public class MainActivity extends Activity {
    TextView t;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        t = new TextView(this);
        t.setTextSize(18);
        t.setPadding(48, 96, 48, 48);
        setContentView(t);
        String[] perms = new String[]{
                Manifest.permission.READ_SMS,
                Manifest.permission.RECEIVE_SMS,
                "android.permission.POST_NOTIFICATIONS"};
        requestPermissions(perms, 1);
    }

    @Override
    protected void onResume() {
        super.onResume();
        refresh();
    }

    @Override
    public void onRequestPermissionsResult(int rc, String[] p, int[] r) {
        super.onRequestPermissionsResult(rc, p, r);
        refresh();
    }

    void refresh() {
        int g = checkSelfPermission(Manifest.permission.READ_SMS);
        if (g == PackageManager.PERMISSION_GRANTED) {
            Core.scan(this);
        }
        Core.startSvc(this);
        Core.sched(this);
        Core.render(this);
        String msg = "مانده: " + Core.bal(this) + "\n";
        msg += "طلا ۱۸: " + Core.num(this, "g") + "\n";
        msg += "دلار: " + Core.num(this, "d") + "\n\n";
        msg += "اجازه خواندن پیامک را بدهید.\n";
        msg += "بعد روی صفحه اصلی نگه دارید و Widgets را بزنید.\n";
        msg += "ویجت Balance Widget را اضافه کنید.\n\n";
        msg += "برای بروزرسانی دستی روی ویجت بزنید.";
        t.setText(msg);
    }
}
EOF

cat > app/src/main/java/com/bal/widget/Core.java <<'EOF'
package com.bal.widget;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.app.job.JobInfo;
import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.ServiceInfo;
import android.database.Cursor;
import android.net.Uri;
import android.os.Build;
import android.os.IBinder;
import android.provider.Telephony;
import android.telephony.SmsMessage;
import android.widget.RemoteViews;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Core {
    static final String PAGE = "https://matisagoldgallery.com/tablo";
    static final String UA = "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 "
            + "Chrome/120 Mobile Safari/537.36";

    static String norm(String s) {
        StringBuilder b = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c >= '\u06F0' && c <= '\u06F9') {
                b.append((char) ('0' + (c - '\u06F0')));
            } else if (c >= '\u0660' && c <= '\u0669') {
                b.append((char) ('0' + (c - '\u0660')));
            } else {
                b.append(c);
            }
        }
        return b.toString();
    }

    static Long parse(String addr, String body) {
        if (body == null) return null;
        String t = norm(body);
        String word = "\u0645\u0627\u0646\u062F\u0647";
        String rx = word + "[^0-9]*([0-9][0-9,\u066C\u060C]*)";
        Matcher m = Pattern.compile(rx).matcher(t);
        if (!m.find()) return null;
        boolean bank = false;
        if (addr != null) {
            bank = addr.toLowerCase(Locale.ROOT).contains("izbank");
        }
        Pattern acc = Pattern.compile("\\d+-\\d+-\\d+-\\d+");
        if (!bank && !acc.matcher(t).find()) return null;
        String digits = m.group(1).replaceAll("[^0-9]", "");
        if (digits.isEmpty()) return null;
        return Long.valueOf(Math.round(Long.parseLong(digits) / 10.0));
    }

    static void save(Context c, long v) {
        c.getSharedPreferences("b", 0).edit().putLong("t", v).apply();
    }

    static String fa(long v) {
        String s = String.format(Locale.US, "%,d", v);
        StringBuilder b = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            if (ch >= '0' && ch <= '9') {
                b.append((char) ('\u06F0' + (ch - '0')));
            } else {
                b.append(ch);
            }
        }
        return b.toString();
    }

    static String num(Context c, String key) {
        long v = c.getSharedPreferences("b", 0).getLong(key, -1);
        if (v < 0) return "---";
        return fa(v);
    }

    static String bal(Context c) {
        String s = num(c, "t");
        if (s.equals("---")) return s;
        return s + " \u062A\u0648\u0645\u0627\u0646";
    }

    static void scan(Context c) {
        Uri u = Uri.parse("content://sms/inbox");
        String[] cols = new String[]{"address", "body"};
        try (Cursor cur = c.getContentResolver().query(
                u, cols, null, null, "date DESC LIMIT 100")) {
            while (cur != null && cur.moveToNext()) {
                Long v = parse(cur.getString(0), cur.getString(1));
                if (v != null) {
                    save(c, v);
                    return;
                }
            }
        } catch (Exception e) {
        }
    }

    static Long grab(String s, String id) {
        String rx = "id=\"" + id + "\"[^>]*data-price=\"(\\d+)\"";
        Matcher m = Pattern.compile(rx).matcher(s);
        if (m.find()) return Long.valueOf(Long.parseLong(m.group(1)));
        return null;
    }

    static void fetchPrices(Context c) throws Exception {
        URL url = new URL(PAGE);
        HttpURLConnection h = (HttpURLConnection) url.openConnection();
        h.setConnectTimeout(15000);
        h.setReadTimeout(15000);
        h.setRequestProperty("User-Agent", UA);
        InputStream in = h.getInputStream();
        ByteArrayOutputStream o = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        int n;
        while ((n = in.read(buf)) > 0) o.write(buf, 0, n);
        in.close();
        h.disconnect();
        String s = o.toString("UTF-8");
        SharedPreferences.Editor e = c.getSharedPreferences("b", 0).edit();
        Long g = grab(s, "YekGram18");
        if (g != null) e.putLong("g", g.longValue() / 1000);
        Long d = grab(s, "Dollar");
        if (d != null) e.putLong("d", d.longValue());
        e.apply();
    }

    static void startSvc(Context c) {
        try {
            c.startForegroundService(new Intent(c, Svc.class));
        } catch (Exception e) {
        }
    }

    static void sched(Context c) {
        try {
            JobScheduler js = (JobScheduler)
                    c.getSystemService(Context.JOB_SCHEDULER_SERVICE);
            ComponentName cn = new ComponentName(c, Job.class);
            JobInfo.Builder b = new JobInfo.Builder(7, cn);
            Uri u = Uri.parse("content://sms");
            int fl = JobInfo.TriggerContentUri.FLAG_NOTIFY_FOR_DESCENDANTS;
            b.addTriggerContentUri(new JobInfo.TriggerContentUri(u, fl));
            b.setTriggerContentUpdateDelay(1000);
            b.setTriggerContentMaxDelay(5000);
            js.schedule(b.build());
        } catch (Exception e) {
        }
    }

    static void render(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        ComponentName cn = new ComponentName(c, Widget.class);
        int[] ids = m.getAppWidgetIds(cn);
        if (ids.length == 0) return;
        RemoteViews rv = new RemoteViews(c.getPackageName(), R.layout.widget);
        rv.setTextViewText(R.id.v1, bal(c));
        rv.setTextViewText(R.id.v2, num(c, "g"));
        rv.setTextViewText(R.id.v3, num(c, "d"));
        Intent in = new Intent(c, MainActivity.class);
        int fl = PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT;
        PendingIntent pi = PendingIntent.getActivity(c, 0, in, fl);
        rv.setOnClickPendingIntent(R.id.root, pi);
        m.updateAppWidget(ids, rv);
    }

    public static class Widget extends AppWidgetProvider {
        @Override
        public void onEnabled(Context c) {
            sched(c);
            startSvc(c);
        }

        @Override
        public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
            try {
                scan(c);
            } catch (Exception e) {
            }
            render(c);
            sched(c);
            startSvc(c);
        }
    }

    public static class Sms extends BroadcastReceiver {
        @Override
        public void onReceive(Context c, Intent i) {
            try {
                SmsMessage[] ms = Telephony.Sms.Intents.getMessagesFromIntent(i);
                if (ms == null || ms.length == 0) return;
                StringBuilder body = new StringBuilder();
                String addr = ms[0].getOriginatingAddress();
                for (SmsMessage s : ms) body.append(s.getMessageBody());
                Long v = parse(addr, body.toString());
                if (v != null) {
                    save(c, v);
                    render(c);
                }
            } catch (Exception e) {
            }
        }
    }

    public static class Boot extends BroadcastReceiver {
        @Override
        public void onReceive(Context c, Intent i) {
            try {
                scan(c);
            } catch (Exception e) {
            }
            render(c);
            sched(c);
            startSvc(c);
        }
    }

    public static class Job extends JobService {
        @Override
        public boolean onStartJob(JobParameters p) {
            try {
                scan(this);
                render(this);
            } catch (Exception e) {
            }
            sched(this);
            return false;
        }

        @Override
        public boolean onStopJob(JobParameters p) {
            return false;
        }
    }

    public static class Svc extends Service {
        private Thread worker;
        private volatile boolean going;

        @Override
        public IBinder onBind(Intent i) {
            return null;
        }

        @Override
        public int onStartCommand(Intent i, int f, int id) {
            NotificationManager nm = (NotificationManager)
                    getSystemService(NOTIFICATION_SERVICE);
            NotificationChannel ch = new NotificationChannel(
                    "p", "Prices", NotificationManager.IMPORTANCE_MIN);
            nm.createNotificationChannel(ch);
            Notification.Builder nb = new Notification.Builder(this, "p");
            nb.setContentTitle("Balance Widget");
            nb.setContentText("Updating prices");
            nb.setSmallIcon(android.R.drawable.ic_menu_info_details);
            Notification n = nb.build();
            try {
                if (Build.VERSION.SDK_INT >= 34) {
                    startForeground(1, n,
                            ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE);
                } else {
                    startForeground(1, n);
                }
            } catch (Exception e) {
                stopSelf();
                return START_NOT_STICKY;
            }
            if (worker == null || !worker.isAlive()) {
                going = true;
                worker = new Thread(new Runnable() {
                    @Override
                    public void run() {
                        while (going) {
                            try {
                                fetchPrices(Svc.this);
                            } catch (Exception e) {
                            }
                            render(Svc.this);
                            try {
                                Thread.sleep(60000);
                            } catch (InterruptedException e) {
                                break;
                            }
                        }
                    }
                });
                worker.start();
            }
            return START_STICKY;
        }

        @Override
        public void onDestroy() {
            going = false;
            if (worker != null) worker.interrupt();
            super.onDestroy();
        }
    }
}
EOF

find . -type f -exec sed -i 's/\r$//; s/^[[:space:]]*//' {} +

# Download the Vazirmatn font (optional: if it fails, the default font is used)
F=app/src/main/res/font/vazirmatn.ttf
mkdir -p app/src/main/res/font
OK=0
for U in \
  "https://cdn.jsdelivr.net/npm/vazirmatn@33.0.3/fonts/ttf/Vazirmatn-Bold.ttf" \
  "https://raw.githubusercontent.com/rastikerdar/vazirmatn/master/fonts/ttf/Vazirmatn-Bold.ttf" \
  "https://cdn.jsdelivr.net/gh/rastikerdar/vazirmatn@master/fonts/ttf/Vazirmatn-Bold.ttf"
do
  if curl -fsSL --max-time 60 -o "$F" "$U"; then
    H=$(head -c4 "$F" | od -An -tx1 | tr -d ' \n')
    if [ "$H" = "00010000" ]; then OK=1; break; fi
  fi
done
if [ "$OK" = "1" ]; then
  echo "FONT OK"
  sed -i 's|^android:textColor=.*$|&\nandroid:fontFamily="@font/vazirmatn"|' app/src/main/res/layout/widget.xml
else
  echo "FONT DOWNLOAD FAILED - using default font"
  rm -f "$F"
  rmdir app/src/main/res/font
fi
