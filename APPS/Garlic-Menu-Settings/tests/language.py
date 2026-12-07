"""Language contract tests; no writes outside temporary fixtures."""
from pathlib import Path
import os, shutil, subprocess, tempfile, argparse
p=Path(__file__).resolve().parents[1]
args=argparse.ArgumentParser()
args.add_argument("--binary",type=Path)
args.add_argument("--sysroot",type=Path)
a=args.parse_args()
exe=a.binary.resolve() if a.binary else p/"build/language-test"
prefix=["qemu-arm","-L",str(a.sysroot.resolve())] if a.sysroot else []
if not a.binary:
    subprocess.run(["cc","-std=gnu99","-D_GNU_SOURCE","-Wall","-Wextra","-Werror",
                   "-Isrc","src/language.c","tests/language_probe.c","-o",str(exe)],cwd=p,check=True)
count=0
with tempfile.TemporaryDirectory(prefix="gms-language-") as tmp:
    root=Path(tmp)
    def case(name,shell,ini,want,created=False,unwritable=False):
        global count
        d=root/name; d.mkdir()
        app=d/"app"; app.mkdir()
        flag=d/"language.flag"; config=app/"config.ini"
        if shell is not None: flag.write_bytes(shell)
        if ini is not None: config.write_bytes(ini)
        if unwritable: app.chmod(0o555)
        before={f:f.read_bytes() for f in (flag,config) if f.exists()}
        try:
            got=subprocess.check_output(prefix+[exe,flag,app],cwd="/",text=True).strip()
            assert got==want,(name,got,want)
            for f,data in before.items(): assert f.read_bytes()==data,(name,"modified",f)
            if ini is None:
                assert config.exists()==created,(name,"creation")
                if created: assert config.read_bytes()==b"[General]\nlanguage=en\n"
        finally: app.chmod(0o755)
        count+=1
    ru="Русский язык".encode()
    en=b"English"
    ir=b"[General]\nlanguage=ru\n"
    ie=b"[General]\nlanguage=en\n"
    case("shell-ru-no-ini",ru,None,"ru")
    case("shell-en-no-ini",en,None,"en")
    case("shell-ru-over-en",ru,ie,"ru")
    case("shell-en-over-ru",en,ir,"en")
    for other in (b"Deutsch","日本語".encode()):
        case("other-"+str(count),other,ir,"en")
        case("other-no-ini-"+str(count),other,None,"en")
    case("local-ru",None,ir,"ru")
    case("local-en",None,ie,"en")
    case("create",None,None,"en",True)
    for bad in (b"",b"garbage",b"English\0",b"English\nRussian",b"\xff",b"x"*9000):
        case("broken-"+str(count),bad,ir,"ru")
    case("bad-local",None,b"[General]\nlanguage=fr\n","en")
    case("missing-key",None,b"[General]\nother=ru\n","en")
    case("wrong-section",None,b"[Other]\nlanguage=ru\n","en")
    case("duplicate",None,ir+b"language=en\n","en")
    case("bom-crlf",b"\xef\xbb\xbf"+ru+b"\r\n",ie,"ru")
    case("ini-bom-crlf",None,b"\xef\xbb\xbf[General]\r\nlanguage = ru\r\n","ru")
    case("cannot-create",None,None,"en",False,True)
    # Inaccessible shell file must fall through without modification.
    d=root/"unreadable"; d.mkdir(); flag=d/"flag"; flag.write_bytes(en); flag.chmod(0)
    (d/"config.ini").write_bytes(ir)
    assert subprocess.check_output(prefix+[exe,flag,d],text=True).strip()=="ru"; count+=1
    flag.chmod(0o644)
    # Dangling symlink counts as existing configuration and must never be replaced.
    d=root/"symlink"; d.mkdir(); (d/"config.ini").symlink_to(d/"missing")
    assert subprocess.check_output(prefix+[exe,d/"flag",d],text=True).strip()=="en"
    assert (d/"config.ini").is_symlink() and not (d/"missing").exists(); count+=1
    # The real executable directory, not CWD or the launcher/symlink directory.
    d=root/"self"; d.mkdir(); own=d/"app"; own.mkdir(); elsewhere=d/"cwd"; elsewhere.mkdir()
    shutil.copy2(exe,own/"probe")
    (own/"config.ini").write_bytes(ir); (elsewhere/"config.ini").write_bytes(ie)
    (elsewhere/"link").symlink_to(own/"probe")
    assert subprocess.check_output(prefix+[elsewhere/"link",d/"flag","self"],cwd=elsewhere,text=True).strip()=="ru"; count+=1
    # Successive launches re-read settings, without caching.
    (own/"config.ini").write_bytes(ie)
    assert subprocess.check_output(prefix+[own/"probe",d/"flag","self"],cwd=elsewhere,text=True).strip()=="en"; count+=1
print(f"PASS: {count} language scenarios")
