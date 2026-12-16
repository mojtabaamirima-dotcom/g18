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
        versionCode 1
        versionName '1.0'
    }
}
tasks.withType(JavaCompile).configureEach {
    options.encoding = 'UTF-8'
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
<uses-permission android:name="android.permission.READ_SMS"/>
<uses-permission android:name="android.permission.RECEIVE_SMS"/>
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
</application>
</manifest>
EOF

cat > app/src/main/res/xml/widget_info.xml <<'EOF'
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
android:minWidth="250dp"
android:minHeight="40dp"
android:targetCellWidth="4"
android:targetCellHeight="1"
android:updatePeriodMillis="0"
android:initialLayout="@layout/widget"
android:resizeMode="horizontal|vertical"
android:widgetCategory="home_screen"/>
EOF

cat > app/src/main/res/drawable/bg.xml <<'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
<solid android:color="#E61C1C1E"/>
<corners android:radius="16dp"/>
</shape>
EOF

cat > app/src/main/res/layout/widget.xml <<'EOF'
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
android:id="@+id/root"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:orientation="horizontal"
android:gravity="center_vertical"
android:paddingLeft="16dp"
android:paddingRight="16dp"
android:background="@drawable/bg">
<TextView
android:layout_width="0dp"
android:layout_height="wrap_content"
android:layout_weight="1"
android:text="مانده"
android:textColor="#FFD700"
android:textSize="18sp"
android:textStyle="bold"
android:gravity="start"/>
<TextView
android:id="@+id/price"
android:layout_width="0dp"
android:layout_height="wrap_content"
android:layout_weight="2"
android:text="..."
android:textColor="#FFFFFF"
android:textSize="24sp"
android:textStyle="bold"
android:gravity="end"/>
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
        requestPermissions(new String[]{Manifest.permission.READ_SMS, Manifest.permission.RECEIVE_SMS}, 1);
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
        if (checkSelfPermission(Manifest.permission.READ_SMS) == PackageManager.PERMISSION_GRANTED) {
            Core.scan(this);
        }
        Core.render(this);
        String v = getSharedPreferences("b", 0).getString("v", "---");
        String msg = "مانده فعلی: " + v + "\n\n";
        msg += "اجازه خواندن پیامک را بدهید.\n";
        msg += "بعد روی صفحه اصلی نگه دارید و Widgets را بزنید.\n";
        msg += "ویجت Balance Widget را اضافه کنید.\n\n";
        msg += "با هر پیامک جدید بانک ویجت خودکار آپدیت می‌شود.\n";
        msg += "برای بروزرسانی دستی روی ویجت بزنید.";
        t.setText(msg);
    }
}
EOF

cat > app/src/main/java/com/bal/widget/Core.java <<'EOF'
package com.bal.widget;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.database.Cursor;
import android.net.Uri;
import android.provider.Telephony;
import android.telephony.SmsMessage;
import android.widget.RemoteViews;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Core {

    static String norm(String s) {
        StringBuilder b = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c >= '\u06F0' && c <= '\u06F9') b.append((char) ('0' + (c - '\u06F0')));
            else if (c >= '\u0660' && c <= '\u0669') b.append((char) ('0' + (c - '\u0660')));
            else b.append(c);
        }
        return b.toString();
    }

    static String parse(String addr, String body) {
        if (body == null) return null;
        String t = norm(body);
        String word = "\u0645\u0627\u0646\u062F\u0647";
        String rx = word + "[^0-9]*([0-9][0-9,\u066C\u060C]*)";
        Matcher m = Pattern.compile(rx).matcher(t);
        if (!m.find()) return null;
        boolean bank = addr != null && addr.toLowerCase(Locale.ROOT).contains("izbank");
        if (!bank && !Pattern.compile("\\d+-\\d+-\\d+-\\d+").matcher(t).find()) return null;
        String digits = m.group(1).replaceAll("[^0-9]", "");
        if (digits.isEmpty()) return null;
        long v = Math.round(Long.parseLong(digits) / 10.0);
        return String.format(Locale.US, "%,d", v);
    }

    static void save(Context c, String v) {
        c.getSharedPreferences("b", 0).edit().putString("v", v).apply();
    }

    static void scan(Context c) {
        try (Cursor cur = c.getContentResolver().query(Uri.parse("content://sms/inbox"),
                new String[]{"address", "body"}, null, null, "date DESC LIMIT 100")) {
            while (cur != null && cur.moveToNext()) {
                String v = parse(cur.getString(0), cur.getString(1));
                if (v != null) {
                    save(c, v);
                    return;
                }
            }
        } catch (Exception e) {
        }
    }

    static void render(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        int[] ids = m.getAppWidgetIds(new ComponentName(c, Widget.class));
        if (ids.length == 0) return;
        String v = c.getSharedPreferences("b", 0).getString("v", "---");
        RemoteViews rv = new RemoteViews(c.getPackageName(), R.layout.widget);
        rv.setTextViewText(R.id.price, v);
        PendingIntent pi = PendingIntent.getActivity(c, 0, new Intent(c, MainActivity.class),
                PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        rv.setOnClickPendingIntent(R.id.root, pi);
        m.updateAppWidget(ids, rv);
    }

    public static class Widget extends AppWidgetProvider {
        @Override
        public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
            try {
                scan(c);
            } catch (Exception e) {
            }
            render(c);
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
                String v = parse(addr, body.toString());
                if (v != null) {
                    save(c, v);
                    render(c);
                }
            } catch (Exception e) {
            }
        }
    }
}
EOF

find . -type f -exec sed -i 's/\r$//; s/^[[:space:]]*//' {} +
