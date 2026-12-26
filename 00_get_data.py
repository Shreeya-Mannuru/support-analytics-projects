"""STEP 0 - Download the real datasets into data/. Run once.
Olist: real, anonymised Brazilian e-commerce orders. LogHub: real system logs (logpai/loghub)."""
from pathlib import Path
from urllib.request import urlretrieve

DATA = Path(__file__).parent / "data"
DATA.mkdir(exist_ok=True)

OLIST = "https://raw.githubusercontent.com/olist/work-at-olist-data/master/datasets/"
LOGHUB = "https://raw.githubusercontent.com/logpai/loghub/master/"

files = {f"olist_{t}_dataset.csv": OLIST + f"olist_{t}_dataset.csv"
         for t in ["orders", "order_items", "customers", "sellers", "order_reviews"]}
for s in ["Hadoop", "HDFS", "Zookeeper", "OpenStack"]:
    files[f"{s}_2k.log"] = f"{LOGHUB}{s}/{s}_2k.log"
    files[f"{s}_2k.log_structured.csv"] = f"{LOGHUB}{s}/{s}_2k.log_structured.csv"

for name, url in files.items():
    target = DATA / name
    if target.exists():
        print("already have", name)
        continue
    print("downloading", name)
    urlretrieve(url, target)
print("Done. Files are in", DATA)
