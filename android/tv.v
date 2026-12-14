// Copyright(C) 2019-2022 Lars Pontoppidan. All rights reserved.
// Use of this source code is governed by an MIT license file distributed with this software package
module android

import regex

// apply_android_tv_manifest adds the manifest entries an Android TV app needs
// to be offered by the TV launcher. `banner_ref` is the drawable the launcher
// shows for the app; pass an empty string to leave the banner attribute out.
// Entries the manifest already declares are kept as they are, so the function
// is idempotent and a hand-written manifest keeps its own choices.
pub fn apply_android_tv_manifest(manifest string, banner_ref string) string {
	mut result := manifest
	if !result.contains('android.software.leanback') {
		result = result.replace_once('<application', '\t<uses-feature android:name="android.software.leanback" android:required="false"/>\n\t<application')
	}
	if !result.contains('android.hardware.touchscreen') {
		result = result.replace_once('<application', '\t<uses-feature android:name="android.hardware.touchscreen" android:required="false"/>\n\t<application')
	}
	if !result.contains('android.intent.category.LEANBACK_LAUNCHER') {
		if re := regex.regex_opt(r'([ \t]*)<category\s+android:name\s*=\s*"android\.intent\.category\.LAUNCHER"\s*/?>') {
			_, end := re.match_string(result)
			if end >= 0 && re.groups.len >= 2 {
				indent := result[re.groups[0]..re.groups[1]]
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
