#!/usr/bin/env python3
"""Run the actual patched Linux event loop with fake evdev read/ioctl and SDL sinks."""
import sys, subprocess, tempfile
from pathlib import Path
src = Path(sys.argv[1]).resolve()/'src/joystick/linux'
c = (src/'SDL_sysjoystick.c').read_text()
checks = Path(__file__).with_name('events.c').read_text()
def section(a, b):
    i = c.index(a)
    return c[i:c.index(b, i)]
body = section('static SDL_bool RG35XX_IsGamepad(', 'static int RG35XX_SetMotor(')
body += section('/* RG35XX PowerVR Test03.', 'static void HandleClassicEvents(')
body = '#if SDL_VIDEO_DRIVER_POWERVR\n' + body
with tempfile.TemporaryDirectory() as d:
    path = Path(d)/'probe.c'
    path.write_text(checks.replace('/* INSERT_DRIVER */',body))
    exe = Path(d)/'probe'
    subprocess.run(['cc','-std=c99','-Wall','-Wextra','-Werror','-I',str(src),str(path),'-o',str(exe)],check=True)
    subprocess.run([str(exe)],check=True)
