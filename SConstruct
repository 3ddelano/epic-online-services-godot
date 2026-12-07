#!/usr/bin/env python
import filecmp
import json
import os
import plistlib
import re
import shutil
import subprocess

ARGUMENTS.setdefault("ios_min_version", "15.0")
ARGUMENTS.setdefault("macos_deployment_target", "10.13")
env = SConscript("godot-cpp/SConstruct")

# Expose the godot-cpp API version to the C++ sources, so they can stay
# compatible with both godot-cpp 4.2 (the submodule, used for every platform
# except Android) and godot-cpp 4.5 (Android only, for 16 KB page support,
# see issue #70). Android builds therefore require Godot 4.5+.
with open("godot-cpp/gdextension/extension_api.json") as _api_file:
	_api_header = json.load(_api_file)["header"]
env.Append(CPPDEFINES=[
	("GODOT_CPP_VERSION_MAJOR", _api_header["version_major"]),
	("GODOT_CPP_VERSION_MINOR", _api_header["version_minor"]),
])
lib_name = "libeosg"
plugin_bin_folder = "sample/addons/epic-online-services-godot/bin"

eos_sdk_folder = "thirdparty/eos-sdk/SDK/"


env.Append(CPPPATH=["src/", eos_sdk_folder + "Include/"])
sources = Glob("src/*.cpp") + Glob("src/gen/unity_*.cpp")
platform = env["platform"]
build_target = env["target"]


def copy_file(from_path, to_path):
	if not os.path.exists(os.path.dirname(to_path)):
		os.makedirs(os.path.dirname(to_path))
	if os.path.exists(to_path) and filecmp.cmp(from_path, to_path, shallow=False):
		return
	temp_path = to_path + ".tmp"
	shutil.copyfile(from_path, temp_path)
	shutil.copymode(from_path, temp_path)
	os.replace(temp_path, to_path)

def copy_folder(from_path, to_path):
	if not os.path.exists(to_path):
		os.makedirs(to_path)
	shutil.rmtree(to_path, ignore_errors=True)
	shutil.copytree(from_path, to_path)

def write_framework_info_plist(framework_folder, name):
	with open(plugin_bin_folder + "/../plugin.cfg") as plugin_cfg:
		version = re.search(r'^version\s*=\s*"([^"]+)"', plugin_cfg.read(), re.M).group(1)
	os.makedirs(framework_folder + "/Resources", exist_ok=True)
	with open(framework_folder + "/Resources/Info.plist", "wb") as plist_file:
		plistlib.dump({
			"CFBundleExecutable": name,
			"CFBundleIdentifier": "com.3ddelano.eosg." + name.replace("_", "-"),
			"CFBundleInfoDictionaryVersion": "6.0",
			"CFBundleName": name,
			"CFBundlePackageType": "FMWK",
			"CFBundleShortVersionString": version,
			"CFBundleSupportedPlatforms": ["MacOSX"],
			"CFBundleVersion": version,
			"LSMinimumSystemVersion": genv["macos_deployment_target"],
		}, plist_file)

def extract_eos_android_libraries():
	libs_path = eos_sdk_folder + "Bin/Android/static-stdc++/libs/"
	aar_file = eos_sdk_folder + "Bin/Android/static-stdc++/aar/eossdk-StaticSTDC-release.aar"
	zip_file = libs_path + "eos-sdk.zip"
	
	shutil.rmtree(libs_path, ignore_errors=True)
	
	copy_file(aar_file, zip_file)
	
	copy_file(aar_file, plugin_bin_folder + "/android/eossdk-StaticSTDC-release.aar")
	
	if not os.path.exists(libs_path + "extracted"):
		os.makedirs(libs_path + "extracted")

	shutil.unpack_archive(zip_file, libs_path + "extracted")

	for folder in os.listdir(libs_path + "extracted/jni"):
		shutil.copytree(libs_path + "extracted/jni/" + folder, libs_path + folder)
	
	shutil.rmtree(libs_path + "extracted", ignore_errors=True)
	
	os.remove(zip_file)


genv = env
def on_complete(target, source, env):
	if platform == "windows":
		shutil.rmtree(plugin_bin_folder + "/windows/x64", ignore_errors=True)
		shutil.copytree(eos_sdk_folder + "Bin/x64", plugin_bin_folder + "/windows/x64")
		copy_file(eos_sdk_folder + "Bin/EOSSDK-Win64-Shipping.dll", plugin_bin_folder + "/windows/EOSSDK-Win64-Shipping.dll")
	
	elif platform == "linux":
		so_variant = "LinuxArm64" if genv["arch"] == "arm64" else "Linux"
		copy_file(eos_sdk_folder + f"Bin/libEOSSDK-{so_variant}-Shipping.so", plugin_bin_folder + f"/linux/libEOSSDK-{so_variant}-Shipping.so")
	
	elif platform == "macos":
		framework_folder = plugin_bin_folder + f"/macos/{lib_name}.{platform}.{build_target}.framework"
		copy_file(eos_sdk_folder + "Bin/libEOSSDK-Mac-Shipping.dylib", framework_folder + f"/libEOSSDK-Mac-Shipping.dylib")
		lib_path = f"{framework_folder}/{lib_name}.{platform}.{build_target}"
		write_framework_info_plist(framework_folder, f"{lib_name}.{platform}.{build_target}")
		print(f"Updating libEOSSDK-Mac-Shipping.dylib path in {lib_path}")
		result = subprocess.call(["install_name_tool", "-change", "@rpath/libEOSSDK-Mac-Shipping.dylib", "@loader_path/libEOSSDK-Mac-Shipping.dylib", lib_path])
		if result == 0 and shutil.which("codesign"):
			result = subprocess.call(["codesign", "--sign", "-", "--force", framework_folder])
		return result



env.Append(LIBPATH=[eos_sdk_folder + "Lib/"])
env.Append(LIBPATH=[eos_sdk_folder + "Bin/"])
if env["platform"] == "windows":
	if env.get("is_msvc", False):
		env["CCFLAGS"] = ["/Z7" if flag == "/Zi" else flag for flag in env["CCFLAGS"]]
	env.Append(LIBS=["EOSSDK-Win64-Shipping"])

elif env["platform"] == "linux":
	env.Append(LINKFLAGS=["-static-libgcc", "-static-libstdc++"])
	if env["arch"] == "arm64":
		env.Append(LIBS=["EOSSDK-LinuxArm64-Shipping"])
	else:
		env.Append(LIBS=["EOSSDK-Linux-Shipping"])

elif env["platform"] == "macos":
	env.Append(LIBS=["EOSSDK-Mac-Shipping"])

elif env["platform"] == "ios":
	if env["arch"] != "arm64":
		raise Exception("Only arm64 is supported on iOS.")
	copy_folder(eos_sdk_folder + "Bin/IOS/EOSSDK.xcframework", plugin_bin_folder + "/ios/EOSSDK.xcframework")
	
	env.Append(ENV={'IPHONEOS_DEPLOYMENT_TARGET': '15.0'})

	ios_slice = "ios-arm64-simulator" if env["ios_simulator"] else "ios-arm64"
	sources += Glob("src/ios/*.mm")
	env.Append(CCFLAGS=["-F", f"{plugin_bin_folder}/ios/EOSSDK.xcframework/{ios_slice}"])
	env.Append(LINKFLAGS=[
		"-F", f"{plugin_bin_folder}/ios/EOSSDK.xcframework/{ios_slice}",
		'-framework', 'AuthenticationServices',
		'-framework', 'CoreFoundation',
		'-framework', 'Foundation',
		'-framework', 'UIKit',
		'-lobjc',
		'-framework', 'EOSSDK',
	])
	

elif env["platform"] == "android":
	eos_android_arch = "arm64-v8a"
	if env["arch"] == "x86_64":
		eos_android_arch = "x86_64"
		
	extract_eos_android_libraries()
	
	env.Append(LIBPATH=[eos_sdk_folder + "Bin/Android/static-stdc++/libs/" + eos_android_arch + "/"]) 
	env.Append(LIBS=["EOSSDK"])
	# Google Play requires 16 KB page-size support (default since NDK r28; explicit for safety)
	env.Append(LINKFLAGS=["-Wl,-z,max-page-size=16384", "-Wl,-z,common-page-size=16384"])


if env["platform"] == "macos":
	library = env.SharedLibrary(
		f"{plugin_bin_folder}/macos/{lib_name}.{platform}.{build_target}.framework/{lib_name}.{platform}.{build_target}",
		source=sources,)
else:
	library = env.SharedLibrary(
		f"{plugin_bin_folder}/{platform}/{lib_name}{env['suffix']}{env['SHLIBSUFFIX']}",
		source=sources,
	)


complete_command = Command('complete', library, on_complete)
Depends(complete_command, library)
Default(complete_command)