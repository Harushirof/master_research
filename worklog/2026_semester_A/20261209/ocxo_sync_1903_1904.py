"""alpha/beta OCXO: alone (261209_1901/1902) vs directly coupled (261209_1903/1904).
Run from the 20261209 worklog folder (WAVs next to this script).
Writes sync_1903_1904_summary.json and ocxo_alpha_beta_sync.png."""
import json, struct
from pathlib import Path
import numpy as np
from scipy import signal
from scipy.signal import firwin, fftconvolve, hilbert
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = Path(__file__).resolve().parent
NOM = 1e7 / 208
RUNS = {"beta_alone": "261209_1901", "alpha_alone": "261209_1902",
        "alpha_sync": "261209_1903", "beta_sync": "261209_1904"}
H = firwin(4001, 1000, fs=192000)


def wav_slice(path, t0, dur):
    """24-bit PCM WAV (3-byte container) slice -> (sr, total_dur, x[n, ch])."""
    with open(path, "rb") as f:
        f.read(12); fmt = None
        while True:
            cid = f.read(4); sz = struct.unpack("<I", f.read(4))[0]
            if cid == b"fmt ":
                b = f.read(sz); _, ch, sr, _, ba, bits = struct.unpack("<HHIIHH", b[:16]); fmt = (ch, sr, ba)
            elif cid == b"data":
                ch, sr, ba = fmt; n = sz // ba; f.seek(int(t0 * sr) * ba, 1)
                raw = np.frombuffer(f.read(int(dur * sr) * ba), dtype=np.uint8); raw = raw[:raw.size // 3 * 3].reshape(-1, 3)
                v = raw[:, 0].astype(np.int32) | (raw[:, 1].astype(np.int32) << 8) | (raw[:, 2].astype(np.int32) << 16)
                v = np.where(v >= 2**23, v - 2**24, v) / 2**23
                return sr, n / sr, v[:v.size // ch * ch].reshape(-1, ch)
            else:
                f.seek(sz + (sz & 1), 1)


def carrier_offsets(p, dur, step=40, span=10.0):
    out = []
    for t0 in np.arange(20, dur - span - 5, step):
        sr, _, x = wav_slice(p, t0, span); u = x.mean(1)
        ph = np.unwrap(np.angle(hilbert(u)))[20000:-20000]
        out.append((np.polyfit(np.arange(ph.size) / sr, ph, 1)[0] / (2 * np.pi) - NOM) * 208)
    return np.array(out)


def demod_full(p, fh, blk=10.0):
    """Continuous phase at 1 kS/s: complex demod at fh, 1 kHz FIR, decimate."""
    sr, dur, _ = wav_slice(p, 0, 0.01); half = 2000 / sr; out = []; t0 = 0.05
    while t0 + blk + half + 0.01 < dur:
        _, _, x = wav_slice(p, t0 - half, blk + 2 * half + 0.001); u = x.mean(1)
        t = (int((t0 - half) * sr) + np.arange(u.size)) / sr
        y = fftconvolve(u * np.exp(-2j * np.pi * fh * t), H, mode="valid")
        out.append(y[:int(blk * sr)][::192]); t0 += blk
    ph = np.unwrap(np.angle(np.concatenate(out)))
    return 0.05 + np.arange(ph.size) / 1000, ph


def block_metric(x, T=10.0):
    """<1 Hz jitter per contiguous 10 s block: std of 0.5 s bin means after a per-block line fit."""
    n = int(T * 1000); vals = []
    for i in range(5000, x.size - n + 1, n):  # blocks start at 5 s, as in ocxo_compare.py
        seg = x[i:i + n]; tt = np.arange(n) / 1000
        seg = seg - np.polyval(np.polyfit(tt, seg, 1), tt)
        vals.append(seg.reshape(-1, 500).mean(1).std())
    return np.array(vals)


D, res = {}, {}
for k, fn in RUNS.items():
    p = HERE / (fn + ".wav")
    _, dur, _ = wav_slice(p, 0, 0.01)
    offs = carrier_offsets(p, dur); fh = NOM + offs.mean() / 208
    tt, ph = demod_full(p, fh)
    x = (ph - np.polyval(np.polyfit(tt, ph, 1), tt)) / (2 * np.pi * fh)
    n = x.size // 100 * 100
    b = block_metric(x) * 1e12
    fP, P = signal.welch(x, fs=1000, nperseg=10000, detrend="linear")
    D[k] = dict(t10=tt[:n].reshape(-1, 100).mean(1), x10=x[:n].reshape(-1, 100).mean(1), b=b, fP=fP, P=P)
    res[k] = dict(file=fn, carrier_offset_Hz=round(float(offs.mean()), 4),
                  lt1Hz_block_median_ps=round(float(np.median(b)), 1), n_blocks=int(b.size))
    print(k, res[k])
json.dump(res, open(HERE / "sync_1903_1904_summary.json", "w"), indent=1)

CA, CB, GR = "#1f5fa8", "#d1495b", "#9a9a9a"
fig, ((axA, axB), (axC, axD)) = plt.subplots(2, 2, figsize=(7.2, 5.4))
for ax, ka, ks, c in [(axA, "alpha_alone", "alpha_sync", CA), (axB, "beta_alone", "beta_sync", CB)]:
    ax.plot(D[ka]["t10"], D[ka]["x10"] * 1e9, color=GR, lw=0.9, label="alone")
    ax.plot(D[ks]["t10"], D[ks]["x10"] * 1e9, color=c, lw=1.3, label="coupled")
    ax.set_xlabel("time in recording (s)"); ax.set_ylabel("time error (ns)"); ax.legend(frameon=False)
order = [("alpha_alone", GR), ("alpha_sync", CA), ("beta_alone", GR), ("beta_sync", CB)]
for i, (k, col) in enumerate(order):
    v = D[k]["b"]
    axC.scatter(i + np.random.default_rng(i).uniform(-0.13, 0.13, v.size), v, s=9, color=col)
    axC.plot([i - 0.28, i + 0.28], [np.median(v)] * 2, color="k", lw=1.6)
axC.set_yscale("log"); axC.set_xticks(range(4)); axC.set_xticklabels(["α alone", "α coupled", "β alone", "β coupled"])
axC.set_ylabel("<1 Hz jitter (ps)")
for k, col in order:
    m = (D[k]["fP"] > 146) & (D[k]["fP"] < 152)
    axD.semilogy(D[k]["fP"][m], np.sqrt(D[k]["P"][m]) * 1e12, color=col)
axD.set_xlabel("frequency (Hz)"); axD.set_ylabel("time-error ASD (ps/√Hz)")
fig.tight_layout(); fig.savefig(HERE / "ocxo_alpha_beta_sync.png", dpi=300)
