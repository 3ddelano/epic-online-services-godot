import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
ADDON = REPO / "sample" / "addons" / "epic-online-services-godot"
TESTS = REPO / "tests" / "csharp_runtime"
PLUGIN_AUTOLOAD = re.compile(r'"(\w+)"\s*[,:]\s*"(res://addons/epic-online-services-godot/[\w/.]+\.gd)"')
MARK = "CSHARP_RUNTIME "
ENGINE_ERROR = re.compile(r"^(ERROR|SCRIPT ERROR|WARNING): ")
ASSEMBLY = "EOSGRuntimeTests"
CSPROJ = """<Project Sdk="Godot.NET.Sdk/4.7.2">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <EnableDynamicLoading>true</EnableDynamicLoading>
    <RootNamespace>EOSGRuntimeTests</RootNamespace>
    <Nullable>enable</Nullable>
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
  </PropertyGroup>
</Project>
"""
SCENE = """[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://RuntimeTests.cs" id="1"]

[node name="RuntimeTests" type="Node"]
script = ExtResource("1")
"""


def make_project(directory):
    project = Path(directory) / "project"
    shutil.copytree(ADDON, project / "addons" / ADDON.name, ignore=shutil.ignore_patterns("bin", "android"))
    (project / "addons" / ADDON.name / "bin").symlink_to(ADDON / "bin", target_is_directory=True)
    for source in sorted(TESTS.glob("*.cs")):
        shutil.copy(source, project / source.name)
    autoloads = PLUGIN_AUTOLOAD.findall((ADDON / "plugin.gd").read_text(encoding="utf-8"))
    if not autoloads:
        raise SystemExit("error: found no autoloads in plugin.gd")
    lines = ["config_version=5", "", "[application]", "", 'config/name="EOSG C# runtime test"', 'run/main_scene="res://main.tscn"',
             'config/features=PackedStringArray("C#")', "", "[autoload]", ""]
    lines += [f'{name}="*{path}"' for name, path in autoloads]
    lines += ["", "[dotnet]", "", f'project/assembly_name="{ASSEMBLY}"']
    (project / "project.godot").write_text("\n".join(lines) + "\n", encoding="utf-8")
    (project / f"{ASSEMBLY}.csproj").write_text(CSPROJ, encoding="utf-8")
    (project / "main.tscn").write_text(SCENE, encoding="utf-8")
    return project


def environment(dotnet):
    env = dict(os.environ, DOTNET_CLI_TELEMETRY_OPTOUT="1", DOTNET_NOLOGO="1")
    env.setdefault("DOTNET_ROOT", str(Path(shutil.which(dotnet) or dotnet).resolve().parent))
    env["PATH"] = env["DOTNET_ROOT"] + os.pathsep + env.get("PATH", "")
    return env


def private(env, home):
    env = dict(env)
    for name, path in (("HOME", home), ("XDG_CONFIG_HOME", home / "config"), ("XDG_DATA_HOME", home / "data"), ("XDG_CACHE_HOME", home / "cache")):
        path.mkdir(parents=True, exist_ok=True)
        env[name] = str(path)
    return env


def run(command, env, timeout):
    try:
        done = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=env, timeout=timeout)
    except subprocess.TimeoutExpired as error:
        output = error.stdout.decode(errors="replace") if isinstance(error.stdout, bytes) else (error.stdout or "")
        return None, output
    return done.returncode, done.stdout


def check(lines):
    passed, failed, errors = [], [], []
    done = False
    for line in lines:
        if line.startswith(MARK):
            kind, _, rest = line[len(MARK):].partition(" ")
            if kind == "pass":
                passed.append(rest)
            elif kind == "fail":
                failed.append(rest)
            elif kind == "done":
                done = True
        elif ENGINE_ERROR.match(line):
            errors.append(line)
    problems = [f"failed: {name}" for name in failed] + [f"engine error: {error}" for error in errors]
    if not done:
        problems.append("the test scene did not finish")
    return passed, problems


def main():
    parser = argparse.ArgumentParser(prog="python3 scripts/csharp_runtime.py",
                                     description="Run the C# wrappers in a Godot .NET project and check tests/csharp_runtime. Needs the plugin built "
                                                 "(scons dev_build=yes), the .NET 8 SDK and the .NET build of Godot 4.7.")
    parser.add_argument("--godot", default=os.environ.get("EOSG_GODOT_MONO"), help="Godot 4.7 .NET binary (default $EOSG_GODOT_MONO)")
    parser.add_argument("--dotnet", default=os.environ.get("EOSG_DOTNET") or shutil.which("dotnet") or str(Path.home() / ".dotnet" / "dotnet"))
    parser.add_argument("--keep", action="store_true", help="keep the temporary project and print its path")
    args = parser.parse_args()
    if not args.godot:
        raise SystemExit("error: pass --godot <Godot .NET binary> or set EOSG_GODOT_MONO")
    if not (ADDON / "bin").is_dir():
        raise SystemExit("error: the plugin is not built, run scons dev_build=yes")
    directory = tempfile.mkdtemp(prefix="eosg-csharp-runtime-")
    try:
        project = make_project(directory)
        env = environment(args.dotnet)
        code, output = run([args.dotnet, "build", str(project), "-nologo", "-v", "q"], env, 600)
        env = private(env, Path(directory) / "home")
        if code != 0:
            print(output)
            print("C# runtime test: the project did not build")
            return 1
        run([args.godot, "--headless", "--path", str(project), "--import"], env, 300)
        code, output = run([args.godot, "--headless", "--path", str(project)], env, 300)
        passed, problems = check(output.splitlines())
        if code is None:
            problems.append("Godot timed out")
        elif code != 0 and not problems:
            problems.append(f"Godot exited with {code}")
        if problems:
            print(output)
            print("\n".join(problems))
            print(f"C# runtime test: {len(passed)} passed, {len(problems)} problems")
            return 1
        print(f"C# runtime test: {len(passed)} passed")
        return 0
    finally:
        if args.keep:
            print(f"project kept in {directory}")
        else:
            shutil.rmtree(directory, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
