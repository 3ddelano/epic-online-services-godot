import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass, field
from pathlib import Path

from heos_smoke import ADDON, make_project

REPO = Path(__file__).resolve().parents[1]
DOCS = REPO / "docs" / "docs"
GENERATED = ("api", "api-reference.md", "heos", "heos-reference.md")
FENCE = re.compile(r"^(\s*)```(gdscript|csharp)\b(.*)$")
SKIP = "no-check"
BEFORE = re.compile(r"^\s*(#|//) Before\s*$")
AFTER = re.compile(r"^\s*(#|//) After\s*$")
GD_LOCATION = re.compile(r"res://snippets/(snippet_\d+)\.gd:(\d+)")
CS_LOCATION = re.compile(r"(Snippet\d+)\.cs\((\d+),\d+\): (error|warning) (\w+): (.*?)(?: \[.*\])?$")
CONTEXT = 'extends "res://context.gd"'
WARNINGS_AS_ERRORS = ("unsafe_property_access", "unsafe_method_access", "unsafe_cast", "unsafe_call_argument")
CSPROJ = """<Project Sdk="Godot.NET.Sdk/4.7.2">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <EnableDynamicLoading>true</EnableDynamicLoading>
    <RootNamespace>EOSGDocSnippets</RootNamespace>
    <Nullable>enable</Nullable>
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
    <NoWarn>CS1998;CS8321;CS0168;CS0219</NoWarn>
    <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
  </PropertyGroup>
  <ItemGroup>
    <Compile Include="{csharp}/**/*.cs" />
    <Compile Include="Snippet*.cs" />
    <Compile Include="{context}" />
  </ItemGroup>
</Project>
"""


@dataclass
class Snippet:
    language: str
    path: Path
    line: int
    lines: list
    offset: int = 0
    usings: list = field(default_factory=list)

    @property
    def where(self):
        return f"{self.path.relative_to(REPO).as_posix()}:{self.line}"


def snippets(docs=DOCS):
    found = []
    for path in sorted(docs.rglob("*.md")):
        relative = path.relative_to(docs).as_posix()
        if relative.split("/")[0] in GENERATED:
            continue
        lines = path.read_text(encoding="utf-8").splitlines()
        i = 0
        while i < len(lines):
            match = FENCE.match(lines[i])
            if not match:
                i += 1
                continue
            indent, language, meta = match.groups()
            end = next(j for j in range(i + 1, len(lines)) if lines[j].strip() == "```")
            body = [line[len(indent):] for line in lines[i + 1:end]]
            snippet = Snippet(language, path, i + 2, body)
            if SKIP not in meta.split():
                after = next((k for k, line in enumerate(body) if AFTER.match(line)), None)
                if any(BEFORE.match(line) for line in body):
                    if after is not None:
                        snippet.usings = [line for line in body[:after] if line.startswith("using ")]
                        snippet.lines = body[after + 1:]
                        snippet.line += after + 1
                        found.append(snippet)
                else:
                    found.append(snippet)
            i = end + 1
    return found


def gdscript_source(snippet):
    lines = snippet.lines
    whole = any(re.match(r"(extends|class_name|func|static func)\b", line) for line in lines)
    if whole:
        header = [] if any(line.startswith("extends") for line in lines) else [CONTEXT]
        snippet.offset = len(header)
        return "\n".join([*header, *lines]) + "\n"
    snippet.offset = 2
    return "\n".join([CONTEXT, "func _snippet() -> void:", *("\t" + line if line.strip() else "" for line in lines), "\tpass"]) + "\n"


def csharp_source(snippet, name):
    if any(re.match(r"(public |internal )?(partial |static )*class \w+", line) for line in snippet.lines):
        snippet.offset = 0
        return "\n".join(snippet.lines) + "\n", True
    header = [*snippet.usings, *(line for line in snippet.lines if line.startswith("using "))]
    rest = [line if not line.startswith("using ") else "" for line in snippet.lines]
    lines = [*header, f"public class {name} : EOSG.DocSnippets.Context", "{", "    public async System.Threading.Tasks.Task Run()", "    {"]
    snippet.offset = len(lines)
    lines += ["        " + line if line.strip() else "" for line in rest]
    lines += ["    }", "}"]
    return "\n".join(lines) + "\n", False


def check_gdscript(godot, items, directory):
    project = make_project(directory)
    settings = "\n".join(f"gdscript/warnings/{name}=2" for name in WARNINGS_AS_ERRORS)
    with open(project / "project.godot", "a", encoding="utf-8") as f:
        f.write(f"\n[debug]\n\n{settings}\n")
    (project / "snippets").mkdir()
    by_name = {}
    for index, snippet in enumerate(items):
        name = f"snippet_{index}"
        by_name[name] = snippet
        (project / "snippets" / f"{name}.gd").write_text(gdscript_source(snippet), encoding="utf-8")
    for name in ("compile.gd", "context.gd"):
        shutil.copy2(REPO / "tests" / "doc_snippets" / name, project / name)
    home = Path(directory) / "home"
    env = {**os.environ, "HOME": str(home), "XDG_CONFIG_HOME": str(home / "config"),
           "XDG_DATA_HOME": str(home / "data"), "XDG_CACHE_HOME": str(home / "cache")}
    subprocess.run([godot, "--headless", "--path", str(project), "--import"], env=env,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300)
    run = subprocess.run([godot, "--headless", "--path", str(project), "--script", "res://compile.gd"], env=env,
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=300)
    problems = []
    failed = set()
    lines = run.stdout.splitlines()
    for i, line in enumerate(lines):
        if line.startswith("SNIPPET FAIL "):
            failed.add(line.split()[2])
            continue
        if not line.startswith(("SCRIPT ERROR:", "ERROR:")):
            continue
        context = " ".join(lines[i:i + 3])
        location = GD_LOCATION.search(context)
        if not location:
            continue
        snippet = by_name[location.group(1)]
        message = re.sub(r"^(SCRIPT )?ERROR: (Parse Error: )?", "", line)
        problems.append(f"{snippet.path.relative_to(REPO).as_posix()}:{snippet.line + int(location.group(2)) - 1 - snippet.offset}: {message}")
    reported = {p.split(": ")[0].rsplit(":", 1)[0] for p in problems}
    for name in sorted(failed):
        snippet = by_name[name]
        if snippet.path.relative_to(REPO).as_posix() not in reported:
            problems.append(f"{snippet.where}: does not compile")
    if "SNIPPETS DONE" not in lines:
        problems.append("the GDScript snippet check did not finish:\n" + "\n".join(lines[-30:]))
    return sorted(set(problems))


def check_csharp(dotnet, items, directory):
    project = Path(directory) / "csharp"
    project.mkdir()
    (project / "DocSnippets.csproj").write_text(CSPROJ.format(csharp=(ADDON / "csharp").as_posix(), context=(REPO / "tests" / "doc_snippets" / "Context.cs").as_posix()), encoding="utf-8")
    by_name = {}
    for index, snippet in enumerate(items):
        name = f"Snippet{index}"
        by_name[name] = snippet
        source, _ = csharp_source(snippet, name)
        (project / f"{name}.cs").write_text(source, encoding="utf-8")
    run = subprocess.run([dotnet, "build", str(project), "-nologo", "-v", "q"], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                         text=True, timeout=600)
    problems = set()
    for line in run.stdout.splitlines():
        match = CS_LOCATION.search(line)
        if match:
            snippet = by_name[match.group(1)]
            problems.add(f"{snippet.path.relative_to(REPO).as_posix()}:{snippet.line + int(match.group(2)) - 1 - snippet.offset}: "
                         f"{match.group(4)}: {match.group(5)}")
    if run.returncode != 0 and not problems:
        problems.add("the C# snippet build failed:\n" + "\n".join(run.stdout.splitlines()[-30:]))
    return sorted(problems)


def _home_dotnet():
    path = Path.home() / ".dotnet" / "dotnet"
    return str(path) if path.exists() else None


def main():
    parser = argparse.ArgumentParser(prog="python3 scripts/check_doc_snippets.py",
                                     description="Compile the GDScript and C# snippets in docs/docs against the plugin. "
                                                 f"Mark a snippet that is not meant to compile with ```gdscript {SKIP}.")
    parser.add_argument("--godot", default=os.environ.get("EOSG_GODOT", "godot4.7"), help="Godot binary matching sample/project.godot")
    parser.add_argument("--dotnet", default=os.environ.get("EOSG_DOTNET") or shutil.which("dotnet") or _home_dotnet(), help="dotnet binary for the C# snippets (skipped when missing)")
    parser.add_argument("--no-csharp", action="store_true", help="skip the C# snippets")
    args = parser.parse_args()
    found = snippets()
    gd = [s for s in found if s.language == "gdscript"]
    cs = [s for s in found if s.language == "csharp"]
    problems = []
    with tempfile.TemporaryDirectory(prefix="eosg-doc-snippets-") as directory:
        problems += check_gdscript(args.godot, gd, directory)
        checked = f"{len(gd)} GDScript"
        if args.no_csharp or not args.dotnet:
            checked += f", {len(cs)} C# not checked ({'--no-csharp' if args.no_csharp else 'dotnet not found'})"
        else:
            problems += check_csharp(args.dotnet, cs, directory)
            checked += f" and {len(cs)} C#"
    for problem in problems:
        print(f"error: {problem}")
    print(f"{checked} snippets checked, {len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
