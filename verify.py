import hashlib, json, pathlib, subprocess, sys, tempfile, zipfile
apk=pathlib.Path(sys.argv[1])
def run(*args):
    return subprocess.check_output(args,text=True)
with zipfile.ZipFile(apk) as archive, tempfile.TemporaryDirectory() as work:
    assert archive.testzip() is None
    native={}
    for name in archive.namelist():
        if not name.endswith(".so"):continue
        lib=archive.extract(name,work)
        loads=[int(line.split()[-1],16) for line in run("readelf","-lW",lib).splitlines() if line.strip().startswith("LOAD ")]
        native[name]=loads
        assert loads and min(loads)>=(16384 if "arm64" in name else 4096),(name,loads)
    for abi in ("arm64-v8a","armeabi-v7a"):
        for lib in ("libc++_shared.so","libgodot_android.so"):
            assert "lib/"+abi+"/"+lib in native
    assert not any(n.endswith((".keystore",".jks")) for n in archive.namelist())
badging=run("aapt","dump","badging",str(apk))
assert "name='com.mhmmad.busvanta'" in badging
signature=run("apksigner","verify","--verbose",str(apk))
run("zipalign","-c","-P","16","4",str(apk))
print(json.dumps(dict(sha256=hashlib.sha256(apk.read_bytes()).hexdigest(),size=apk.stat().st_size,signing=signature.splitlines(),zipalign_16K=True,native_LOAD_alignment=native,manifest=[line for line in badging.splitlines() if line.startswith(("package:","sdkVersion:","targetSdkVersion:","uses-permission:","native-code:","launchable-activity:"))],device_launch="not tested"),indent=2))
