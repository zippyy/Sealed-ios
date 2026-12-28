"""Generate a self-contained, deterministic Xcode project; no external packages."""
from pathlib import Path
import hashlib
import plistlib
import json
root=Path(__file__).resolve().parents[1]
proj=root/"Sealed.xcodeproj"
proj.mkdir(exist_ok=True)
def uid(s): return hashlib.sha1(("sealed:"+s).encode()).hexdigest()[:24].upper()
ids={name:uid(name) for name in ["project","target","mainGroup","appGroup","resourcesGroup","products","product","sources","resources","frameworks","projectConfig","targetConfig","projectDebug","projectRelease","targetDebug","targetRelease"]}
def ref(name): return ids[name]
swift=sorted((root/"Sealed").glob("*.swift"))
items=[(p.name,"sourcecode.swift","source") for p in swift]
items += [("Assets.xcassets","folder.assetcatalog","resource"),("Resources/curriculum.json","text.json","resource"),("PrivacyInfo.xcprivacy","text.xml","resource")]
for path,typ,dest in items:
    ids[path]=uid("file:"+path)
    ids[path+":build"]=uid("build:"+path)
def obj(id, text): return f"\t\t{id} = {{ {text} }};\n"
def ar(vals):return "( "+", ".join(vals)+", )" if vals else "()"
def quote(s): return json.dumps(s)
objects=[]
for path,typ,dest in items:
    objects.append(obj(ids[path],f'isa = PBXFileReference; lastKnownFileType = {typ}; path = {quote(path)}; sourceTree = "<group>";'))
    objects.append(obj(ids[path+":build"],f'isa = PBXBuildFile; fileRef = {ids[path]};'))
objects.append(obj(ref("product"),'isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = Sealed.app; sourceTree = BUILT_PRODUCTS_DIR;'))
objects.append(obj(ref("mainGroup"),f'isa = PBXGroup; children = {ar([ref("appGroup"),ref("products")])}; sourceTree = "<group>";'))
objects.append(obj(ref("appGroup"),f'isa = PBXGroup; children = {ar([ids[p] for p,t,d in items])}; path = Sealed; sourceTree = "<group>";'))
objects.append(obj(ref("products"),f'isa = PBXGroup; children = {ar([ref("product")])}; name = Products; sourceTree = "<group>";'))
for group,kind,filter_ in [("sources","PBXSourcesBuildPhase","source"),("resources","PBXResourcesBuildPhase","resource"),("frameworks","PBXFrameworksBuildPhase",None)]:
    files=[ids[p+":build"] for p,t,d in items if d==filter_]
    objects.append(obj(ref(group),f'isa = {kind}; buildActionMask = 2147483647; files = {ar(files)}; runOnlyForDeploymentPostprocessing = 0;'))
objects.append(obj(ref("target"),f'isa = PBXNativeTarget; buildConfigurationList = {ref("targetConfig")}; buildPhases = {ar([ref("sources"),ref("frameworks"),ref("resources")])}; buildRules = (); dependencies = (); name = Sealed; productName = Sealed; productReference = {ref("product")}; productType = "com.apple.product-type.application";'))
objects.append(obj(ref("project"),f'''isa = PBXProject; attributes = {{ BuildIndependentTargetsInParallel = YES; LastSwiftUpdateCheck = 2700; LastUpgradeCheck = 2700; TargetAttributes = {{ {ref('target')} = {{ CreatedOnToolsVersion = 27.0; }}; }}; }}; buildConfigurationList = {ref("projectConfig")}; compatibilityVersion = "Xcode 14.0"; developmentRegion = en; hasScannedForEncodings = 0; knownRegions = (en, Base,); mainGroup = {ref("mainGroup")}; productRefGroup = {ref("products")}; projectDirPath = ""; projectRoot = ""; targets = {ar([ref("target")])};'''))
project_common={
    "ALWAYS_SEARCH_USER_PATHS":"NO",
    "CLANG_ENABLE_MODULES":"YES",
    "CLANG_ENABLE_OBJC_ARC":"YES",
    "GCC_C_LANGUAGE_STANDARD":"gnu17",
    "IPHONEOS_DEPLOYMENT_TARGET":"17.0",
    "SDKROOT":"iphoneos",
    "SWIFT_VERSION":"5.0",
    "ENABLE_USER_SCRIPT_SANDBOXING":"YES",
    "SWIFT_EMIT_LOC_STRINGS":"YES",
}
target_common={
    "ASSETCATALOG_COMPILER_APPICON_NAME":"AppIcon",
    "CODE_SIGN_STYLE":"Automatic",
    "CURRENT_PROJECT_VERSION":"2",
    "GENERATE_INFOPLIST_FILE":"YES",
    "INFOPLIST_KEY_CFBundleDisplayName":"Sealed",
    "INFOPLIST_KEY_LSApplicationCategoryType":"public.app-category.education",
    "INFOPLIST_KEY_UIApplicationSceneManifest_Generation":"YES",
    "INFOPLIST_KEY_UILaunchScreen_Generation":"YES",
    "INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents":"YES",
    "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone":"UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight",
    "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad":"UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight",
    "IPHONEOS_DEPLOYMENT_TARGET":"17.0",
    "LD_RUNPATH_SEARCH_PATHS":"$(inherited) @executable_path/Frameworks",
    "MARKETING_VERSION":"1.1.0",
    "PRODUCT_BUNDLE_IDENTIFIER":"com.zippyy.sealed.confirmation",
    "PRODUCT_NAME":"$(TARGET_NAME)",
    "SUPPORTED_PLATFORMS":"iphoneos iphonesimulator",
    "SUPPORTS_MACCATALYST":"NO",
    "TARGETED_DEVICE_FAMILY":"1,2",
    "SWIFT_VERSION":"5.0"
}
for parent,base in [("project",project_common),("target",target_common)]:
    for config in ["Debug","Release"]:
        vals=base.copy()
        if parent=="project":
            if config=="Debug": vals.update(ENABLE_TESTABILITY="YES",SWIFT_OPTIMIZATION_LEVEL="-Onone",SWIFT_ACTIVE_COMPILATION_CONDITIONS="DEBUG",DEBUG_INFORMATION_FORMAT="dwarf",ONLY_ACTIVE_ARCH="YES")
            else: vals.update(SWIFT_COMPILATION_MODE="wholemodule",DEBUG_INFORMATION_FORMAT="dwarf-with-dsym",VALIDATE_PRODUCT="YES")
        settings=" ".join(f"{key} = {quote(value)};" for key,value in vals.items())
        objects.append(obj(ref(parent+config),f"isa = XCBuildConfiguration; buildSettings = {{ {settings} }}; name = {config};"))
    objects.append(obj(ref(parent+"Config"),f"isa = XCConfigurationList; buildConfigurations = {ar([ref(parent+'Debug'),ref(parent+'Release')])}; defaultConfigurationIsVisible = 0; defaultConfigurationName = Release;"))
(proj/"project.pbxproj").write_text("// !$*UTF8*$!\n{\n\tarchiveVersion = 1;\n\tclasses = {};\n\tobjectVersion = 56;\n\tobjects = {\n"+"".join(objects)+f"\t}};\n\trootObject = {ref('project')};\n}}\n")
scheme=proj/"xcshareddata"/"xcschemes"
scheme.mkdir(parents=True,exist_ok=True)
target=ref("target")
buildable=f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{target}" BuildableName="Sealed.app" BlueprintName="Sealed" ReferencedContainer="container:Sealed.xcodeproj"/>'
(scheme/"Sealed.xcscheme").write_text(f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="2700" version="1.7">
  <BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES">
    <BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{buildable}</BuildActionEntry></BuildActionEntries>
  </BuildAction>
  <TestAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv="YES"><Testables/></TestAction>
  <LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" debugServiceExtension="internal" allowLocationSimulation="YES"><BuildableProductRunnable runnableDebuggingMode="0">{buildable}</BuildableProductRunnable></LaunchAction>
  <ProfileAction buildConfiguration="Release" shouldUseLaunchSchemeArgsEnv="YES" savedToolIdentifier="" useCustomWorkingDirectory="NO" debugDocumentVersioning="YES"><BuildableProductRunnable runnableDebuggingMode="0">{buildable}</BuildableProductRunnable></ProfileAction>
  <AnalyzeAction buildConfiguration="Debug"/>
  <ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/>
</Scheme>
''')
privacy={"NSPrivacyTracking":False,"NSPrivacyTrackingDomains":[],"NSPrivacyCollectedDataTypes":[],"NSPrivacyAccessedAPITypes":[]}
with (root/"Sealed"/"PrivacyInfo.xcprivacy").open("wb") as f:
    plistlib.dump(privacy,f)
print("Xcode project generated:",proj)
