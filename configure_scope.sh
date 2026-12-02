#!/usr/bin/env bash
set -euo pipefail

# Retargets catalog.yaml, OKF bundle namespace/links, and SQL dataset references
# to a new Google Cloud project, region, context set ID, and BigQuery location.
#
# Usage:
#   ./configure_scope.sh <PROJECT_ID> <REGION> <ENTRY_GROUP_ID> [BQ_LOCATION] [BQ_PROJECT] [BQ_DATASET]
#
# Example (Joonix project using public BigQuery dataset):
#   ./configure_scope.sh my-joonix-project us-central1 my-context-set us bigquery-public-data thelook

if [ "$#" -lt 3 ] || [ "$#" -gt 6 ]; then
  echo "Usage: $0 <PROJECT_ID> <REGION> <ENTRY_GROUP_ID> [BQ_LOCATION] [BQ_PROJECT] [BQ_DATASET]" >&2
  exit 1
fi

NEW_PROJECT="$1"
NEW_REGION="$2"
NEW_EG="$3"
NEW_BQ_LOC="${4:-us}"
NEW_BQ_PROJECT="${5:-$NEW_PROJECT}"
NEW_BQ_DATASET="${6:-thelook}"

python3 - "$NEW_PROJECT" "$NEW_REGION" "$NEW_EG" "$NEW_BQ_LOC" "$NEW_BQ_PROJECT" "$NEW_BQ_DATASET" <<'PY'
import pathlib, re, shutil, sys

new_proj, new_reg, new_eg, new_bq_loc, new_bq_proj, new_bq_ds = sys.argv[1:]
root = pathlib.Path.cwd()

manifest = root / "catalog.yaml"
m = re.search(r"^scope:\s*entryGroup\.([^.\s]+)\.([^.\s]+)\.([^.\s]+)", manifest.read_text(), re.M)
if not m:
    raise SystemExit("Could not parse scope: entryGroup.<project>.<region>.<entryGroup> in catalog.yaml")
old_proj, old_reg, old_eg = m.groups()
old_ns = f"{old_eg}/{old_proj}/{old_reg}"
new_ns = f"{new_eg}/{new_proj}/{new_reg}"

# Detect existing BQ project/dataset/location from any Table Context file
old_bq_proj, old_bq_loc, old_bq_ds = old_proj, "us", "thelook"
for p in (root / "bundle").rglob("*.md"):
    text = p.read_text()
    rm = re.search(
        r"projects/([^/]+)/locations/([^/]+)/entryGroups/@bigquery/entries/bigquery\.googleapis\.com/projects/([^/]+)/datasets/([^/]+)/tables/",
        text,
    )
    if rm:
        old_bq_proj, old_bq_loc, _, old_bq_ds = rm.groups()
        break

# Update catalog.yaml
manifest.write_text(f"scope: entryGroup.{new_proj}.{new_reg}.{new_eg}\nlayout: okf\n")

# Move bundle/<old_ns> -> bundle/<new_ns>
old_ns_dir = root / "bundle" / old_ns
new_ns_dir = root / "bundle" / new_ns
if old_ns_dir.exists() and old_ns_dir != new_ns_dir:
    new_ns_dir.parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(old_ns_dir), str(new_ns_dir))
    # Prune empty ancestor dirs under bundle/
    for parent in [old_ns_dir.parent, old_ns_dir.parent.parent]:
        if parent != root / "bundle" and parent.exists() and not any(parent.iterdir()):
            parent.rmdir()

# Move assets/bigquery/<old_bq_proj>/<old_bq_ds>[.md] -> <new_bq_proj>/<new_bq_ds>[.md]
bq_base = new_ns_dir / "assets" / "bigquery"
old_ds_md = bq_base / old_bq_proj / f"{old_bq_ds}.md"
new_ds_md = bq_base / new_bq_proj / f"{new_bq_ds}.md"
old_ds_dir = bq_base / old_bq_proj / old_bq_ds
new_ds_dir = bq_base / new_bq_proj / new_bq_ds

if old_ds_md.exists() and old_ds_md != new_ds_md:
    new_ds_md.parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(old_ds_md), str(new_ds_md))
if old_ds_dir.exists() and old_ds_dir != new_ds_dir:
    new_ds_dir.parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(old_ds_dir), str(new_ds_dir))
old_proj_dir = bq_base / old_bq_proj
if old_proj_dir.exists() and old_proj_dir != bq_base / new_bq_proj and not any(old_proj_dir.iterdir()):
    old_proj_dir.rmdir()

# Rewrite references in bundle/, models/, sql/, pipelines/, src/, docs/
replacements = [
    (f"projects/{old_bq_proj}/locations/{old_bq_loc}/entryGroups/@bigquery/entries/bigquery.googleapis.com/projects/{old_bq_proj}/datasets/{old_bq_ds}/",
     f"projects/{new_bq_proj}/locations/{new_bq_loc}/entryGroups/@bigquery/entries/bigquery.googleapis.com/projects/{new_bq_proj}/datasets/{new_bq_ds}/"),
    (f"assets/bigquery/{old_bq_proj}/{old_bq_ds}", f"assets/bigquery/{new_bq_proj}/{new_bq_ds}"),
    (f"{old_bq_proj}.{old_bq_ds}", f"{new_bq_proj}.{new_bq_ds}"),
    (old_ns, new_ns),
]

for rel in ["bundle", "models", "sql", "pipelines", "src", "docs"]:
    d = root / rel
    if not d.exists():
        continue
    for f in d.rglob("*"):
        if not f.is_file():
            continue
        content = f.read_text()
        updated = content
        for src, dst in replacements:
            updated = updated.replace(src, dst)
        if updated != content:
            f.write_text(updated)

print(f"Updated scope to entryGroup.{new_proj}.{new_reg}.{new_eg} (BQ: {new_bq_proj}.{new_bq_ds} in {new_bq_loc})")
PY
