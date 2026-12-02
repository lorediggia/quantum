function to_npz
    python -c '
import sys, csv, os, numpy as np
from PIL import Image

with open(sys.argv[1]) as f: rows = list(csv.reader(f))[1:]
classes = sorted({r[1] for r in rows})
idx = {c: i for i, c in enumerate(classes)}
files = {}
for n in sorted(os.listdir(sys.argv[2])): files.setdefault(os.path.splitext(n)[0], n)
X, y = [], []
for r in rows:
    if r[0] in files:
        X.append(np.asarray(Image.open(os.path.join(sys.argv[2], files[r[0]])).convert("RGB").resize((64, 64))))
        y.append(idx[r[1]])
np.savez(sys.argv[3], x=np.array(X), y=np.array(y), classes=classes)
' $argv
end
