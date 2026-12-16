#!/bin/bash
set -e
mkdir -p proj/app/src/main/java/com/g18/widget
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
rootProject.name = 'G18Widget'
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
    namespace 'com.g18.widget'
    compileSdk 34
    defaultConfig {
        applicationId 'com.g18.widget'
        minSdk 26
        targetSdk 34
        versionCode 1
        versionName '1.0'
    }
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <application android:label="G18 Widget">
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
        <receiver android:name=".Core$Boot" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
            </intent-filter>
        </receiver>
        <service android:name=".Core$Svc" android:exported="false" android:foregroundServiceType="specialUse">
            <property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE" android:value="gold price widget refresh"/>
        </service>
    </application>
</manifest>
EOF

cat > app/src/main/res/xml/widget_info.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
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
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#E61C1C1E"/>
    <corners android:radius="16dp"/>
</shape>
EOF

cat > app/src/main/res/layout/widget.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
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
        android:text="G18"
        android:textColor="#FFD700"
        android:te

y();
        }
    }

    public static class Widget extends AppWidgetProvider {
        @Override
        public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
            render(c);
            startSvc(c);
        }

        @Override
        public void onEnabled(Context c) {
            startSvc(c);
        }
    }

    public static class Boot extends BroadcastReceiver {
        @Override
        public void onReceive(Context c, Intent i) {
            startSvc(c);
        }
    }

    public static class Svc extends Service {
        private Thread t;
        private volatile boolean run;

        @Override
        public IBinder onBind(Intent i) {
            return null;
        }

        @Override
        public int onStartCommand(Intent i, int f, int id) {
            NotificationManager nm = (NotificationManager) getSystemService(NOTIFICATION_SERVICE);
            Notification.Builder nb;
            if (Build.VERSION.SDK_INT >= 26) {
                nm.createNotificationChannel(new NotificationChannel("g", "G18", NotificationManager.IMPORTANCE_MIN));
                nb = new Notification.Builder(this, "g");
            } else {
                nb = new Notification.Builder(this);
            }
            Notification n = nb.setContentTitle("G18")
                    .setContentText("Updating gold price")
                    .setSmallIcon(android.R.drawable.ic_menu_info_details)
                    .build();
            try {
                if (Build.VERSION.SDK_INT >= 34) {
                    startForeground(1, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE);
                } else {
                    startForeground(1, n);
                }
            } catch (Exception e) {
                stopSelf();
                return START_NOT_STICKY;
            }
            if (t == null || !t.isAlive()) {
                run = true;
                t = new Thread(new Runnable() {
                    @Override
                    public void run() {
                        while (run) {
                            try {
                                fetch(Svc.this);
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
                t.start();
            }
            return START_STICKY;
        }

        @Override
        public void onDestroy() {
            run = false;
            if (t != null) t.interrupt();
            super.onDestroy();
        }
    }
}
find . -type f -exec sed -i 's/\r$//; s/^[[:space:]]*//' {} +
EOF
