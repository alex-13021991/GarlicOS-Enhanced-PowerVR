#!/usr/bin/env python3
"""Generate the fourth SDL 2.28.4 patch against the prepared PowerVR tree."""
import difflib
from pathlib import Path
import sys

source, out = map(Path, sys.argv[1:])
base = 'src/joystick/linux/'
changes = []

def replace(text, anchor, replacement):
    if text.count(anchor) != 1:
        raise ValueError('Unexpected source or patch already applied: ' + anchor)
    return text.replace(anchor, replacement, 1)

def diff(name, old, new):
    changes.extend(difflib.unified_diff(old.splitlines(True), new.splitlines(True),
                                       fromfile='a/'+name, tofile='b/'+name))

header = base+'SDL_sysjoystick_c.h'
old = (source/header).read_text()
anchor = '    SDL_bool recovering_from_dropped;'
diff(header, old, replace(old, anchor, anchor + '''
#if SDL_VIDEO_DRIVER_POWERVR
    struct rg35xx_dpad_state {
        SDL_bool active, hotkey;
        int mode;
        int x, y;
        SDL_bool l1, r1, wait_center, dirty, centered;
    } dpad;
#endif'''))

name = base+'SDL_sysjoystick.c'
old = (source/name).read_text()
assert 'static SDL_bool RG35XX_IsGamepad(SDL_Joystick *joystick)' in old
helper = r'''#if SDL_VIDEO_DRIVER_POWERVR
/* RG35XX PowerVR Test03. Only the internal evdev pad has these dummy axes. */
static SDL_bool RG35XX_Enabled(const char *name)
{
    const char *s = SDL_getenv(name);
    return (s && SDL_strcmp(s, "1") == 0) ? SDL_TRUE : SDL_FALSE;
}

static void RG35XX_DpadInit(SDL_Joystick *j)
{
    struct joystick_hwdata *hw = j->hwdata;
    struct rg35xx_dpad_state *s = &hw->dpad;
    if (!RG35XX_IsGamepad(j) || !hw->has_hat[0] ||
        !hw->has_abs[ABS_X] || !hw->has_abs[ABS_Y]) {
        return;
    }
    const char *mode = SDL_getenv("SDL_RG35XX_DPAD_ANALOG");
    if (mode && SDL_strcmp(mode, "2") == 0) {
        s->mode = 2;
    } else {
        s->mode = RG35XX_Enabled("SDL_RG35XX_DPAD_ANALOG") ? 1 : 0;
    }
    if (hw->has_key[BTN_TL] && hw->has_key[BTN_TR]) {
        s->hotkey = RG35XX_Enabled("SDL_RG35XX_DPAD_ANALOG_SWITCH");
    }
    if (s->mode != 0 || s->hotkey) {
        s->active = SDL_TRUE;
        SDL_Log("RG35XX DPad: mode=%d shoulder_switch=%d", s->mode, s->hotkey);
    }
}

static int RG35XX_Axis(int value)
{
    return value < 0 ? SDL_JOYSTICK_AXIS_MIN : (value > 0 ? SDL_JOYSTICK_AXIS_MAX : 0);
}

static void RG35XX_Output(SDL_Joystick *j, int x, int y)
{
    struct joystick_hwdata *hw = j->hwdata;
    const int hat = hw->hats_indices[0];
    const int mode = hw->dpad.mode;
    Uint8 bits = SDL_HAT_CENTERED;

    /* Digital D-Pad: modes 0 and 2. */
    if (mode != 1) {
        if (x < 0) bits |= SDL_HAT_LEFT;
        if (x > 0) bits |= SDL_HAT_RIGHT;
        if (y < 0) bits |= SDL_HAT_UP;
        if (y > 0) bits |= SDL_HAT_DOWN;
    }

    /* Analog left stick: modes 1 and 2. */
    SDL_PrivateJoystickHat(j, hat, bits);
    SDL_PrivateJoystickAxis(j, hw->abs_map[ABS_X],
                            mode != 0 ? RG35XX_Axis(x) : 0);
    SDL_PrivateJoystickAxis(j, hw->abs_map[ABS_Y],
                            mode != 0 ? RG35XX_Axis(y) : 0);
}

/* Group X/Y by SYN_REPORT. Never treat a kernel snapshot as a gesture. */
static void RG35XX_Report(SDL_Joystick *j, SDL_bool snapshot)
{
    struct joystick_hwdata *hw = j->hwdata;
    struct rg35xx_dpad_state *s = &hw->dpad;
    if (!s->active || (!snapshot && !s->dirty)) return;
    if (s->hotkey && !snapshot && s->centered && s->l1 && s->r1 &&
        ((!s->x && s->y) || (s->x > 0 && !s->y))) {
        /* Explicit mode selection. Consume direction until centered. */
        if (s->x > 0) {
            s->mode = 2;
        } else {
            s->mode = (s->y < 0) ? 1 : 0;
        }
        s->wait_center = SDL_TRUE;
        SDL_Log("RG35XX DPad: mode=%d", s->mode);
    }
    s->centered = (!s->x && !s->y) ? SDL_TRUE : SDL_FALSE;
    if (s->centered) s->wait_center = SDL_FALSE;
    s->dirty = SDL_FALSE;
    RG35XX_Output(j, s->wait_center ? 0 : s->x, s->wait_center ? 0 : s->y);
}

static SDL_bool RG35XX_Filter(SDL_Joystick *j, int type, int code, int value)
{
    struct rg35xx_dpad_state *s = &j->hwdata->dpad;
    if (!s->active) return SDL_FALSE;
    if (type == EV_ABS) {
        if (code == ABS_X || code == ABS_Y) return SDL_TRUE;
        if (code == ABS_HAT0X) s->x = value;
        else if (code == ABS_HAT0Y) s->y = value;
        else return SDL_FALSE;
    } else if (type == EV_KEY && s->hotkey) {
        /* Observe shoulders without delaying or swallowing game input. */
        if (code == BTN_TL) s->l1 = value ? SDL_TRUE : SDL_FALSE;
        if (code == BTN_TR) s->r1 = value ? SDL_TRUE : SDL_FALSE;
        return SDL_FALSE;
    } else {
        return SDL_FALSE;
    }
    s->dirty = SDL_TRUE;
    return SDL_TRUE;
}
#endif

'''
anchor = 'static void PollAllValues(SDL_Joystick *joystick)\n{'
new = replace(old, anchor, helper+anchor)
start = new.index(anchor)
end = new.index('static void HandleClassicEvents(', start)
pre, part, post = new[:start], new[start:end], new[end:]
def extend(a, extra):
    global part
    part = replace(part, a, a+'\n#if SDL_VIDEO_DRIVER_POWERVR\n'+extra+'\n#endif')

extend('    /* Poll all axis */', '''    if (joystick->hwdata->dpad.active) {
        struct rg35xx_dpad_state *s = &joystick->hwdata->dpad;
        s->x = s->y = 0;
        s->l1 = s->r1 = SDL_FALSE;
        RG35XX_Output(joystick, 0, 0);
    }''')
extend('        if (joystick->hwdata->has_abs[i]) {', '''            if (joystick->hwdata->dpad.active && (i == ABS_X || i == ABS_Y)) continue;''')
extend('                const int hataxis = baseaxis % 2;', '''                if (RG35XX_Filter(joystick, EV_ABS, i, absinfo.value)) continue;''')
extend('                const Uint8 value = test_bit(i, keyinfo) ? SDL_PRESSED : SDL_RELEASED;', '''                if (RG35XX_Filter(joystick, EV_KEY, i, value)) continue;''')
extend("    /* Joyballs are relative input, so there's no poll state. Events only! */", '''    RG35XX_Report(joystick, SDL_TRUE);''')
extend('    if (joystick->hwdata->fresh) {', '''        RG35XX_DpadInit(joystick);''')
part = replace(part, '            switch (events[i].type) {', '''#if SDL_VIDEO_DRIVER_POWERVR
            if (RG35XX_Filter(joystick, events[i].type, code, events[i].value)) continue;
#endif
            switch (events[i].type) {''')
extend('                        PollAllValues(joystick); /* try to sync up to current state now */\n                    }', '''                    RG35XX_Report(joystick, SDL_FALSE);''')
diff(name, old, pre + part + post)
with out.open('x') as target:
    target.writelines(changes)
print('Created', out)
