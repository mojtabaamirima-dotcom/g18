#!/bin/bash
set -e
mkdir -p proj/app/src/main/java/com/bal/widget
mkdir -p proj/app/src/main/res/layout
mkdir -p proj/app/src/main/res/xml
mkdir -p proj/app/src/main/res/drawable
mkdir -p proj/app/src/main/res/drawable-nodpi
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
        versionCode 14
        versionName '4.0'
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
<activity android:name=".ConfigActivity" android:exported="true">
<intent-filter>
<action android:name="android.appwidget.action.APPWIDGET_CONFIGURE"/>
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
android:minHeight="40dp"
android:minResizeWidth="110dp"
android:minResizeHeight="40dp"
android:targetCellWidth="3"
android:targetCellHeight="1"
android:updatePeriodMillis="1800000"
android:initialLayout="@layout/widget"
android:resizeMode="horizontal|vertical"
android:widgetCategory="home_screen"
android:configure="com.bal.widget.ConfigActivity"
android:widgetFeatures="reconfigurable"/>
EOF

# ---- backgrounds (glass presets) ----
mk() {
cat > app/src/main/res/drawable/$1.xml <<EOF2
<shape xmlns:android="http://schemas.android.com/apk/res/android"
android:shape="rectangle">
<gradient android:startColor="$2" android:endColor="$3" android:angle="315"/>
<stroke android:width="1.5dp" android:color="$4"/>
<corners android:radius="24dp"/>
</shape>
EOF2
}
mk bg0 "#4DFFFFFF" "#14FFFFFF" "#99FFFFFF"
mk bg1 "#80000000" "#33000000" "#66FFFFFF"
mk bg2 "#B31E4FD8" "#661E3A8A" "#99FFFFFF"
mk bg3 "#B3169E52" "#66166534" "#99FFFFFF"
mk bg4 "#B37C3AED" "#665B21B6" "#99FFFFFF"
mk bg5 "#B3DC2626" "#66991B1B" "#99FFFFFF"
mk bg6 "#E6000000" "#B3000000" "#66FFFFFF"

cat > app/src/main/res/drawable/strip.xml <<'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android"
android:shape="rectangle">
<solid android:color="#66000000"/>
<corners android:bottomLeftRadius="23dp" android:bottomRightRadius="23dp"/>
</shape>
EOF

cat > app/src/main/res/layout/widget.xml <<'EOF'
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
android:id="@+id/root"
android:layout_width="match_parent"
android:layout_height="match_parent">
<FrameLayout
android:id="@+id/card"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:background="@drawable/bg0">
<ViewFlipper
android:id="@+id/flip"
android:layout_width="match_parent"
android:layout_height="match_parent">
<LinearLayout
android:id="@+id/p1"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:orientation="vertical"
android:paddingLeft="16dp"
android:paddingRight="16dp"
android:paddingTop="8dp"
android:paddingBottom="16dp">
<LinearLayout
android:id="@+id/g_row"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<TextView
android:id="@+id/v_g"
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="10sp"
android:autoSizeMaxTextSize="28sp"
android:gravity="center_vertical|end"/>
<ImageView
android:layout_width="38dp"
android:layout_height="30dp"
android:layout_marginLeft="8dp"
android:src="@drawable/gold_bars"
android:scaleType="fitCenter"/>
</LinearLayout>
<FrameLayout
android:id="@+id/dv_p"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:id="@+id/d_row"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<TextView
android:id="@+id/v_d"
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="10sp"
android:autoSizeMaxTextSize="28sp"
android:gravity="center_vertical|end"/>
<TextView
android:layout_width="38dp"
android:layout_height="wrap_content"
android:layout_marginLeft="8dp"
android:text="$"
android:textColor="#FFD54F"
android:textSize="26sp"
android:textStyle="bold"
android:gravity="center"/>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/p2"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:orientation="vertical"
android:paddingLeft="14dp"
android:paddingRight="14dp"
android:paddingTop="8dp"
android:paddingBottom="14dp">
<LinearLayout
android:id="@+id/r_0"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_0"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_0"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_0"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_0"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_0"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_1"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_1"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_1"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_1"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_1"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_1"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_2"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_2"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_2"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_2"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_2"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_2"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_3"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_3"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_3"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_3"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_3"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_3"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_4"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_4"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_4"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_4"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_4"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_4"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_5"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_5"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_5"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_5"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_5"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_5"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_6"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_6"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_6"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_6"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_6"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_6"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_7"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_7"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_7"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_7"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_7"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_7"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_8"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_8"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_8"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_8"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_8"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_8"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
<LinearLayout
android:id="@+id/r_9"
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="vertical"
android:visibility="gone">
<FrameLayout
android:id="@+id/dv_9"
android:layout_width="match_parent"
android:layout_height="1dp"
android:background="#33FFFFFF"/>
<LinearLayout
android:layout_width="match_parent"
android:layout_height="0dp"
android:layout_weight="1"
android:orientation="horizontal"
android:gravity="center_vertical">
<ImageView
android:id="@+id/lg_9"
android:layout_width="22dp"
android:layout_height="22dp"
android:src="@drawable/logo_iz"
android:scaleType="fitCenter"/>
<TextView
android:id="@+id/ix_9"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_marginLeft="3dp"
android:text=""
android:textColor="#FFFFFF"
android:textSize="10sp"
android:textStyle="bold"
android:visibility="gone"/>
<FrameLayout
android:layout_width="0dp"
android:layout_height="match_parent"
android:layout_weight="1"
android:layout_marginLeft="8dp">
<TextView
android:id="@+id/v_9"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:text="-"
android:textColor="#FFFFFF"
android:textStyle="bold"
android:maxLines="1"
android:autoSizeTextType="uniform"
android:autoSizeMinTextSize="8sp"
android:autoSizeMaxTextSize="20sp"
android:gravity="center_vertical|end"/>
<ImageView
android:id="@+id/bl_9"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitEnd"
android:visibility="gone"/>
</FrameLayout>
</LinearLayout>
</LinearLayout>
</LinearLayout>
</ViewFlipper>
<TextView
android:id="@+id/dots"
android:layout_width="wrap_content"
android:layout_height="wrap_content"
android:layout_gravity="bottom|center_horizontal"
android:padding="6dp"
android:text="●  ○"
android:textColor="#CCFFFFFF"
android:textSize="9sp"/>
<ImageView
android:id="@+id/glow"
android:layout_width="match_parent"
android:layout_height="match_parent"
android:scaleType="fitXY"
android:visibility="gone"/>
</FrameLayout>
</FrameLayout>
EOF

cat > app/src/main/java/com/bal/widget/MainActivity.java <<'EOF'
package com.bal.widget;

import android.Manifest;
import android.app.Activity;
import android.appwidget.AppWidgetManager;
import android.content.ComponentName;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.util.ArrayList;

public class MainActivity extends Activity {
    LinearLayout box;
    TextView t;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        ScrollView sv = new ScrollView(this);
        box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setPadding(48, 96, 48, 48);
        t = new TextView(this);
        t.setTextSize(17);
        box.addView(t);
        sv.addView(box);
        setContentView(sv);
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
        String[] nm = new String[]{"ایران زمین", "ملی", "ملت"};
        String msg = "";
        for (int k = 0; k < 3; k++) {
            String bk = Core.BANKS[k];
            msg += nm[k] + "\n";
            ArrayList<String> ac = Core.accts(this, bk);
            if (ac.isEmpty()) msg += "پیامکی از این بانک پیدا نشد\n";
            for (String a : ac) {
                msg += Core.fmt(Core.accVal(this, bk, a)) + "  |  ";
                msg += Core.accInfo(this, bk, a) + "\n";
            }
            msg += "\n";
        }
        msg += "طلا ۱۸: " + Core.fmt(Core.get(this, "g")) + "\n\n";
        msg += "برای تغییر رنگ، اطلاعات نمایشی و شماره حساب‌ها، ";
        msg += "دکمه‌ی تنظیمات ویجت را بزنید.";
        t.setText(msg);
        while (box.getChildCount() > 1) {
            box.removeViewAt(1);
        }
        Button rs = new Button(this);
        rs.setText("پاک‌کردن مقادیر ذخیره‌شده و خواندن دوباره");
        rs.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Core.clearAll(MainActivity.this);
                refresh();
            }
        });
        box.addView(rs);
        AppWidgetManager am = AppWidgetManager.getInstance(this);
        ComponentName cn = new ComponentName(this, Core.Widget.class);
        int[] ids = am.getAppWidgetIds(cn);
        int n = 0;
        for (int id : ids) {
            n++;
            final int wid = id;
            Button bt = new Button(this);
            bt.setText("تنظیمات ویجت " + Core.digits(String.valueOf(n)));
            bt.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    Intent in = new Intent(MainActivity.this, ConfigActivity.class);
                    in.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, wid);
                    startActivity(in);
                }
            });
            box.addView(bt);
        }
    }
}
EOF

cat > app/src/main/java/com/bal/widget/ConfigActivity.java <<'EOF'
package com.bal.widget;

import android.Manifest;
import android.app.Activity;
import android.appwidget.AppWidgetManager;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.ScrollView;
import android.widget.TextView;
import java.util.ArrayList;

public class ConfigActivity extends Activity {
    int wid;
    CheckBox[] cb = new CheckBox[6];
    RadioGroup rg;
    LinearLayout[] boxes = new LinearLayout[3];
    TextView[] cnt = new TextView[3];
    ArrayList<ArrayList<EditText>> fields = new ArrayList<ArrayList<EditText>>();

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        setResult(RESULT_CANCELED);
        Intent it = getIntent();
        wid = it.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0);
        try {
            int g = checkSelfPermission(Manifest.permission.READ_SMS);
            if (g == PackageManager.PERMISSION_GRANTED) Core.scan(this);
        } catch (Exception e) {
        }
        SharedPreferences w = getSharedPreferences("w", 0);
        SharedPreferences cfg = getSharedPreferences("cfg", 0);
        int mask = w.getInt("m" + wid, 63);
        int col = w.getInt("c" + wid, 0);
        ScrollView sv = new ScrollView(this);
        LinearLayout ll = new LinearLayout(this);
        ll.setOrientation(LinearLayout.VERTICAL);
        ll.setPadding(48, 96, 48, 48);
        sv.addView(ll);
        TextView h1 = new TextView(this);
        h1.setText("اطلاعات نمایش‌داده‌شده");
        h1.setTextSize(19);
        ll.addView(h1);
        String[] names = new String[]{
                "موجودی حساب ایران زمین",
                "موجودی حساب ملی",
                "موجودی حساب ملت",
                "مجموع نقدینگی (حداقل دو حساب)",
                "قیمت طلای ۱۸ عیار",
                "قیمت دلار"};
        CompoundButton.OnCheckedChangeListener lis =
                new CompoundButton.OnCheckedChangeListener() {
                    @Override
                    public void onCheckedChanged(CompoundButton v, boolean on) {
                        upd();
                    }
                };
        for (int k = 0; k < 6; k++) {
            cb[k] = new CheckBox(this);
            cb[k].setText(names[k]);
            cb[k].setChecked((mask & (1 << k)) != 0);
            if (k < 3) cb[k].setOnCheckedChangeListener(lis);
            ll.addView(cb[k]);
        }
        upd();
        TextView h3 = new TextView(this);
        h3.setText("\nشماره حساب‌ها");
        h3.setTextSize(19);
        ll.addView(h3);
        TextView hint = new TextView(this);
        String ht = "برای هر بانک، تعداد حساب‌ها و شماره‌ی هرکدام را همان‌طور که ";
        ht += "در متن پیامک آمده وارد کنید. برای هر شماره، آخرین پیامک آن نمایش ";
        ht += "داده می‌شود. اگر تعداد را صفر کنید، مجموع همه‌ی حساب‌های ";
        ht += "شناسایی‌شده‌ی آن بانک نشان داده می‌شود. بانک یا حسابی که ";
        ht += "پیامک ندارد یا مانده‌اش صفر است، در ویجت نمایش داده نمی‌شود.";
        hint.setText(ht);
        ll.addView(hint);
        String[] bn = new String[]{"ایران زمین", "ملی", "ملت"};
        for (int k = 0; k < 3; k++) {
            final int kk = k;
            fields.add(new ArrayList<EditText>());
            TextView th = new TextView(this);
            th.setText("\n" + bn[k]);
            th.setTextSize(17);
            ll.addView(th);
            LinearLayout row = new LinearLayout(this);
            row.setOrientation(LinearLayout.HORIZONTAL);
            Button minus = new Button(this);
            minus.setText("−");
            Button plus = new Button(this);
            plus.setText("+");
            cnt[k] = new TextView(this);
            minus.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    delField(kk);
                }
            });
            plus.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    addField(kk, "");
                }
            });
            row.addView(minus);
            row.addView(cnt[k]);
            row.addView(plus);
            ll.addView(row);
            boxes[k] = new LinearLayout(this);
            boxes[k].setOrientation(LinearLayout.VERTICAL);
            ll.addView(boxes[k]);
            ArrayList<String> saved;
            if (cfg.contains("accs:" + Core.BANKS[k])) {
                saved = Core.wantedRaw(this, Core.BANKS[k]);
            } else {
                saved = Core.accts(this, Core.BANKS[k]);
            }
            for (String s : saved) addField(k, s);
            showCount(k);
        }
        upd();
        TextView h2 = new TextView(this);
        h2.setText("\nرنگ پس‌زمینه");
        h2.setTextSize(19);
        ll.addView(h2);
        String[] cn = new String[]{
                "شیشه‌ای سفید", "شیشه‌ای تیره", "آبی", "سبز",
                "بنفش", "قرمز", "مشکی"};
        rg = new RadioGroup(this);
        for (int k = 0; k < cn.length; k++) {
            RadioButton rb = new RadioButton(this);
            rb.setText(cn[k]);
            rb.setId(100 + k);
            rg.addView(rb);
        }
        rg.check(100 + col);
        ll.addView(rg);
        Button ok = new Button(this);
        ok.setText("ذخیره");
        ok.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                save();
            }
        });
        ll.addView(ok);
        setContentView(sv);
    }

    void showCount(int k) {
        int n = fields.get(k).size();
        cnt[k].setText("  تعداد حساب‌ها: " + Core.digits(String.valueOf(n)) + "  ");
        upd();
    }

    void addField(int k, String text) {
        EditText e = new EditText(this);
        e.setSingleLine(true);
        e.setText(text);
        e.setHint("شماره حساب، مثلاً 500-820-995050-1");
        boxes[k].addView(e);
        fields.get(k).add(e);
        showCount(k);
    }

    void delField(int k) {
        int n = fields.get(k).size();
        if (n == 0) return;
        EditText e = fields.get(k).remove(n - 1);
        boxes[k].removeView(e);
        showCount(k);
    }

    void upd() {
        if (cb[3] == null) return;
        int n = 0;
        for (int k = 0; k < 3; k++) {
            if (cb[k] == null || !cb[k].isChecked()) continue;
            int f = 0;
            if (k < fields.size()) f = fields.get(k).size();
            if (f > 0) {
                n += f;
            } else {
                n += Core.accts(this, Core.BANKS[k]).size();
            }
        }
        if (n < 2) {
            cb[3].setChecked(false);
            cb[3].setEnabled(false);
        } else {
            cb[3].setEnabled(true);
        }
    }

    void save() {
        int mask = 0;
        for (int k = 0; k < 6; k++) {
            if (cb[k].isChecked()) mask |= (1 << k);
        }
        mask = Core.fixMask(mask);
        int col = rg.getCheckedRadioButtonId() - 100;
        if (col < 0) col = 0;
        SharedPreferences.Editor e = getSharedPreferences("w", 0).edit();
        e.putInt("m" + wid, mask);
        e.putInt("c" + wid, col);
        e.apply();
        SharedPreferences.Editor ce = getSharedPreferences("cfg", 0).edit();
        for (int k = 0; k < 3; k++) {
            String joined = "";
            for (EditText et : fields.get(k)) {
                String s = et.getText().toString().trim();
                if (s.length() == 0) continue;
                if (joined.length() > 0) joined += "\n";
                joined += s;
            }
            ce.putString("accs:" + Core.BANKS[k], joined);
        }
        ce.apply();
        Core.render(this);
        Core.startSvc(this);
        Intent r = new Intent();
        r.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, wid);
        setResult(RESULT_OK, r);
        finish();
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
import android.graphics.Bitmap;
import android.graphics.BlurMaskFilter;
import android.graphics.Canvas;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.SweepGradient;
import android.graphics.Typeface;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.IBinder;
import android.provider.Telephony;
import android.telephony.SmsMessage;
import android.view.View;
import android.widget.RemoteViews;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Core {
    static final String PAGE = "https://matisagoldgallery.com/tablo";
    static final String UA = "Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 "
            + "Chrome/120 Mobile Safari/537.36";
    static final String ACT = "com.bal.widget.REFRESH";
    static final String ACT_PAGE = "com.bal.widget.PAGE";
    static final String ACT_REVEAL = "com.bal.widget.REVEAL";
    static final String[] BANKS = new String[]{"iz", "me", "ml"};
    static final int[] BG = new int[]{
            R.drawable.bg0, R.drawable.bg1, R.drawable.bg2, R.drawable.bg3,
            R.drawable.bg4, R.drawable.bg5, R.drawable.bg6};

    static class Rec {
        String bank;
        String acct;
        long v;
        String addr;
        String snip;
        long ts;
    }

    static String clean(String s) {
        StringBuilder b = new StringBuilder();
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c >= '\u06F0' && c <= '\u06F9') {
                b.append((char) ('0' + (c - '\u06F0')));
            } else if (c >= '\u0660' && c <= '\u0669') {
                b.append((char) ('0' + (c - '\u0660')));
            } else if (c == '\u064A') {
                b.append('\u06CC');
            } else if (c == '\u0643') {
                b.append('\u06A9');
            } else if (c == '\u200E' || c == '\u200F') {
                continue;
            } else if (c >= '\u202A' && c <= '\u202E') {
                continue;
            } else if (c >= '\u2066' && c <= '\u2069') {
                continue;
            } else {
                b.append(c);
            }
        }
        return b.toString();
    }

    static boolean isMove(String t) {
        return t.contains("\u0628\u0631\u062F\u0627\u0634\u062A")
                || t.contains("\u0648\u0627\u0631\u06CC\u0632");
    }

    static Rec parse(String addr, String body) {
        if (body == null) return null;
        String t = clean(body);
        String a = "";
        if (addr != null) a = addr.toLowerCase(Locale.ROOT);
        String word = "\u0645\u0627\u0646\u062F\u0647";
        String rb = word + "[^0-9]*([0-9][0-9,\u066C\u060C]*)";
        Matcher mb = Pattern.compile(rb).matcher(t);
        if (!mb.find()) return null;
        Matcher mi = Pattern.compile("\\d+-\\d+-\\d+-\\d+").matcher(t);
        String ra = "\u062D\u0633\u0627\u0628[^0-9]{0,3}(\\d+)";
        Matcher ma = Pattern.compile(ra).matcher(t);
        boolean hasIz = mi.find();
        boolean hasAcc = ma.find();
        String melli = "\u0628\u0627\u0646\u06A9 \u0645\u0644\u06CC";
        String bank = null;
        String acct = "0";
        if (a.contains("izbank")) {
            bank = "iz";
            if (hasIz) acct = mi.group();
        } else if (a.contains("30009417")) {
            bank = "me";
            if (hasAcc) acct = ma.group(1);
        } else if (a.contains("mellat")) {
            bank = "ml";
            if (hasAcc) acct = ma.group(1);
        }
        if (bank == null) return null;
        String ds = mb.group(1).replaceAll("[^0-9]", "");
        if (ds.isEmpty()) return null;
        Rec r = new Rec();
        r.bank = bank;
        r.acct = acct;
        r.v = Math.round(Long.parseLong(ds) / 10.0);
        r.addr = (addr == null) ? "" : addr;
        String sn = t.replace('\n', ' ').replace('\r', ' ');
        if (sn.length() > 50) sn = sn.substring(0, 50);
        r.snip = sn;
        r.ts = System.currentTimeMillis();
        return r;
    }

    static String desc(Rec r) {
        java.text.SimpleDateFormat f =
                new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.US);
        String d = f.format(new java.util.Date(r.ts));
        return r.addr + " | " + d + " | " + r.acct + " | " + r.snip;
    }

    static void save(Context c, Rec r) {
        SharedPreferences sp = c.getSharedPreferences("b", 0);
        SharedPreferences.Editor ed = sp.edit();
        String k = r.bank + ":" + r.acct;
        ed.putLong("a:" + k, r.v);
        ed.putString("s:" + k, desc(r));
        if (r.ts >= sp.getLong("T:" + r.bank, 0)) {
            ed.putLong("T:" + r.bank, r.ts);
            ed.putLong("L:" + r.bank, r.v);
        }
        ed.apply();
    }

    static ArrayList<String> accts(Context c, String bank) {
        Map<String, ?> all = c.getSharedPreferences("b", 0).getAll();
        String pre = "a:" + bank + ":";
        ArrayList<String> l = new ArrayList<String>();
        for (String k : all.keySet()) {
            if (k.startsWith(pre)) l.add(k.substring(pre.length()));
        }
        Collections.sort(l);
        return l;
    }

    static ArrayList<String> entered(Context c, String bank) {
        String s = c.getSharedPreferences("w", 0).getString("acc_" + bank, "");
        ArrayList<String> l = new ArrayList<String>();
        for (String p : s.split("\n")) {
            String q = p.trim();
            if (q.length() > 0) l.add(q);
        }
        return l;
    }

    static String onlyDigits(String s) {
        return clean(s).replaceAll("[^0-9]", "");
    }

    static long lookup(Context c, String bank, String entered) {
        String e = onlyDigits(entered);
        if (e.length() < 3) return -1;
        for (String a : accts(c, bank)) {
            String d = onlyDigits(a);
            if (d.length() < 3) continue;
            if (d.endsWith(e) || e.endsWith(d)) return accVal(c, bank, a);
        }
        return -1;
    }

    static long accVal(Context c, String bank, String acct) {
        return c.getSharedPreferences("b", 0).getLong("a:" + bank + ":" + acct, -1);
    }

    static String accInfo(Context c, String bank, String acct) {
        return c.getSharedPreferences("b", 0).getString("s:" + bank + ":" + acct, "");
    }

    static void clearAll(Context c) {
        SharedPreferences sp = c.getSharedPreferences("b", 0);
        SharedPreferences.Editor ed = sp.edit();
        for (String k : sp.getAll().keySet()) {
            boolean old = k.startsWith("L:") || k.startsWith("T:");
            if (k.startsWith("a:") || k.startsWith("s:") || old) ed.remove(k);
        }
        ed.apply();
    }

    static String digits(String s) {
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

    static String fa(long v) {
        return digits(String.format(Locale.US, "%,d", v));
    }

    static String fa1(double v) {
        return digits(String.format(Locale.US, "%.1f", v));
    }

    static String fmt(long v) {
        if (v < 0) return "-";
        return fa(v);
    }

    static long get(Context c, String key) {
        return c.getSharedPreferences("b", 0).getLong(key, -1);
    }

    static long sum(Context c, String bank) {
        ArrayList<String> ac = accts(c, bank);
        if (ac.isEmpty()) return -1;
        long s = 0;
        for (String a : ac) s += accVal(c, bank, a);
        return s;
    }

    static long total(Context c) {
        long s = 0;
        boolean any = false;
        for (String bk : BANKS) {
            long v = sum(c, bk);
            if (v >= 0) {
                s += v;
                any = true;
            }
        }
        if (any) return s;
        return -1;
    }

    static void scan(Context c) {
        Uri u = Uri.parse("content://sms/inbox");
        String[] cols = new String[]{"address", "body", "date"};
        HashMap<String, Rec> found = new HashMap<String, Rec>();
        boolean readOk = false;
        try (Cursor cur = c.getContentResolver().query(
                u, cols, null, null, "date DESC LIMIT 1000")) {
            if (cur != null) readOk = true;
            while (cur != null && cur.moveToNext()) {
                Rec r = parse(cur.getString(0), cur.getString(1));
                if (r == null) continue;
                r.ts = cur.getLong(2);
                String fk = r.bank + ":" + r.acct;
                if (!found.containsKey(fk)) found.put(fk, r);
            }
        } catch (Exception e) {
            return;
        }
        if (!readOk) return;
        clearAll(c);
        for (Rec r : found.values()) {
            save(c, r);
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

    static int fixMask(int mask) {
        return mask;
    }

    static int heightDp(Context c, int id) {
        Bundle o = AppWidgetManager.getInstance(c).getAppWidgetOptions(id);
        int h = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110);
        if (h < 30) h = 110;
        return h;
    }

    static class Row {
        int logo;
        String idx;
        long v;
    }

    static void addRow(ArrayList<Row> out, int cap, int logo, String idx, long v) {
        if (out.size() >= cap) return;
        Row r = new Row();
        r.logo = logo;
        r.idx = idx;
        r.v = v;
        out.add(r);
    }

    static ArrayList<String> wantedRaw(Context c, String bank) {
        String s = c.getSharedPreferences("cfg", 0).getString("accs:" + bank, "");
        ArrayList<String> l = new ArrayList<String>();
        for (String p : s.split("\n")) {
            String q = p.trim();
            if (q.length() > 0) l.add(q);
        }
        return l;
    }

    static String nd(String s) {
        return clean(s).replaceAll("[^0-9]", "");
    }

    static long find(Context c, String bank, String want) {
        String w = nd(want);
        if (w.length() == 0) return -1;
        for (String a : accts(c, bank)) {
            String d = nd(a);
            boolean hit = d.equals(w) || (w.length() >= 3 && d.endsWith(w));
            if (hit) return accVal(c, bank, a);
        }
        return -1;
    }

    static ArrayList<Row> rows(Context c, int id) {
        SharedPreferences w = c.getSharedPreferences("w", 0);
        int mask = fixMask(w.getInt("m" + id, 63));
        int[] logos = new int[]{
                R.drawable.logo_iz, R.drawable.logo_melli, R.drawable.logo_mellat};
        ArrayList<Row> out = new ArrayList<Row>();
        boolean totOn = (mask & 8) != 0;
        int cap = totOn ? 9 : 10;
        long tsum = 0;
        int accRows = 0;
        for (int k = 0; k < 3; k++) {
            if ((mask & (1 << k)) == 0) continue;
            ArrayList<String> want = wantedRaw(c, BANKS[k]);
            ArrayList<Long> vals = new ArrayList<Long>();
            if (want.isEmpty()) {
                long v = sum(c, BANKS[k]);
                if (v > 0) vals.add(Long.valueOf(v));
            } else {
                for (String a : want) {
                    long v = find(c, BANKS[k], a);
                    if (v > 0) vals.add(Long.valueOf(v));
                }
            }
            for (int j = 0; j < vals.size(); j++) {
                long v = vals.get(j).longValue();
                tsum += v;
                accRows++;
                String ix = "";
                if (vals.size() >= 2) ix = digits(String.valueOf(j + 1));
                addRow(out, cap, logos[k], ix, v);
            }
        }
        if (totOn && accRows >= 2) {
            Row r = new Row();
            r.logo = R.drawable.logo_tot;
            r.idx = "";
            r.v = tsum;
            out.add(r);
        }
        return out;
    }

    static int widthDp(Context c, int id) {
        Bundle o = AppWidgetManager.getInstance(c).getAppWidgetOptions(id);
        int w = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250);
        if (w < 60) w = 250;
        return w;
    }

    static Bitmap blurText(String text, int wpx, int hpx) {
        Bitmap bm = Bitmap.createBitmap(wpx, hpx, Bitmap.Config.ARGB_8888);
        Canvas cv = new Canvas(bm);
        Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        p.setColor(0xFFFFFFFF);
        p.setTypeface(Typeface.DEFAULT_BOLD);
        float ts = hpx * 0.55f;
        p.setTextSize(ts);
        float tw = p.measureText(text);
        float maxw = wpx * 0.9f;
        if (tw > maxw) {
            ts = ts * maxw / tw;
            p.setTextSize(ts);
        }
        p.setTextAlign(Paint.Align.RIGHT);
        p.setMaskFilter(new BlurMaskFilter(Math.max(2f, ts * 0.2f),
                BlurMaskFilter.Blur.NORMAL));
        Paint.FontMetrics fm = p.getFontMetrics();
        float y = hpx / 2f - (fm.ascent + fm.descent) / 2f;
        cv.drawText(text, wpx - ts * 0.3f, y, p);
        return bm;
    }

    static PendingIntent act(Context c, int id, String action, int code) {
        Intent in = new Intent(c, Widget.class);
        in.setAction(action);
        in.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id);
        int fl = PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT;
        return PendingIntent.getBroadcast(c, id * 4 + code, in, fl);
    }

    static RemoteViews build(Context c, int id) {
        SharedPreferences w = c.getSharedPreferences("w", 0);
        int mask = fixMask(w.getInt("m" + id, 63));
        int col = w.getInt("c" + id, 0);
        if (col < 0 || col >= BG.length) col = 0;
        RemoteViews rv = new RemoteViews(c.getPackageName(), R.layout.widget);
        rv.setInt(R.id.card, "setBackgroundResource", BG[col]);
        ArrayList<Row> rs = rows(c, id);
        boolean g = (mask & 16) != 0;
        boolean d = (mask & 32) != 0;
        boolean p1 = g || d;
        boolean p2 = !rs.isEmpty();
        int page = w.getInt("pg" + id, 0);
        if (!p1) page = 1;
        if (!p2 && p1) page = 0;
        rv.setDisplayedChild(R.id.flip, page);
        rv.setViewVisibility(R.id.dots, (p1 && p2) ? View.VISIBLE : View.GONE);
        String dots = (page == 0) ? "\u25CF  \u25CB" : "\u25CB  \u25CF";
        rv.setTextViewText(R.id.dots, dots);
        rv.setViewVisibility(R.id.g_row, g ? View.VISIBLE : View.GONE);
        rv.setViewVisibility(R.id.d_row, d ? View.VISIBLE : View.GONE);
        rv.setViewVisibility(R.id.dv_p, (g && d) ? View.VISIBLE : View.GONE);
        rv.setTextViewText(R.id.v_g, fmt(get(c, "g")));
        long dl = get(c, "d");
        rv.setTextViewText(R.id.v_d, dl < 0 ? "-" : fa1(dl / 1000.0));
        long since = System.currentTimeMillis() - w.getLong("rev" + id, 0);
        boolean blur = since >= 8000;
        float s = c.getResources().getDisplayMetrics().density / 2f;
        int n = Math.max(1, rs.size());
        int rowH = Math.max(16, (heightDp(c, id) - 22) / n);
        int bw = Math.max(40, Math.round((widthDp(c, id) - 80) * s));
        int bh = Math.max(12, Math.round(rowH * s));
        int[] rowIds = new int[]{R.id.r_0, R.id.r_1, R.id.r_2, R.id.r_3, R.id.r_4, R.id.r_5, R.id.r_6, R.id.r_7, R.id.r_8, R.id.r_9};
        int[] dvs = new int[]{R.id.dv_0, R.id.dv_1, R.id.dv_2, R.id.dv_3, R.id.dv_4, R.id.dv_5, R.id.dv_6, R.id.dv_7, R.id.dv_8, R.id.dv_9};
        int[] lgs = new int[]{R.id.lg_0, R.id.lg_1, R.id.lg_2, R.id.lg_3, R.id.lg_4, R.id.lg_5, R.id.lg_6, R.id.lg_7, R.id.lg_8, R.id.lg_9};
        int[] ixs = new int[]{R.id.ix_0, R.id.ix_1, R.id.ix_2, R.id.ix_3, R.id.ix_4, R.id.ix_5, R.id.ix_6, R.id.ix_7, R.id.ix_8, R.id.ix_9};
        int[] vals = new int[]{R.id.v_0, R.id.v_1, R.id.v_2, R.id.v_3, R.id.v_4, R.id.v_5, R.id.v_6, R.id.v_7, R.id.v_8, R.id.v_9};
        int[] bls = new int[]{R.id.bl_0, R.id.bl_1, R.id.bl_2, R.id.bl_3, R.id.bl_4, R.id.bl_5, R.id.bl_6, R.id.bl_7, R.id.bl_8, R.id.bl_9};
        for (int k = 0; k < rowIds.length; k++) {
            if (k < rs.size()) {
                Row r = rs.get(k);
                rv.setViewVisibility(rowIds[k], View.VISIBLE);
                rv.setViewVisibility(dvs[k], k == 0 ? View.GONE : View.VISIBLE);
                rv.setImageViewResource(lgs[k], r.logo);
                boolean hasIx = r.idx.length() > 0;
                rv.setViewVisibility(ixs[k], hasIx ? View.VISIBLE : View.GONE);
                rv.setTextViewText(ixs[k], r.idx);
                if (blur) {
                    rv.setTextViewText(vals[k], "");
                    rv.setViewVisibility(bls[k], View.VISIBLE);
                    rv.setImageViewBitmap(bls[k], blurText(fmt(r.v), bw, bh));
                } else {
                    rv.setTextViewText(vals[k], fmt(r.v));
                    rv.setViewVisibility(bls[k], View.GONE);
                }
            } else {
                rv.setViewVisibility(rowIds[k], View.GONE);
            }
        }
        rv.setViewVisibility(R.id.glow, View.GONE);
        rv.setOnClickPendingIntent(R.id.p1, act(c, id, ACT, 1));
        rv.setOnClickPendingIntent(R.id.p2, act(c, id, ACT_REVEAL, 2));
        rv.setOnClickPendingIntent(R.id.dots, act(c, id, ACT_PAGE, 3));
        return rv;
    }

    static void render(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        ComponentName cn = new ComponentName(c, Widget.class);
        for (int id : m.getAppWidgetIds(cn)) {
            m.updateAppWidget(id, build(c, id));
        }
    }

    static Bitmap glow(int wdp, int hdp, float ang, float dens) {
        float s = dens / 2f;
        int w = Math.max(8, Math.round(wdp * s));
        int h = Math.max(8, Math.round(hdp * s));
        Bitmap bm = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888);
        Canvas cv = new Canvas(bm);
        Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        p.setStyle(Paint.Style.STROKE);
        int[] cols = new int[]{
                0x00FFFFFF, 0x00FFFFFF, 0x66FFFFFF, 0xE6FFFFFF, 0x00FFFFFF};
        float[] pos = new float[]{0f, 0.5f, 0.8f, 0.97f, 1f};
        SweepGradient sg = new SweepGradient(w / 2f, h / 2f, cols, pos);
        Matrix mx = new Matrix();
        mx.setRotate(ang, w / 2f, h / 2f);
        sg.setLocalMatrix(mx);
        p.setShader(sg);
        float rad = 24f * s;
        float sw = 3f * s;
        RectF r = new RectF(sw, sw, w - sw, h - sw);
        p.setStrokeWidth(sw * 3f);
        p.setAlpha(70);
        cv.drawRoundRect(r, rad, rad, p);
        p.setStrokeWidth(sw);
        p.setAlpha(255);
        cv.drawRoundRect(r, rad, rad, p);
        return bm;
    }

    static void frame(Context c, float ang) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        ComponentName cn = new ComponentName(c, Widget.class);
        float dens = c.getResources().getDisplayMetrics().density;
        for (int id : m.getAppWidgetIds(cn)) {
            Bitmap bm = glow(widthDp(c, id), heightDp(c, id), ang, dens);
            RemoteViews rv = new RemoteViews(c.getPackageName(), R.layout.widget);
            rv.setViewVisibility(R.id.glow, View.VISIBLE);
            rv.setImageViewBitmap(R.id.glow, bm);
            m.partiallyUpdateAppWidget(id, rv);
        }
    }

    static void refreshAnim(final Context c) throws Exception {
        final AtomicBoolean done = new AtomicBoolean(false);
        Thread f = new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    fetchPrices(c);
                } catch (Exception e) {
                }
                try {
                    scan(c);
                } catch (Exception e) {
                }
                done.set(true);
            }
        });
        f.start();
        long t0 = System.currentTimeMillis();
        int k = 0;
        try {
            while (true) {
                long el = System.currentTimeMillis() - t0;
                if (done.get() && el > 1500) break;
                if (el > 8000) break;
                frame(c, (k * 30) % 360);
                k++;
                Thread.sleep(100);
            }
        } catch (Exception e) {
            while (!done.get() && System.currentTimeMillis() - t0 < 8000) {
                Thread.sleep(100);
            }
        } finally {
            render(c);
        }
    }

    public static class Widget extends AppWidgetProvider {
        @Override
        public void onAppWidgetOptionsChanged(Context c, AppWidgetManager m,
                int id, Bundle o) {
            render(c);
        }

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

        @Override
        public void onReceive(Context c, Intent i) {
            String a = i.getAction();
            int id = i.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0);
            if (ACT.equals(a)) {
                final PendingResult pr = goAsync();
                final Context app = c.getApplicationContext();
                new Thread(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            refreshAnim(app);
                        } catch (Exception e) {
                        }
                        pr.finish();
                    }
                }).start();
            } else if (ACT_PAGE.equals(a)) {
                SharedPreferences w = c.getSharedPreferences("w", 0);
                int cur = w.getInt("pg" + id, 0);
                SharedPreferences.Editor ed = w.edit();
                ed.putInt("pg" + id, 1 - cur);
                ed.putLong("rev" + id, 0);
                ed.apply();
                render(c);
            } else if (ACT_REVEAL.equals(a)) {
                SharedPreferences w = c.getSharedPreferences("w", 0);
                long ts = w.getLong("rev" + id, 0);
                boolean on = System.currentTimeMillis() - ts < 8000;
                long nv = on ? 0 : System.currentTimeMillis();
                w.edit().putLong("rev" + id, nv).apply();
                render(c);
                if (!on) {
                    final PendingResult pr2 = goAsync();
                    final Context app2 = c.getApplicationContext();
                    new Thread(new Runnable() {
                        @Override
                        public void run() {
                            try {
                                Thread.sleep(8300);
                                render(app2);
                            } catch (Exception e) {
                            }
                            pr2.finish();
                        }
                    }).start();
                }
            } else {
                super.onReceive(c, i);
            }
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
                Rec r = parse(addr, body.toString());
                if (r != null) {
                    save(c, r);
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
                            try {
                                render(Svc.this);
                            } catch (Exception e) {
                            }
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

# ---- icons (small PNGs with transparent background, embedded) ----
base64 -d > app/src/main/res/drawable-nodpi/logo_iz.png <<'EOF'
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
0abLZDZeu3EAAAAASUVORK5CYII=
EOF
base64 -d > app/src/main/res/drawable-nodpi/logo_melli.png <<'EOF'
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
cxemzZnz4P8B3P6D8pAbupwAAAAASUVORK5CYII=
EOF
base64 -d > app/src/main/res/drawable-nodpi/logo_mellat.png <<'EOF'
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
EOF
base64 -d > app/src/main/res/drawable-nodpi/logo_tot.png <<'EOF'
iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAADxklEQVR42u2dS0hUURjHv3tGu5mj
F4J0zGY2itNMq7AwWhiCCbMOEZMig6IHtImI2rRx1y6I2vTSosSoXUKUFaVkQlCgNpNaCvls0cws
8jXeFm56LO7Vzr3nnHv/3/rIPef3+x73ODISIRB+Dk2FTfa3R831/FzN4aQGAS7BVlWK5gfoMsvQ
/AheJhGaX6HLIkMDeLEiGOCL3bMG8GKrgQG+2LNoAC+2Ghjgiz0jA3yxZ2WAL/bMDPDFnp0BvlgJ
DPDFSmCAL1YCA3yxEhjgi5XAgExsMGS/2CpggC9WAlqQ7C0I2e9sFTDAFyshT4ZNVu67QpsjDa4+
MzszQMNPD8nbgpD97lQBhrAq9wCEiwLQftxrQ6gA2SoA2e9uFaACBIcU94CfP1JENu4B5soSfX17
ieZGH3lGgCZL+wnFjlC4+hxpWsBy7fTQLZp4f5nIXFES+u9/3CVNC5oevk2pnhOUW8pay4q3UrTu
OgXyg7gH8Iz05Gsa7G6i+eyE5VqjvJbiiU7SiyIQwDPm02M01N1Imel+y7UFRgXtSHRRcagGAnjG
8kKaks+O0mzqgfVbhG5QtP4mlVQ1qz2EZX3/L422UGT3RVvDeTZ1n8bftZFp5pQZxNLfA2aS9yj5
/BgtL2Ys15ZUNVO0/gbl6QZaEM/ITPXR0JNGms98sVxbHNpD8UQXFRgVEMB1OGfHabC7idKTvZZr
NxZFKJ7oJKO8FgJ4Rm4xQ6me4zTz6a7l2kB+kKrqrlEo3goBPMM0czQ+0EbfPl61fsPQAhSpPk+l
0RYI4Bl6UYS2VB6webl7Q3MjDyGAJ/xYQztt2BSyBf/zy9O0kluAAMBXXIAeDFNs/x2b8HuVgK+M
AD0YXs38wjKb8E8pAV8JAV6GL70APbjN0/ClFrAKv8PT8P8QINN3qXkdvpQfSfot86UUoAfLabvd
nj/Vpzx8qQSswu8gvXCrPfgvTioPXxoBfoX/jwBRgzi886xv4P/NOE+ONLC3DaNsL+06+IHbY8f6
LtD30cdoQX4OZlUiCOfaDypA1rcgVIE72Y8KwD0AwdZaMgh+7Ueae8DIqzOoAFSB+9lvawZAgnPw
MYRVeQtCFTiT/WuqAEjgDx8tSLWLGKqAPyPm9AMA34EWBAn8mDC3Hwj4HIcwJPw/AyZ6A36Gz+01
1I8SeJ2ZybYhP8HnfhHzgwTeZ3QMmNe+e86p5GKqbdhL8B2tAC9UgxtJxLxyEFX3jH9pLjhZhGam
LDJEVqgUrUGUCBlao3S92WkZss0jJYbjeqXgl4UIhOzxC6m0z8sXLB6OAAAAAElFTkSuQmCC
EOF
base64 -d > app/src/main/res/drawable-nodpi/gold_bars.png <<'EOF'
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
P/43q30p+fLuthEAAAAASUVORK5CYII=
EOF


# ---- Vazirmatn font (optional: if the download fails, the default font is used) ----
F=app/src/main/res/font/vazirmatn.ttf
mkdir -p app/src/main/res/font
OK=0
for U in \
  "https://cdn.jsdelivr.net/npm/vazirmatn@33.0.3/fonts/ttf/Vazirmatn-Bold.ttf" \
  "https://raw.githubusercontent.com/rastikerdar/vazirmatn/master/fonts/ttf/Vazirmatn-Bold.ttf" \
  "https://cdn.jsdelivr.net/gh/rastikerdar/vazirmatn@master/fonts/ttf/Vazirmatn-Bold.ttf" \
  "https://github.com/rastikerdar/vazirmatn/raw/master/fonts/ttf/Vazirmatn-Bold.ttf" \
  "https://unpkg.com/vazirmatn@33.0.3/fonts/ttf/Vazirmatn-Bold.ttf"
do
  if curl -fsSL --max-time 60 -o "$F" "$U"; then
    H=$(head -c4 "$F" | od -An -tx1 | tr -d ' \n')
    if [ "$H" = "00010000" ]; then OK=1; break; fi
  fi
done
if [ "$OK" != "1" ]; then
  (sudo apt-get update -qq && sudo apt-get install -y -qq fonts-vazirmatn) >/dev/null 2>&1 || true
  G=$(find /usr/share/fonts -iname '*vazirmatn*.ttf' 2>/dev/null | grep -i bold | head -1 || true)
  if [ -z "$G" ]; then
    G=$(find /usr/share/fonts -iname '*vazirmatn*.ttf' 2>/dev/null | head -1 || true)
  fi
  if [ -n "$G" ]; then
    cp "$G" "$F"
    H=$(head -c4 "$F" | od -An -tx1 | tr -d ' \n')
    if [ "$H" = "00010000" ]; then OK=1; fi
  fi
fi
if [ "$OK" = "1" ]; then
  echo "FONT OK"
  sed -i 's|^android:textColor=.*$|&\nandroid:fontFamily="@font/vazirmatn"|' app/src/main/res/layout/widget.xml
else
  echo "FONT DOWNLOAD FAILED - using default font"
  rm -f "$F"
  rmdir app/src/main/res/font
fi
