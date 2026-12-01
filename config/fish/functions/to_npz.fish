function to_npz
    python -c '
import sys, csv, glob, numpy as np
from PIL import Image

rows = list(csv.reader(open(sys.argv[1])))[1:]
classes = sorted(set(r[1] for r in rows))
X, y = [], []
for r in rows:
    f = glob.glob(f"{sys.argv[2]}/{r[0]}.*")
    if f:
        X.append(np.array(Image.open(f[0]).convert("RGB").resize((64, 64))))
        y.append(classes.index(r[1]))
np.savez(sys.argv[3], x=np.array(X), y=np.array(y), classes=classes)
' $argv
end
