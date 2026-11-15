#!/usr/bin/env python3
"""EWA OS: NOTICE files for installed files that have none (see build/tasks/ewaerp-notices.mk).

Usage: ewaerp_notices.py <list> <notice dir> <licenses dir> <product out>
  <list>         entries "<path in PRODUCT_OUT>|<notice files of the module, comma-separated>|<directory>"
  <notice dir>   $(TARGET_OUT_NOTICE_FILES)/src; the notice of <path> is <notice dir>/<path>.txt
  <licenses dir> vendor/ewaerp/licenses (GPL-2.0.txt for projects that have only MODULE_LICENSE_GPL)
  <product out>  $(PRODUCT_OUT); all files are installed when this runs

1. Every entry of the list (the installed files of modules and of PRODUCT_COPY_FILES) without a notice: if
   its module has notice files, they are used (files that a module installs besides its main file, such as
   symlinks); otherwise the license files of the nearest directory that has one, from <directory> up to the
   root of its git project: NOTICE, or else all LICENSE*, LICENCE* and COPYING* files. A directory with only
   MODULE_LICENSE_GPL gets the text of the GNU GPL version 2 (all such projects in the tree are "GPL version
   2" or "version 2 or later").
2. Every other file of the system image and the root (files that modules create with a post-install
   command): a symbolic link gets the notice of its target; the files below a directory of DIRS get the
   license of the project that installs them. The kernel modules (lib/modules) get their notice in
   device/generic/common/build/tasks/kernel.mk.
Notices that exist already (written by the build for the module's main file) are kept. The log lists every
file and its sources.
"""
import os
import re
import sys

lst, dst, licdir, pout = sys.argv[1:5]
GPL2 = os.path.join(licdir, "GPL-2.0.txt")
LICFILE = re.compile(r"^(LICEN[CS]E|COPYING)([-_.].*)?$", re.I)
# license files that the generic search does not find
EXTRA = {
    "external/v86d": ["external/v86d/x86emu/LICENSE"],   # x86emu (SciTech, MIT-style) is built into v86d
    "external/mesa": ["external/mesa/docs/license.rst"],
}
# directories of the image whose files are installed by a post-install command of a module
DIRS = {
    "system/usr/share/alsa/": "external/alsa-lib",      # configuration of alsa-lib (installed with libasound)
}
HYPHEN = "external/hyphenation-patterns"                 # one license per language directory
cache = {}


def is_project_root(d):
    return d in ("", ".", "/") or os.path.exists(os.path.join(d, ".git"))


def licenses_of(d):
    """(files, note) for directory d: the license files of the nearest directory up to the project root."""
    if d in cache:
        return cache[d]
    start = d
    files, note = [], "no license file"
    while d:
        try:
            names = sorted(os.listdir(d))
        except OSError:
            names = []
        if "NOTICE" in names and os.path.isfile(os.path.join(d, "NOTICE")):
            files, note = [os.path.join(d, "NOTICE")], ""
            break
        lic = [os.path.join(d, n) for n in names if LICFILE.match(n) and os.path.isfile(os.path.join(d, n))]
        if lic:
            files, note = lic, ""
            break
        if "MODULE_LICENSE_GPL" in names:
            files, note = [GPL2], "MODULE_LICENSE_GPL without license text: GPL-2.0"
            break
        if is_project_root(d):
            break
        d = os.path.dirname(d)
    for k, extra in EXTRA.items():
        if start == k or start.startswith(k + "/"):
            add = [e for e in extra if os.path.isfile(e) and e not in files]
            if add:
                files = files + add
                if note == "no license file":
                    note = ""
    cache[start] = (files, note)
    return cache[start]


def hyphenation(path):
    """License of a hyphenation pattern (system/usr/hyphen-data/hyph-<language>.hyb or .lic.txt)."""
    name = os.path.basename(path)
    if not name.startswith("hyph-"):
        return []
    lang = name[5:].split(".")[0].lower()
    dirs = {n.lower(): n for n in os.listdir(HYPHEN) if os.path.isdir(os.path.join(HYPHEN, n))}
    parts = lang.split("-")
    cands = ["-".join(parts[:i]) for i in range(len(parts), 0, -1)] + [parts[-1]]   # und-ethi -> ethi
    for c in cands:
        if c in dirs:
            f = os.path.join(HYPHEN, dirs[c], "NOTICE")
            return [f] if os.path.isfile(f) else []
    return []


written, kept, none = 0, 0, []
by_source, notes = {}, {}


def write(path, srcs, why):
    global written
    out = os.path.join(dst, path + ".txt")
    text = "\n\n".join(open(s, errors="replace").read().rstrip("\n") for s in srcs) + "\n"
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w") as f:
        f.write(text)
    written += 1
    key = ",".join(srcs)
    by_source.setdefault(key, []).append(path)
    print(f"notice\t{path}\t{key}\t{why}")


# 1. installed files of modules and of PRODUCT_COPY_FILES
listed = set()
entries = open(lst).read().split()
for e in entries:
    parts = e.split("|")
    if len(parts) != 3:
        continue
    path, notices, d = parts
    listed.add(path)
    if os.path.exists(os.path.join(dst, path + ".txt")):
        kept += 1
        continue
    if notices:
        srcs, note = [n for n in notices.split(",") if n and os.path.isfile(n)], ""
    elif d == HYPHEN and hyphenation(path):
        srcs, note = hyphenation(path), ""
    else:
        srcs, note = licenses_of(d) if d else ([], "no module directory")
    if not srcs:
        none.append((path, d, note))
        continue
    if note:
        notes.setdefault(note, set()).add(d)
    write(path, srcs, "module")


# 2. other files of the image (post-install commands): symlinks and DIRS
def target_notice(path):
    """Notice file of the target of the symlink <path> (relative to PRODUCT_OUT), if it has one."""
    t = os.readlink(os.path.join(pout, path))
    if t.startswith("/"):
        rel = t.lstrip("/")
        if not rel.startswith("system/"):            # /vendor and others are below system/ in this image
            rel = "system/" + rel
    else:
        rel = os.path.normpath(os.path.join(os.path.dirname(path), t))
    n = os.path.join(dst, rel + ".txt")
    return n if os.path.isfile(n) else None


extra_none = []
for top in ("system", "root"):
    for root, dirs, files in os.walk(os.path.join(pout, top)):
        rel_root = os.path.relpath(root, pout)
        if rel_root == "system/lib/modules" or rel_root.startswith("system/lib/modules/"):
            dirs[:] = []
            continue
        for fn in files + [x for x in dirs if os.path.islink(os.path.join(root, x))]:
            path = os.path.join(rel_root, fn)
            if path in listed or os.path.exists(os.path.join(dst, path + ".txt")):
                continue
            full = os.path.join(pout, path)
            if os.path.islink(full):
                n = target_notice(path)
                if n:
                    write(path, [n], "symlink")
                    continue
            d = next((v for k, v in DIRS.items() if path.startswith(k)), None)
            if d:
                srcs, note = licenses_of(d)
                if srcs:
                    write(path, srcs, "directory")
                    continue
            extra_none.append(path)

for p, d, note in none:
    print(f"none\t{p}\t{d}\t{note}")
for p in extra_none:
    print(f"none-unlisted\t{p}")
for note, dirs in sorted(notes.items()):
    print(f"note\t{note}\t{' '.join(sorted(dirs))}")
by_dir = {}
for p, d, note in none:
    by_dir[d] = by_dir.get(d, 0) + 1
print("listed files without license file, by directory: " +
      ", ".join(f"{d or '-'} {n}" for d, n in sorted(by_dir.items(), key=lambda x: -x[1])[:15]))
print(f"entries {len(entries)}: notice existed {kept}, written {written} (from {len(by_source)} sources), "
      f"listed without license file {len(none)}, other files without notice {len(extra_none)}")
