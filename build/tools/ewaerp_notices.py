#!/usr/bin/env python3
"""EWA OS: NOTICE files for installed files that have none (see build/tasks/ewaerp-notices.mk).

Usage: ewaerp_notices.py <list> <notice dir> <licenses dir>
  <list>        entries "<path in PRODUCT_OUT>|<notice files of the module, comma-separated>|<directory>"
  <notice dir>  $(TARGET_OUT_NOTICE_FILES)/src; the notice of <path> is <notice dir>/<path>.txt
  <licenses dir> vendor/ewaerp/licenses (GPL-2.0.txt for projects that have only MODULE_LICENSE_GPL)

For an entry without a notice file: if the module has notice files, they are used (files that the module
installs in addition to its main file, for example symlinks). Otherwise the license files of the nearest
directory that has one, from <directory> up to the root of its git project: NOTICE, or else all LICENSE*,
LICENCE* and COPYING* files. A directory with only MODULE_LICENSE_GPL gets the text of the GNU GPL version 2
(all such projects in the tree are "GPL version 2" or "version 2 or later"). Notices that exist already
(written by the build for the module's main file) are kept. The log lists every file and its sources.
"""
import os
import re
import sys

lst, dst, licdir = sys.argv[1:4]
GPL2 = os.path.join(licdir, "GPL-2.0.txt")
LICFILE = re.compile(r"^(LICEN[CS]E|COPYING)([-_.].*)?$", re.I)
# directories whose license files are not where the generic search finds them
EXTRA = {
    # x86emu (SciTech, MIT-style license) is built into v86d
    "external/v86d": ["external/v86d/x86emu/LICENSE"],
}
cache = {}


def is_project_root(d):
    return d in ("", ".", "/") or os.path.exists(os.path.join(d, ".git"))


def licenses_of(d):
    """(files, note) for directory d: the license files of the nearest directory up to the project root."""
    if d in cache:
        return cache[d]
    start = d
    res = ([], "no license file")
    while d:
        try:
            names = sorted(os.listdir(d))
        except OSError:
            names = []
        if "NOTICE" in names and os.path.isfile(os.path.join(d, "NOTICE")):
            res = ([os.path.join(d, "NOTICE")], "")
            break
        lic = [os.path.join(d, n) for n in names if LICFILE.match(n) and os.path.isfile(os.path.join(d, n))]
        if lic:
            res = (lic, "")
            break
        if "MODULE_LICENSE_GPL" in names:
            res = ([GPL2], "MODULE_LICENSE_GPL without license text: GPL-2.0")
            break
        if is_project_root(d):
            break
        d = os.path.dirname(d)
    files = list(res[0])
    for k, extra in EXTRA.items():
        if start == k or start.startswith(k + "/"):
            files += [e for e in extra if os.path.isfile(e) and e not in files]
    cache[start] = (files, res[1])
    return cache[start]


written, kept, none = 0, 0, []
by_source, notes = {}, {}
entries = open(lst).read().split()
for e in entries:
    parts = e.split("|")
    if len(parts) != 3:
        continue
    path, notices, d = parts
    out = os.path.join(dst, path + ".txt")
    if os.path.exists(out):
        kept += 1
        continue
    if notices:
        srcs, note = [n for n in notices.split(",") if n and os.path.isfile(n)], ""
    else:
        srcs, note = licenses_of(d) if d else ([], "no module directory")
    if not srcs:
        none.append((path, d, note))
        continue
    text = "\n\n".join(open(s, errors="replace").read().rstrip("\n") for s in srcs) + "\n"
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w") as f:
        f.write(text)
    written += 1
    key = ",".join(srcs)
    by_source.setdefault(key, []).append(path)
    if note:
        notes.setdefault(note, set()).add(d)
    print(f"notice\t{path}\t{key}")

for p, d, note in none:
    print(f"none\t{p}\t{d}\t{note}")
for note, dirs in sorted(notes.items()):
    print(f"note\t{note}\t{' '.join(sorted(dirs))}")
by_dir = {}
for p, d, note in none:
    by_dir[d] = by_dir.get(d, 0) + 1
print("without license file, by directory: " + ", ".join(f"{d or '-'} {n}" for d, n in sorted(by_dir.items(), key=lambda x: -x[1])[:15]))
print(f"entries {len(entries)}: notice existed {kept}, written {written} (from {len(by_source)} sources), "
      f"no license file found {len(none)}")
