#!/usr/bin/env python3
"""Genera Porko.xcodeproj para abrirlo en Xcode sin tener XcodeGen."""

import hashlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "Porko"
PROJECT = ROOT / "Porko.xcodeproj"


def uid(key: str) -> str:
    return hashlib.sha1(key.encode()).hexdigest()[:24].upper()


def quote(value: str) -> str:
    if value in {"YES", "NO"}:
        return value
    if all(ch.isalnum() or ch in "._/" for ch in value):
        return value
    escaped = value.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{escaped}"'


class Project:
    def __init__(self) -> None:
        self.file_refs: list[tuple[str, str, str]] = []
        self.build_files: list[tuple[str, str, str]] = []
        self.groups: list[tuple[str, str | None, str, list[str]]] = []
        self.sources: list[str] = []
        self.resources: list[str] = []

    def add_file(self, path: Path, group_children: list[str], kind: str) -> None:
        ref = uid(f"file:{path}")
        name = path.name
        if kind == "swift":
            file_type = "sourcecode.swift"
            build = uid(f"build:{path}")
            self.build_files.append((build, ref, name))
            self.sources.append(build)
        elif kind == "resource":
            file_type = "folder.assetcatalog" if name.endswith(".xcassets") else "text.xml"
            build = uid(f"build:{path}")
            self.build_files.append((build, ref, name))
            self.resources.append(build)
        elif kind == "plist":
            file_type = "text.plist.xml"
        else:
            raise ValueError(kind)
        self.file_refs.append((ref, name, file_type))
        group_children.append(ref)

    def add_tree(self, directory: Path, children: list[str]) -> None:
        entries = sorted(directory.iterdir(), key=lambda item: (item.is_file(), item.name.lower()))
        for entry in entries:
            if entry.name.startswith("."):
                continue
            if entry.is_dir() and entry.suffix == ".xcassets":
                self.add_file(entry, children, "resource")
                continue
            if entry.is_dir():
                group_id = uid(f"group:{entry}")
                nested: list[str] = []
                self.add_tree(entry, nested)
                self.groups.append((group_id, entry.name, entry.name, nested))
                children.append(group_id)
                continue
            if entry.suffix == ".swift":
                self.add_file(entry, children, "swift")
            elif entry.name == "Info.plist":
                self.add_file(entry, children, "plist")
            elif entry.suffix == ".xcprivacy":
                self.add_file(entry, children, "resource")


def settings_block(pairs: list[tuple[str, str]], indent: str) -> str:
    lines = [f"{indent}buildSettings = {{"]
    for key, value in pairs:
        lines.append(f"{indent}\t{key} = {quote(value)};")
    lines.append(f"{indent}}};")
    return "\n".join(lines)


def main() -> None:
    project = Project()
    porko_children: list[str] = []
    project.add_tree(SOURCE, porko_children)

    app_ref = uid("product:Porko.app")
    project.file_refs.append((app_ref, "Porko.app", "wrapper.application"))

    products_id = uid("group:Products")
    porko_group = uid("group:Porko")
    main_group = uid("group:main")
    project.groups.append((porko_group, "Porko", "Porko", porko_children))
    project.groups.append((products_id, "Products", None, [app_ref]))
    project.groups.append((main_group, None, None, [porko_group, products_id]))

    sources_phase = uid("phase:sources")
    frameworks_phase = uid("phase:frameworks")
    resources_phase = uid("phase:resources")
    target_id = uid("target:Porko")
    project_id = uid("project")
    target_list = uid("configlist:target")
    project_list = uid("configlist:project")
    target_debug = uid("config:target:debug")
    target_release = uid("config:target:release")
    project_debug = uid("config:project:debug")
    project_release = uid("config:project:release")

    def config(name: str, pairs: list[tuple[str, str]]) -> str:
        config_id = {
            "target-debug": target_debug,
            "target-release": target_release,
            "project-debug": project_debug,
            "project-release": project_release,
        }[name]
        pretty = "Debug" if name.endswith("debug") else "Release"
        return (
            f"\t\t{config_id} /* {pretty} */ = {{\n"
            f"\t\t\tisa = XCBuildConfiguration;\n"
            f"{settings_block(pairs, '\t\t\t')}\n"
            f"\t\t\tname = {pretty};\n"
            f"\t\t}};"
        )

    shared = [
        ("ALWAYS_SEARCH_USER_PATHS", "NO"),
        ("CLANG_CXX_LANGUAGE_STANDARD", "gnu++20"),
        ("CLANG_ENABLE_MODULES", "YES"),
        ("CLANG_ENABLE_OBJC_ARC", "YES"),
        ("COPY_PHASE_STRIP", "NO"),
        ("ENABLE_STRICT_OBJC_MSGSEND", "YES"),
        ("ENABLE_USER_SCRIPT_SANDBOXING", "YES"),
        ("GCC_C_LANGUAGE_STANDARD", "gnu17"),
        ("GCC_NO_COMMON_BLOCKS", "YES"),
        ("GCC_WARN_ABOUT_RETURN_TYPE", "YES_ERROR"),
        ("IPHONEOS_DEPLOYMENT_TARGET", "17.0"),
        ("SDKROOT", "iphoneos"),
        ("SWIFT_VERSION", "5.0"),
    ]
    debug_extra = [
        ("DEBUG_INFORMATION_FORMAT", "dwarf"),
        ("ENABLE_TESTABILITY", "YES"),
        ("GCC_DYNAMIC_NO_PIC", "NO"),
        ("GCC_OPTIMIZATION_LEVEL", "0"),
        ("GCC_PREPROCESSOR_DEFINITIONS", "DEBUG=1"),
        ("MTL_ENABLE_DEBUG_INFO", "INCLUDE_SOURCE"),
        ("ONLY_ACTIVE_ARCH", "YES"),
        ("SWIFT_ACTIVE_COMPILATION_CONDITIONS", "DEBUG"),
        ("SWIFT_OPTIMIZATION_LEVEL", "-Onone"),
    ]
    release_extra = [
        ("DEBUG_INFORMATION_FORMAT", "dwarf-with-dsym"),
        ("ENABLE_NS_ASSERTIONS", "NO"),
        ("MTL_ENABLE_DEBUG_INFO", "NO"),
        ("SWIFT_COMPILATION_MODE", "wholemodule"),
        ("SWIFT_OPTIMIZATION_LEVEL", "-O"),
        ("VALIDATE_PRODUCT", "YES"),
    ]
    target_settings = [
        ("ASSETCATALOG_COMPILER_APPICON_NAME", "AppIcon"),
        ("ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME", "AccentColor"),
        ("CODE_SIGN_STYLE", "Automatic"),
        ("CURRENT_PROJECT_VERSION", "1"),
        ("ENABLE_PREVIEWS", "YES"),
        ("GENERATE_INFOPLIST_FILE", "NO"),
        ("INFOPLIST_FILE", "Porko/Info.plist"),
        ("IPHONEOS_DEPLOYMENT_TARGET", "17.0"),
        ("LD_RUNPATH_SEARCH_PATHS", "$(inherited)"),
        ("MARKETING_VERSION", "1.0.0"),
        ("PRODUCT_BUNDLE_IDENTIFIER", "com.porko.app"),
        ("PRODUCT_NAME", "$(TARGET_NAME)"),
        ("SUPPORTED_PLATFORMS", "iphoneos iphonesimulator"),
        ("SUPPORTS_MACCATALYST", "NO"),
        ("SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD", "NO"),
        ("SWIFT_EMIT_LOC_STRINGS", "NO"),
        ("SWIFT_STRICT_CONCURRENCY", "minimal"),
        ("SWIFT_VERSION", "5.0"),
        ("TARGETED_DEVICE_FAMILY", "1"),
    ]

    # LD_RUNPATH needs two values. Emit it by hand in the target configs.
    target_settings = [pair for pair in target_settings if pair[0] != "LD_RUNPATH_SEARCH_PATHS"]

    chunks: list[str] = [
        "// !$*UTF8*$!",
        "{",
        "\tarchiveVersion = 1;",
        "\tclasses = {",
        "\t};",
        "\tobjectVersion = 56;",
        "\tobjects = {",
        "",
        "/* Begin PBXBuildFile section */",
    ]
    resource_ids = set(project.resources)
    for build_id, ref, name in project.build_files:
        phase_name = "Resources" if build_id in resource_ids else "Sources"
        chunks.append(
            f"\t\t{build_id} /* {name} in {phase_name} */ = {{isa = PBXBuildFile; fileRef = {ref} /* {name} */; }};"
        )
    chunks += ["/* End PBXBuildFile section */", "", "/* Begin PBXFileReference section */"]
    for ref, name, file_type in project.file_refs:
        extra = ""
        path_key = "path"
        if file_type == "wrapper.application":
            extra = "explicitFileType = wrapper.application; includeInIndex = 0; "
            file_type_key = ""
            source = "BUILT_PRODUCTS_DIR"
            chunks.append(
                f"\t\t{ref} /* {name} */ = {{isa = PBXFileReference; {extra}path = {name}; sourceTree = {source}; }};"
            )
            continue
        chunks.append(
            f"\t\t{ref} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {file_type}; {path_key} = {quote(name)}; sourceTree = \"<group>\"; }};"
        )
    chunks += ["/* End PBXFileReference section */", "", "/* Begin PBXFrameworksBuildPhase section */"]
    chunks.append(
        f"\t\t{frameworks_phase} /* Frameworks */ = {{\n"
        f"\t\t\tisa = PBXFrameworksBuildPhase;\n"
        f"\t\t\tbuildActionMask = 2147483647;\n"
        f"\t\t\tfiles = (\n"
        f"\t\t\t);\n"
        f"\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
        f"\t\t}};"
    )
    chunks += ["/* End PBXFrameworksBuildPhase section */", "", "/* Begin PBXGroup section */"]
    for group_id, name, path, child_ids in project.groups:
        name_line = f"\t\t\tname = {name};\n" if name and path is None else ""
        path_line = f"\t\t\tpath = {quote(path)};\n" if path else ""
        display = name or "Main"
        child_lines = "\n".join(
            f"\t\t\t\t{child} /* {comment_for(child, project, app_ref)} */," for child in child_ids
        )
        chunks.append(
            f"\t\t{group_id} /* {display} */ = {{\n"
            f"\t\t\tisa = PBXGroup;\n"
            f"\t\t\tchildren = (\n"
            f"{child_lines}\n"
            f"\t\t\t);\n"
            f"{name_line}"
            f"{path_line}"
            f"\t\t\tsourceTree = \"<group>\";\n"
            f"\t\t}};"
        )
    chunks += ["/* End PBXGroup section */", "", "/* Begin PBXNativeTarget section */"]
    chunks.append(
        f"\t\t{target_id} /* Porko */ = {{\n"
        f"\t\t\tisa = PBXNativeTarget;\n"
        f"\t\t\tbuildConfigurationList = {target_list} /* Build configuration list for PBXNativeTarget \"Porko\" */;\n"
        f"\t\t\tbuildPhases = (\n"
        f"\t\t\t\t{sources_phase} /* Sources */,\n"
        f"\t\t\t\t{frameworks_phase} /* Frameworks */,\n"
        f"\t\t\t\t{resources_phase} /* Resources */,\n"
        f"\t\t\t);\n"
        f"\t\t\tbuildRules = (\n"
        f"\t\t\t);\n"
        f"\t\t\tdependencies = (\n"
        f"\t\t\t);\n"
        f"\t\t\tname = Porko;\n"
        f"\t\t\tproductName = Porko;\n"
        f"\t\t\tproductReference = {app_ref} /* Porko.app */;\n"
        f"\t\t\tproductType = \"com.apple.product-type.application\";\n"
        f"\t\t}};"
    )
    chunks += ["/* End PBXNativeTarget section */", "", "/* Begin PBXProject section */"]
    chunks.append(
        f"\t\t{project_id} /* Project object */ = {{\n"
        f"\t\t\tisa = PBXProject;\n"
        f"\t\t\tattributes = {{\n"
        f"\t\t\t\tBuildIndependentTargetsInParallel = 1;\n"
        f"\t\t\t\tLastSwiftUpdateCheck = 1500;\n"
        f"\t\t\t\tLastUpgradeCheck = 1500;\n"
        f"\t\t\t\tTargetAttributes = {{\n"
        f"\t\t\t\t\t{target_id} = {{\n"
        f"\t\t\t\t\t\tCreatedOnToolsVersion = 15.0;\n"
        f"\t\t\t\t\t\tProvisioningStyle = Automatic;\n"
        f"\t\t\t\t\t}};\n"
        f"\t\t\t\t}};\n"
        f"\t\t\t}};\n"
        f"\t\t\tbuildConfigurationList = {project_list} /* Build configuration list for PBXProject \"Porko\" */;\n"
        f"\t\t\tcompatibilityVersion = \"Xcode 14.0\";\n"
        f"\t\t\tdevelopmentRegion = es;\n"
        f"\t\t\thasScannedForEncodings = 0;\n"
        f"\t\t\tknownRegions = (\n"
        f"\t\t\t\ten,\n"
        f"\t\t\t\tBase,\n"
        f"\t\t\t\tes,\n"
        f"\t\t\t);\n"
        f"\t\t\tmainGroup = {main_group};\n"
        f"\t\t\tproductRefGroup = {products_id} /* Products */;\n"
        f"\t\t\tprojectDirPath = \"\";\n"
        f"\t\t\tprojectRoot = \"\";\n"
        f"\t\t\ttargets = (\n"
        f"\t\t\t\t{target_id} /* Porko */,\n"
        f"\t\t\t);\n"
        f"\t\t}};"
    )
    chunks += ["/* End PBXProject section */", "", "/* Begin PBXResourcesBuildPhase section */"]
    resource_lines = "\n".join(f"\t\t\t\t{build} /* resource */," for build in project.resources)
    chunks.append(
        f"\t\t{resources_phase} /* Resources */ = {{\n"
        f"\t\t\tisa = PBXResourcesBuildPhase;\n"
        f"\t\t\tbuildActionMask = 2147483647;\n"
        f"\t\t\tfiles = (\n"
        f"{resource_lines}\n"
        f"\t\t\t);\n"
        f"\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
        f"\t\t}};"
    )
    chunks += ["/* End PBXResourcesBuildPhase section */", "", "/* Begin PBXSourcesBuildPhase section */"]
    source_lines = "\n".join(f"\t\t\t\t{build} /* source */," for build in project.sources)
    chunks.append(
        f"\t\t{sources_phase} /* Sources */ = {{\n"
        f"\t\t\tisa = PBXSourcesBuildPhase;\n"
        f"\t\t\tbuildActionMask = 2147483647;\n"
        f"\t\t\tfiles = (\n"
        f"{source_lines}\n"
        f"\t\t\t);\n"
        f"\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
        f"\t\t}};"
    )
    chunks += ["/* End PBXSourcesBuildPhase section */", "", "/* Begin XCBuildConfiguration section */"]

    def emit_config(config_id: str, name: str, pairs: list[tuple[str, str]], runpath: bool) -> str:
        body = settings_block(pairs, "\t\t\t")
        if runpath:
            body = body.replace(
                "\t\t\t};",
                '\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (\n'
                '\t\t\t\t\t"$(inherited)",\n'
                '\t\t\t\t\t"@executable_path/Frameworks",\n'
                "\t\t\t\t);\n"
                "\t\t\t};",
                1,
            )
        return (
            f"\t\t{config_id} /* {name} */ = {{\n"
            f"\t\t\tisa = XCBuildConfiguration;\n"
            f"{body}\n"
            f"\t\t\tname = {name};\n"
            f"\t\t}};"
        )

    chunks.append(emit_config(project_debug, "Debug", shared + debug_extra, False))
    chunks.append(emit_config(project_release, "Release", shared + release_extra, False))
    chunks.append(emit_config(target_debug, "Debug", target_settings, True))
    chunks.append(emit_config(target_release, "Release", target_settings, True))
    chunks += ["/* End XCBuildConfiguration section */", "", "/* Begin XCConfigurationList section */"]
    chunks.append(
        f"\t\t{project_list} /* Build configuration list for PBXProject \"Porko\" */ = {{\n"
        f"\t\t\tisa = XCConfigurationList;\n"
        f"\t\t\tbuildConfigurations = (\n"
        f"\t\t\t\t{project_debug} /* Debug */,\n"
        f"\t\t\t\t{project_release} /* Release */,\n"
        f"\t\t\t);\n"
        f"\t\t\tdefaultConfigurationIsVisible = 0;\n"
        f"\t\t\tdefaultConfigurationName = Release;\n"
        f"\t\t}};"
    )
    chunks.append(
        f"\t\t{target_list} /* Build configuration list for PBXNativeTarget \"Porko\" */ = {{\n"
        f"\t\t\tisa = XCConfigurationList;\n"
        f"\t\t\tbuildConfigurations = (\n"
        f"\t\t\t\t{target_debug} /* Debug */,\n"
        f"\t\t\t\t{target_release} /* Release */,\n"
        f"\t\t\t);\n"
        f"\t\t\tdefaultConfigurationIsVisible = 0;\n"
        f"\t\t\tdefaultConfigurationName = Release;\n"
        f"\t\t}};"
    )
    chunks += [
        "/* End XCConfigurationList section */",
        "\t};",
        f"\trootObject = {project_id} /* Project object */;",
        "}",
        "",
    ]

    pbx = PROJECT / "project.pbxproj"
    scheme_dir = PROJECT / "xcshareddata" / "xcschemes"
    workspace = PROJECT / "project.xcworkspace"
    scheme_dir.mkdir(parents=True, exist_ok=True)
    workspace.mkdir(parents=True, exist_ok=True)
    pbx.write_text("\n".join(chunks), encoding="utf-8")
    (workspace / "contents.xcworkspacedata").write_text(
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Workspace\n'
        '   version = "1.0">\n'
        '   <FileRef\n'
        '      location = "self:">\n'
        '   </FileRef>\n'
        '</Workspace>\n',
        encoding="utf-8",
    )
    (scheme_dir / "Porko.xcscheme").write_text(scheme(target_id), encoding="utf-8")
    print(f"sources {len(project.sources)} resources {len(project.resources)} -> {pbx}")


def comment_for(child: str, project: Project, app_ref: str) -> str:
    if child == app_ref:
        return "Porko.app"
    for ref, name, _ in project.file_refs:
        if ref == child:
            return name
    for group_id, name, _, _ in project.groups:
        if group_id == child:
            return name or "group"
    return "item"


def scheme(target_id: str) -> str:
    ref = f"""
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{target_id}"
               BuildableName = "Porko.app"
               BlueprintName = "Porko"
               ReferencedContainer = "container:Porko.xcodeproj" """
    return f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1500"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference{ref}>
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference{ref}>
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference{ref}>
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""


if __name__ == "__main__":
    main()
