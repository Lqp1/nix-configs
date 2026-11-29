#!/usr/bin/env python3
"""Colored bar/ramp renderers for Waybar's $mod+i info pill (matching polybar.ini.j2)."""

import os
import sys
import time

BLOCKS = ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"]

FS_COLORS = [
    "#64B5F6",  # shade7
    "#64B5F6",  # shade7
    "#42A5F5",  # shade6
    "#42A5F5",  # shade6
    "#FDD835",  # yellow
    "#FB8C00",  # orange
    "#F4511E",  # deep-orange
    "#E53935",  # red
]

CPU_COLORS = [
    "#64B5F6",  # shade7
    "#64B5F6",  # shade7
    "#42A5F5",  # shade6
    "#42A5F5",  # shade6
    "#FB8C00",  # orange
    "#F4511E",  # deep-orange
    "#E53935",  # red
    "#E53935",  # red
]

BAR_COLORS = ["#64B5F6", "#42A5F5", "#FB8C00", "#E53935"]
BAR_EMPTY = "#1565C0"

TEMP_ICONS = ["", "", "", "", ""]
TEMP_COLORS = ["#42A5F5", "#42A5F5", "#F6FBFF", "#90CAF9", "#E53935"]


def span(text: str, color: str, size: str | None = None) -> str:
    attrs = f'foreground="{color}"'
    if size:
        attrs += f' size="{size}"'
    return f"<span {attrs}>{text}</span>"


def render_fs() -> None:
    parts = []
    for mp in ("/", "/home", "/var"):
        if not os.path.ismount(mp) and mp != "/":
            continue
        try:
            st = os.statvfs(mp)
            if st.f_blocks == 0:
                continue
            used = (st.f_blocks - st.f_bavail) / st.f_blocks
            idx = min(7, max(0, int(used * 8)))
            parts.append(f"{mp} {span(BLOCKS[idx], FS_COLORS[idx])}")
        except OSError:
            continue
    print("  ".join(parts), flush=True)


def read_cpu_cores() -> list[tuple[int, int]]:
    cores = []
    with open("/proc/stat", "r", encoding="utf-8") as f:
        for line in f:
            if line.startswith("cpu") and len(line) > 3 and line[3].isdigit():
                vals = [int(x) for x in line.split()[1:]]
                idle = vals[3] + (vals[4] if len(vals) > 4 else 0)
                total = sum(vals)
                cores.append((idle, total))
    return cores


def render_cpu_stream() -> None:
    prev = read_cpu_cores()
    while True:
        time.sleep(0.5)
        curr = read_cpu_cores()
        glyphs = []
        for (pi, pt), (ci, ct) in zip(prev, curr):
            dt = ct - pt
            di = ci - pi
            usage = 0.0 if dt <= 0 else (dt - di) / dt
            idx = min(7, max(0, int(usage * 8)))
            glyphs.append(span(BLOCKS[idx], CPU_COLORS[idx]))
        prev = curr
        icon = '<span size="large"></span>'
        print(f"{icon} {''.join(glyphs)}", flush=True)


def render_mem() -> None:
    info: dict[str, int] = {}
    with open("/proc/meminfo", "r", encoding="utf-8") as f:
        for line in f:
            k, v = line.split(":", 1)
            info[k] = int(v.strip().split()[0])
    total = info.get("MemTotal", 1)
    avail = info.get("MemAvailable", 0)
    used_ratio = max(0.0, min(1.0, (total - avail) / total))

    width = 15
    filled = int(round(used_ratio * width))
    chars = []
    for i in range(width):
        if i < filled:
            c_idx = min(len(BAR_COLORS) - 1, int((i / width) * len(BAR_COLORS)))
            chars.append(span("─", BAR_COLORS[c_idx]))
        elif i == filled:
            chars.append(span("|", "#FFFFFF"))
        else:
            chars.append(span("─", BAR_EMPTY))
    if filled == width:
        chars[-1] = span("|", "#FFFFFF")
    icon = '<span size="large"></span>'
    print(f"{icon} {''.join(chars)}", flush=True)


def render_temp() -> None:
    temp_c = None
    base = "/sys/class/thermal"
    if os.path.isdir(base):
        for entry in sorted(os.listdir(base)):
            if not entry.startswith("thermal_zone"):
                continue
            zpath = os.path.join(base, entry)
            try:
                with open(os.path.join(zpath, "type"), "r", encoding="utf-8") as f:
                    if f.read().strip() != "x86_pkg_temp":
                        continue
                with open(os.path.join(zpath, "temp"), "r", encoding="utf-8") as f:
                    temp_c = int(f.read().strip()) // 1000
                    break
            except OSError:
                continue

    if temp_c is None:
        print(" ?°C", flush=True)
        return

    base_t, warn_t = 30, 75
    ratio = max(0.0, min(1.0, (temp_c - base_t) / (warn_t - base_t)))
    idx = min(4, int(ratio * 5))
    icon = span(TEMP_ICONS[idx], TEMP_COLORS[idx], size="large")
    label = span(f"{temp_c}°C", "#E53935") if temp_c >= warn_t else f"{temp_c}°C"
    print(f"{icon} {label}", flush=True)


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(1)
    cmd = sys.argv[1]
    if cmd == "fs":
        render_fs()
    elif cmd == "cpu":
        render_cpu_stream()
    elif cmd == "mem":
        render_mem()
    elif cmd == "temp":
        render_temp()


if __name__ == "__main__":
    main()
