import os
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]


def extract_function_names(sdk_path):
    function_declarations = {}
    pattern = re.compile(r"EOS_DECLARE_FUNC\(\w+\)\s+(EOS_\w+)\(")

    for root, _, files in os.walk(sdk_path):
        for file in files:
            if file.endswith(".h"):
                with open(os.path.join(root, file), 'r', encoding='utf-8') as f:
                    content = f.read()
                    matches = pattern.findall(content)
                    for match in matches:
                        function_declarations[match] = os.path.join(root, file)

    return function_declarations


def find_function_calls(src_path, function_names):
    function_usage = {name: [] for name in function_names}
    pattern = re.compile(r"(\bEOS_\w+\b)")

    for root, _, files in os.walk(src_path):
        for file in files:
            if file.endswith(".h") or file.endswith(".cpp"):
                with open(os.path.join(root, file), 'r', encoding='utf-8') as f:
                    content = f.read()
                    matches = pattern.findall(content)
                    for match in matches:
                        if match in function_usage:
                            function_usage[match].append(os.path.join(root, file))

    return function_usage


def main():
    sdk_path = REPO / 'thirdparty/eos-sdk/SDK'
    src_path = REPO / 'src'

    whitelist = ['EOS_Achievements_CopyAchievementDefinitionByIndex',
                 'EOS_Achievements_CopyAchievementDefinitionByAchievementId',
                 'EOS_Achievements_GetUnlockedAchievementCount',
                 'EOS_Achievements_CopyUnlockedAchievementByIndex',
                 'EOS_Achievements_CopyUnlockedAchievementByAchievementId',
                 'EOS_Achievements_AddNotifyAchievementsUnlocked',
                 'EOS_AntiCheatClient_PollStatus',
                 'EOS_ByteArray_ToString',
                 'EOS_EpicAccountId_IsValid',
                 'EOS_ProductUserId_IsValid',
                 ]

    function_declarations = extract_function_names(sdk_path)
    function_names = list(function_declarations.keys())
    print(f"Extracted {len(function_names)} function names from SDK headers.")

    function_usage = find_function_calls(src_path, function_names)

    print("SDK functions not called by the plugin:")
    uncalled_count = 0
    for function, files in function_usage.items():
        if files: continue
        if function in whitelist: continue
        if "RemoveNotify" in function: continue

        uncalled_count += 1
        print(f"{function} : {os.path.relpath(function_declarations[function], REPO)}")

    print(f"\nTotal number of SDK functions not called by the plugin: {uncalled_count}")


if __name__ == "__main__":
    main()
