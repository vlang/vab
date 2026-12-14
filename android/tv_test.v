module android

const tv_test_manifest = '<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
	<application android:label="TV">
		<activity android:name="io.v.android.VActivity" android:exported="true">
			<intent-filter>
				<action android:name="android.intent.action.MAIN"/>
				<category android:name="android.intent.category.LAUNCHER"/>
			</intent-filter>
		</activity>
	</application>
</manifest>'

fn test_apply_android_tv_manifest_adds_tv_entries() {
	tv := apply_android_tv_manifest(tv_test_manifest, '@drawable/banner')
	assert tv.starts_with('<?xml')
	assert tv.contains('android.software.leanback')
	assert tv.contains('android.hardware.touchscreen')
	launcher := tv.index('android.intent.category.LAUNCHER') or { -1 }
	leanback := tv.index('android.intent.category.LEANBACK_LAUNCHER') or { -1 }
	assert launcher >= 0
	assert leanback > launcher
	assert tv.contains('android:banner="@drawable/banner"')
	assert tv.contains('android:screenOrientation="landscape"')
}

fn test_apply_android_tv_manifest_is_idempotent() {
	once := apply_android_tv_manifest(tv_test_manifest, '@drawable/banner')
	twice := apply_android_tv_manifest(once, '@drawable/banner')
	assert twice == once
}

fn test_apply_android_tv_manifest_without_banner() {
	tv := apply_android_tv_manifest(tv_test_manifest, '')
	assert tv.contains('android:banner') == false
}

fn test_apply_android_tv_only_manifest() {
	tv := apply_android_tv_manifest(tv_test_manifest, '@drawable/banner')
	only := apply_android_tv_only_manifest(tv)
	assert only.contains('android.software.leanback" android:required="true"')
	assert only.contains('<category android:name="android.intent.category.LEANBACK_LAUNCHER"/>')
	assert only.contains('android.intent.category.LAUNCHER') == false
	assert only.count('<category') == 1
	assert apply_android_tv_only_manifest(only) == only
}
