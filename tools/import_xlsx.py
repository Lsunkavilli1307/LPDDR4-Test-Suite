#!/usr/bin/env python3
"""Import the LPDDR4 test catalog from the validation spreadsheet.

The spreadsheet (docs/source/LPDDR4_System_Validation_Suite.xlsx) is the
original test specification. This script turns it into repository files:

  tests/catalog.csv                  machine-readable index used by the runner
  tests/<NN-area>/README.md          area introduction and test list
  tests/<NN-area>/<ID>/README.md     full specification of one test
  tests/<NN-area>/<ID>/test.sh       placeholder script (only if missing)
  kernel/emctool/emctool.c           source of the helper kernel module
  docs/test-plan.md                  the full catalog as one document

Existing test.sh files are never overwritten, so implemented tests are safe.
Re-run after editing the spreadsheet:

    pip3 install openpyxl
    python3 tools/import_xlsx.py
"""
import csv
import os
import re
import stat
import sys

try:
    import openpyxl
except ImportError:
    sys.exit("openpyxl is required: pip3 install openpyxl")

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
XLSX = os.path.join(ROOT, "docs", "source", "LPDDR4_System_Validation_Suite.xlsx")

# sheet name -> (directory, id prefix, short title)
AREAS = [
    ("FSP-DVFS", "01-fsp-dvfs", "FSP", "Frequency set points and DVFS"),
    ("Data integrity", "02-data-integrity", "DI", "Data integrity and DBI"),
    ("Refresh", "03-refresh", "RF", "Refresh"),
    ("Temperature (MR4)", "04-temperature-mr4", "TMP", "Temperature sensor (MR4)"),
    ("Self-refresh (sleep)", "05-self-refresh", "SR", "Self-refresh during sleep"),
    ("Power-down (idle)", "06-power-down", "PD", "Power-down and idle states"),
    ("Boot and training", "07-boot-training", "BT", "Boot and training"),
    ("Periodic training", "08-periodic-training", "PT", "Periodic training"),
    ("Device identity", "09-device-identity", "ID", "Device identity"),
]

# Execution attributes that are not columns in the spreadsheet.
#   manual : needs an operator (power cycling, reboots, external heat)
#   long   : runs for more than about an hour
#   heat   : needs the board to be heated (fan off, stress load, heat gun)
MANUAL = {"FSP-09", "BT-01", "BT-02", "BT-03", "BT-04"}
LONG = {"FSP-04", "FSP-08", "DI-02", "RF-02", "SR-02", "SR-03", "PD-03",
        "TMP-02", "PT-01", "PT-02"}
HEAT = {"TMP-02", "TMP-03", "SR-04", "BT-03", "PT-01", "PT-02"}

ID_RE = re.compile(r"^[A-Z]+-\d+$")


def cell(v):
    return "" if v is None else str(v).strip()


def split_spec(desc):
    """Split 'description ... Spec basis: ...' into two parts."""
    m = re.search(r"\n\s*Spec basis:\s*", desc)
    if not m:
        return desc, ""
    return desc[: m.start()].strip(), desc[m.end():].strip()


def tags_for(tid, env):
    tags = []
    if env.lower().startswith("kernel"):
        tags.append("emctool")
    if tid in MANUAL:
        tags.append("manual")
    if tid in LONG:
        tags.append("long")
    if tid in HEAT:
        tags.append("heat")
    return tags


def read_sheet(ws):
    rows = [r for r in ws.iter_rows(values_only=True) if any(c is not None for c in r)]
    title = cell(rows[0][0])
    intro_lines = []
    tests = []
    for r in rows[1:]:
        first = cell(r[0])
        if ID_RE.match(first):
            desc, spec = split_spec(cell(r[2]))
            tests.append({
                "id": first,
                "name": cell(r[1]),
                "description": desc,
                "spec": spec,
                "outcome": cell(r[3]),
                "procedure": cell(r[4]),
                "environment": cell(r[5]),
            })
        elif not tests and first and first not in ("Test cases", "Test case number"):
            intro_lines.append(first)
    return title, "\n\n".join(intro_lines), tests


def write(path, text, mode=None):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text.rstrip() + "\n")
    if mode:
        os.chmod(path, mode)


def test_readme(area_dir, area_title, t, tags):
    tag_txt = ", ".join(tags) if tags else "none"
    return f"""# {t['id']}: {t['name']}

| Field | Value |
|---|---|
| Area | [{area_title}](../README.md) |
| Environment | {t['environment']} |
| Tags | {tag_txt} |
| Script | [`test.sh`](test.sh) |

## Purpose

{t['description']}

## Spec basis

{t['spec'] or 'Not given.'}

## Expected outcome (pass criteria)

{t['outcome']}

## Manual procedure

The script automates this procedure where possible. It is kept here verbatim
from the test specification so the test can always be run by hand.

```sh
{t['procedure']}
```

Run it with the suite runner:

```sh
sudo ./lpddr4-test run {t['id']}
```
"""


STUB = """#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# {tid}: {name}
# Environment: {env}
# Status: placeholder. See README.md in this directory for the full procedure.
set -uo pipefail
source "${{LPDDR4_ROOT:?run this test through ./lpddr4-test}}/lib/common.sh"

test_begin "{tid}" "{name}"
log_warn "{tid} is not automated yet. Follow README.md to run it by hand."
test_end "$NOT_IMPLEMENTED"
"""


def main():
    if not os.path.exists(XLSX):
        sys.exit(f"spreadsheet not found: {XLSX}")
    wb = openpyxl.load_workbook(XLSX, data_only=True)
    catalog = []
    plan = ["# Test plan", "",
            "Generated from `docs/source/LPDDR4_System_Validation_Suite.xlsx` "
            "by `tools/import_xlsx.py`. Do not edit by hand.", ""]

    for sheet, d, prefix, short in AREAS:
        title, intro, tests = read_sheet(wb[sheet])
        area_path = os.path.join(ROOT, "tests", d)
        table = ["| ID | Name | Environment | Tags |", "|---|---|---|---|"]
        for t in tests:
            tags = tags_for(t["id"], t["environment"])
            tdir = os.path.join(area_path, t["id"])
            write(os.path.join(tdir, "README.md"), test_readme(d, title, t, tags))
            script = os.path.join(tdir, "test.sh")
            if not os.path.exists(script):
                write(script, STUB.format(tid=t["id"], name=t["name"].replace('"', "'"),
                                          env=t["environment"]), 0o755)
            with open(script, encoding="utf-8") as f:
                implemented = "Status: placeholder" not in f.read()
            catalog.append({
                "id": t["id"], "area": d, "name": t["name"],
                "environment": "kernel" if t["environment"].lower().startswith("kernel") else "user",
                "tags": " ".join(tags),
                "status": "implemented" if implemented else "placeholder",
                "path": f"tests/{d}/{t['id']}",
            })
            table.append(f"| [{t['id']}]({t['id']}/README.md) | {t['name']} | "
                         f"{t['environment']} | {', '.join(tags)} |")
        write(os.path.join(area_path, "README.md"),
              f"# {title}\n\n{intro}\n\n## Tests\n\n" + "\n".join(table))
        plan += [f"## {title}", "", intro, ""]
        plan += ["| ID | Name | Environment | Tags |", "|---|---|---|---|"]
        plan += [f"| [{t['id']}](../tests/{d}/{t['id']}/README.md) | {t['name']} | "
                 f"{t['environment']} | {', '.join(tags_for(t['id'], t['environment']))} |"
                 for t in tests]
        plan.append("")

    with open(os.path.join(ROOT, "tests", "catalog.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=["id", "area", "name", "environment", "tags", "status", "path"],
                           lineterminator="\n")
        w.writeheader()
        w.writerows(catalog)
    write(os.path.join(ROOT, "docs", "test-plan.md"), "\n".join(plan))

    # emctool source from the Tools sheet
    for r in wb["Tools"].iter_rows(values_only=True):
        if cell(r[0]).startswith("Source:"):
            src = cell(r[1])
            if not src.startswith("// SPDX"):
                src = "// SPDX-License-Identifier: GPL-2.0-only\n" + src
            write(os.path.join(ROOT, "kernel", "emctool", "emctool.c"), src)

    n_impl = sum(1 for c in catalog if c["status"] == "implemented")
    print(f"imported {len(catalog)} tests ({n_impl} implemented) into tests/")


if __name__ == "__main__":
    main()
