"""Launch the compiled simulator app on an available iPhone Duo simulator."""
from pathlib import Path
import json, plistlib, re, subprocess, time

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "build/Simulator/Build/Products/Debug-iphonesimulator/Sealed.app"
OUT = ROOT / "build/duo-smoke"
OUT.mkdir(parents=True, exist_ok=True)
def run(*args, timeout=120, capture=False):
    print("+", *args, flush=True)
    return subprocess.run(args, check=True, text=True, capture_output=capture, timeout=timeout)
assert APP.is_dir(), APP
with (APP / "Info.plist").open("rb") as f:
    bundle_id = plistlib.load(f)["CFBundleIdentifier"]
data = json.loads(run("xcrun", "simctl", "list", "devices", "available", "-j", capture=True).stdout)
devices = []
for runtime, entries in data["devices"].items():
    version = tuple(int(x) for x in re.findall(r"\d+", runtime.rsplit("iOS-", 1)[-1])) if "iOS-" in runtime else ()
    if version and version[0] == 27:
        devices.extend((version, d) for d in entries if d["name"] == "iPhone Duo" and d.get("isAvailable", True))
if not devices:
    print("::warning::No installed iOS 27 iPhone Duo simulator. Device and simulator compilation still completed; run pose checks in Device Hub.")
    (OUT / "status.txt").write_text("Skipped: no available iPhone Duo simulator.\n")
    raise SystemExit(0)
version, device = max(devices, key=lambda item: item[0])
udid = device["udid"]
print("Using iPhone Duo", ".".join(map(str, version)), udid, flush=True)
try:
    if device["state"] != "Booted":
        run("xcrun", "simctl", "boot", udid)
    run("xcrun", "simctl", "bootstatus", udid, "-b", timeout=240)
    run("xcrun", "simctl", "install", udid, str(APP))
    run("xcrun", "simctl", "launch", udid, bundle_id)
    time.sleep(4)
    run("xcrun", "simctl", "io", udid, "screenshot", str(OUT / "iPhone-Duo-launch.png"))
    (OUT / "status.txt").write_text("iPhone Duo simulator boot, install and launch successful. Default pose screenshot; manual fold/rotate checks still required.\n")
finally:
    subprocess.run(["xcrun", "simctl", "shutdown", udid], timeout=60, check=False)
