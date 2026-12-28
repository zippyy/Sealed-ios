"""Portable checks for bundled data, Xcode references, assets, and scheme."""
import json, pathlib, plistlib, re, struct, xml.etree.ElementTree as ET
root=pathlib.Path(__file__).resolve().parents[1]
app=root/"Sealed"
data=json.loads((app/"Resources"/"curriculum.json").read_text())
required={
    "lessons":{"id","title","subtitle","section","minutes","scripture","ccc","paragraphs","keyPoints","reflection","practice","questions"},
    "prayers":{"id","title","category","text","note"},
    "saints":{"id","name","feast","focus","summary","reflection"},
    "gifts":{"id","title","detail"},
    "fruits":{"id","title","detail"},
    "commandments":{"id","title","detail"},
    "checklist":{"id","title","detail"},
    "sources":{"id","title","detail","url"}
}
for collection,keys in required.items():
    values=data[collection]
    assert values, collection
    assert len({item['id'] for item in values})==len(values), collection
    for item in values:
        assert set(item.keys())==keys, (collection,item["id"],set(item.keys())^keys)
        for key in keys-{"minutes","paragraphs","keyPoints","questions","note"}:
            assert isinstance(item[key],str) and item[key], (collection,item["id"],key)
assert len(data["lessons"])==16
assert len(data["gifts"])==7 and len(data["fruits"])==12 and len(data["commandments"])==10
assert len(data["checklist"])==10
ids=[]
for lesson in data["lessons"]:
    assert lesson["minutes"]>0
    assert len(lesson["paragraphs"])>=3 and all(lesson["paragraphs"])
    assert len(lesson["keyPoints"])>=3
    assert len(lesson["questions"])==3
    for question in lesson["questions"]:
        assert set(question)=={"id","question","choices","correct","explanation"}
        assert isinstance(question["correct"],int) and 0<=question["correct"]<4
        assert len(question["choices"])==4 and len(set(question["choices"]))==4
        assert question["question"] and question["explanation"]
        ids.append(question["id"])
assert len(ids)==len(set(ids))==48
assert {"cross","father","hail","glory","apostles","queen","rosary","examen","steps"}<={p["id"] for p in data["prayers"]}
assert all(s["url"].startswith("https://") for s in data["sources"])
project=(root/"Sealed.xcodeproj"/"project.pbxproj").read_text()
declared=set(re.findall(r"^\s*([A-F0-9]{24}) = \{",project,re.M))
references=set(re.findall(r"\b[A-F0-9]{24}\b",project))
assert declared==references, references-declared
for path in re.findall(r'path = "([^"]+)"; sourceTree = "<group>";',project):
    assert (app/path).exists(), path
for f in app.glob("*.swift"):
    assert f'path = "{f.name}";' in project
assert 'path = "Resources/curriculum.json";' in project
scheme=ET.parse(root/"Sealed.xcodeproj"/"xcshareddata"/"xcschemes"/"Sealed.xcscheme")
assert scheme.findall(".//BuildableReference")
for elem in scheme.findall(".//BuildableReference"):
    assert elem.attrib["BlueprintIdentifier"] in declared
privacy=plistlib.loads((app/"PrivacyInfo.xcprivacy").read_bytes())
assert privacy["NSPrivacyTracking"] is False
icon=app/"Assets.xcassets"/"AppIcon.appiconset"
assets=json.loads((icon/"Contents.json").read_text())
image=icon/assets["images"][0]["filename"]
with image.open("rb") as f:
    header=f.read(29)
assert header[:8]==b"\x89PNG\r\n\x1a\n"
assert struct.unpack(">II",header[16:24])==(1024,1024)
assert header[25]==2, "RGB PNG without alpha required"
# Preserve the existing app identity and require the iOS 27 toolchain in CI.
assert 'PRODUCT_BUNDLE_IDENTIFIER = "com.zippyy.sealed.confirmation"' in project
assert 'MARKETING_VERSION = "1.1.0"' in project
assert 'CURRENT_PROJECT_VERSION = "2"' in project
assert "runs-on: xcode-27" in (root / ".github/workflows/build.yml").read_text()
assert "ArrangementView" in (app / "SealedApp.swift").read_text()
assert "reservedRegions(kind: .division" in (app / "SealedApp.swift").read_text()
for name in ["Learning.swift", "PrayerAndSaints.swift"]:
    assert "NavigationSplitView" in (app / name).read_text()
for swift in app.glob("*.swift"):
    source = swift.read_text()
    assert "UIScreen.main" not in source, swift
    assert "userInterfaceIdiom" not in source, swift
print(f"PASS: {len(data['lessons'])} lessons, {len(ids)} questions, {len(data['prayers'])} prayers/guides, {len(data['saints'])} saints, {len(declared)} project objects, app icon, scheme and privacy manifest.")
print("NOTE: This validation does not compile Swift or execute the iOS app. Use Xcode or the macOS GitHub Actions workflow.")
