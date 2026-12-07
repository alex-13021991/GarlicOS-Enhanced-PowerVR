from pathlib import Path
import argparse,os,subprocess
p=Path(__file__).resolve().parents[1]
b=Path.home()/"RG35XX"
parser=argparse.ArgumentParser()
parser.add_argument("--sdk",type=Path,default=b/"RG35XX-SDK/arm-buildroot-linux-gnueabihf_sdk-buildroot")
parser.add_argument("--firmware",type=Path,default=b/"RG35XX-FirmWare/GarlicOS-Enhanced/rootfs")
parser.add_argument("--uclibc-sdk",type=Path,default=b/"RG35XX-SDK/miyoo-gcc-7.3.0")
a=parser.parse_args()
def run(cmd,env=None):
 subprocess.run([str(x) for x in cmd],cwd=p,env=env,check=True)
run(["sh","build.sh",a.sdk],os.environ|{"GMS_TEST_BUILD":"1"})
run(["python3","tests/language.py"])
for sdk,triplet in ((a.sdk,"arm-buildroot-linux-gnueabihf"),(a.uclibc_sdk,"arm-miyoo-linux-uclibcgnueabi")):
 cc=sdk/"bin"/(triplet+"-gcc")
 env=os.environ|{"LD_LIBRARY_PATH":str(sdk/"lib")}
 root=subprocess.check_output([cc,"-print-sysroot"],env=env,text=True).strip()
 exe=p/"build"/("language-"+triplet)
 run([cc,"-std=gnu99","-D_GNU_SOURCE","-Wall","-Wextra","-Werror","-Isrc",
      "src/language.c","tests/language_probe.c","-o",exe],env)
 run(["python3","tests/language.py","--binary",exe,"--sysroot",root])
cc=a.sdk/"bin/arm-buildroot-linux-gnueabihf-gcc"
root=subprocess.check_output([cc,"-print-sysroot"],text=True).strip()
run([cc,"-D_GNU_SOURCE","-Wall","-Wextra","-Werror","-I"+root+"/usr/include/SDL",
     "tests/input.c","-o","build/input-test-arm"])
run(["qemu-arm","-L",root,p/"build/input-test-arm"])
run(["python3","tests/storage.py",a.firmware])
run(["python3","tests/ui.py",a.firmware])
run(["python3","tests/smoke.py",a.firmware,a.sdk])
print("PASS: complete validation")
