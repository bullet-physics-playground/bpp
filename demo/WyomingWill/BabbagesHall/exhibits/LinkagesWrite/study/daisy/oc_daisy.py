"""one linkage (a four-bar and up to three dyads), one pen, drawing the closed Daisy"""
import os, sys, json, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "synthesis"))
import onecrank as OC, daisy as D
P = D.closed_poly(); stroke = [tuple(p) for p in np.vstack([P, P[:1]])[::2]] + [tuple(P[0])]
OC.staged([stroke], Dmax=int(sys.argv[1]) if len(sys.argv) > 1 else 3, gens=300, log=lambda s: print(s, flush=True))
