import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vc_common as C
from PIL import Image
import numpy as np
D = sys.argv[1]; man = json.load(open(os.path.join(D, sys.argv[2])))
cuts = tuple(float(x) for x in sys.argv[3].split(",")) if len(sys.argv) > 3 else (0.42, 0.80)
st = C.post_dir(D, man["names"], cuts)
for s in st: print(s)
