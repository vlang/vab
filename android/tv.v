// Copyright(C) 2019-2022 Lars Pontoppidan. All rights reserved.
// Use of this source code is governed by an MIT license file distributed with this software package
module android

// apply_android_tv_manifest adds the manifest entries an Android TV app needs
// to be offered by the TV launcher. `banner_ref` is the drawable the launcher
// shows for the app; pass an empty string to leave the banner attribute out.
// Entries the manifest already declares are kept as they are, so the function
// is idempotent and a hand-written manifest keeps its own choices.
pub fn apply_android_tv_manifest(manifest string, banner_ref string) string {
	mut result := manifest
	if !result.contains('android.software.leanback') {
		result = result.replace_once('<application', '<uses-feature android:name="android.software.leanback" android:required="false"/>\n\t<application')
	}
	if !result.contains('android.hardware.touchscreen') {
		result = result.replace_once('<application', '<uses-feature android:name="android.hardware.touchscreen" android:required="false"/>\n\t<application')
	}
	if !result.contains('android.intent.category.LEANBACK_LAUNCHER') {
		launcher := result.index('android.intent.category.LAUNCHER') or { -1 }
		if launcher >= 0 {
			mut tag_start := launcher
			for tag_start > 0 && result[tag_start] != `<` {
				tag_start--
			}
			mut indent_start := tag_start
			for indent_start > 0 && (result[indent_start - 1] == ` ` || result[indent_start - 1] == `\t`) {
				indent_start--
			}
			gt := result[launcher..].index_u8(`>`)
			if gt >= 0 {
				indent := result[indent_start..tag_start]
				end := launcher + gt + 1
				result = result[..end] + '\n' + indent +
					'<category android:name="android.intent.category.LEANBACK_LAUNCHER"/>' + result[end..]
			}
		}
	}
	mut attrs := ''
	if banner_ref != '' && !result.contains('android:banner') {
		attrs += '\n\t\t\tandroid:banner="${banner_ref}"'
	}
	if !result.contains('android:screenOrientation') {
		attrs += '\n\t\t\tandroid:screenOrientation="landscape"'
	}
	if attrs != '' {
		activity_pos := result.index('<activity') or { -1 }
		if activity_pos >= 0 {
			gt := result[activity_pos..].index_u8(`>`)
			if gt >= 0 {
				cut := activity_pos + gt
				result = result[..cut] + attrs + result[cut..]
			}
		}
	}
	return result
}

// apply_android_tv_only_manifest turns a manifest prepared for Android TV into
// a TV-only one: the leanback feature becomes required and the phone launcher
// category is removed, so stores only offer the app on TV devices. Run it after
// apply_android_tv_manifest.
pub fn apply_android_tv_only_manifest(manifest string) string {
	mut result := manifest.replace('android:name="android.software.leanback" android:required="false"',
		'android:name="android.software.leanback" android:required="true"')
	launcher := result.index('android.intent.category.LAUNCHER') or { -1 }
	if launcher >= 0 {
		mut tag_start := launcher
		for tag_start > 0 && result[tag_start] != `<` {
			tag_start--
		}
		mut line_start := tag_start
		for line_start > 0 && (result[line_start - 1] == ` ` || result[line_start - 1] == `\t`) {
			line_start--
		}
		gt := result[launcher..].index_u8(`>`)
		if gt >= 0 {
			mut line_end := launcher + gt + 1
			if line_end < result.len && result[line_end] == `\r` {
				line_end++
			}
			if line_end < result.len && result[line_end] == `\n` {
				line_end++
			}
			result = result[..line_start] + result[line_end..]
		}
	}
	return result
}
