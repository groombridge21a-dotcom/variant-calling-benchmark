import sys
tp = sum(1 for l in open(sys.argv[1]) if not l.startswith("#"))
fp = sum(1 for l in open(sys.argv[2]) if not l.startswith("#"))
fn = sum(1 for l in open(sys.argv[3]) if not l.startswith("#"))
p = tp / (tp + fp)
r = tp / (tp + fn)
f = 2 * p * r / (p + r)
print("TP=%d FP=%d FN=%d" % (tp, fp, fn))
print("Precision=%.1f%% Recall=%.1f%% F1=%.1f%%" % (p*100, r*100, f*100))
