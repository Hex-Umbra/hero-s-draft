"""Le montage de la video de demonstration de Devastation (2026-12-07) : la Frappe temeraire du Berserker, sa grande hache
embrasee, la couche amplify de sa majeure.

    python montage_video.py serve <dossier_de_travail> <port>   # sert ce dossier, recoit les images encodees
    python montage_video.py mux <dossier_de_travail> <sortie.mp4>

video.html encode chaque image en H.264 avec WebCodecs et envoie en POST /upload/chunks.bin (les images encodees,
bout a bout) et /upload/index.json (leur taille, leur drapeau d'image cle, leur horodatage et la configuration du
decodeur, avcC). serve les range dans <dossier_de_travail> ; mux les assemble en un MP4 ordinaire, non fragmente,
sans rien reencoder. Aucune dependance : ni ffmpeg ni bibliotheque.
"""
import base64
import http.server
import json
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def box(kind, *payload):
    body = b"".join(payload)
    return struct.pack(">I", 8 + len(body)) + kind + body


def full(kind, version, flags, *payload):
    return box(kind, struct.pack(">I", (version << 24) | flags), *payload)


MATRIX = struct.pack(">9I", 0x10000, 0, 0, 0, 0x10000, 0, 0, 0, 0x40000000)


def mux(work, out):
    with open(os.path.join(work, "index.json"), encoding="utf-8") as fh:
        idx = json.load(fh)
    with open(os.path.join(work, "chunks.bin"), "rb") as fh:
        data = fh.read()
    sizes, keys, times = idx["sizes"], idx["keys"], idx["times"]
    w, h, fps = idx["width"], idx["height"], idx["fps"]
    n = len(sizes)
    assert sum(sizes) == len(data), "chunks.bin ne correspond pas a index.json"
    avcc = base64.b64decode(idx["avcC"])

    # L'ordre de decodage est celui de l'encodeur ; l'horodatage donne l'ordre d'affichage.
    frame_us = 1e6 / fps
    pts = [round(t / frame_us) for t in times]
    dts = list(range(n))
    shift = max(0, max(d - p for p, d in zip(pts, dts)))
    offsets = [p + shift - d for p, d in zip(pts, dts)]
    duration = n  # en images, a l'echelle de temps fps

    ftyp = box(b"ftyp", b"isom", struct.pack(">I", 0x200), b"isomiso2avc1mp41")
    mdat_header = struct.pack(">I", 8 + len(data)) + b"mdat"
    chunk_offset = len(ftyp) + len(mdat_header)

    avc1 = box(b"avc1", b"\0" * 6, struct.pack(">H", 1), b"\0" * 16, struct.pack(">HH", w, h),
               struct.pack(">II", 0x480000, 0x480000), b"\0" * 4, struct.pack(">H", 1), b"\0" * 32,
               struct.pack(">Hh", 0x18, -1), box(b"avcC", avcc))
    stsd = full(b"stsd", 0, 0, struct.pack(">I", 1), avc1)
    stts = full(b"stts", 0, 0, struct.pack(">III", 1, n, 1))
    sync = [i + 1 for i, k in enumerate(keys) if k]
    stss = full(b"stss", 0, 0, struct.pack(">I", len(sync)), b"".join(struct.pack(">I", s) for s in sync))
    stsc = full(b"stsc", 0, 0, struct.pack(">IIII", 1, 1, n, 1))
    stsz = full(b"stsz", 0, 0, struct.pack(">II", 0, n), b"".join(struct.pack(">I", s) for s in sizes))
    stco = full(b"stco", 0, 0, struct.pack(">II", 1, chunk_offset))
    tables = [stsd, stts]
    if any(offsets):
        runs = []
        for o in offsets:
            if runs and runs[-1][1] == o:
                runs[-1][0] += 1
            else:
                runs.append([1, o])
        tables.append(full(b"ctts", 0, 0, struct.pack(">I", len(runs)),
                           b"".join(struct.pack(">II", c, o) for c, o in runs)))
    tables += [stss, stsc, stsz, stco]
    stbl = box(b"stbl", *tables)

    dinf = box(b"dinf", full(b"dref", 0, 0, struct.pack(">I", 1), full(b"url ", 0, 1)))
    minf = box(b"minf", full(b"vmhd", 0, 1, b"\0" * 8), dinf, stbl)
    hdlr = full(b"hdlr", 0, 0, b"\0" * 4, b"vide", b"\0" * 12, b"Video\0")
    mdhd = full(b"mdhd", 0, 0, struct.pack(">IIII", 0, 0, fps, duration), struct.pack(">HH", 0x55C4, 0))
    mdia = box(b"mdia", mdhd, hdlr, minf)
    movie_ms = round(duration * 1000 / fps)
    edts = b""
    if shift:
        edts = box(b"edts", full(b"elst", 0, 0, struct.pack(">IIIhh", 1, movie_ms, shift, 1, 0)))
    tkhd = full(b"tkhd", 0, 3, struct.pack(">IIIII", 0, 0, 1, 0, movie_ms), b"\0" * 8,
                struct.pack(">hhhH", 0, 0, 0, 0), MATRIX, struct.pack(">II", w << 16, h << 16))
    trak = box(b"trak", tkhd, edts, mdia)
    mvhd = full(b"mvhd", 0, 0, struct.pack(">IIII", 0, 0, 1000, movie_ms), struct.pack(">IH", 0x10000, 0x100),
                b"\0" * 10, MATRIX, b"\0" * 24, struct.pack(">I", 2))
    moov = box(b"moov", mvhd, trak)

    with open(out, "wb") as fh:
        fh.write(ftyp + mdat_header)
        fh.write(data)
        fh.write(moov)
    print(f"{out} : {n} images, {n / fps:.2f} s, {len(sync)} images cles, decalage {shift}, "
          f"{os.path.getsize(out) / 1e6:.1f} Mo")


def serve(work, port):
    os.makedirs(work, exist_ok=True)

    class Handler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *a, **kw):
            super().__init__(*a, directory=HERE, **kw)

        def do_POST(self):
            name = os.path.basename(self.path.split("/upload/", 1)[-1])
            if "/upload/" not in self.path or name not in ("chunks.bin", "index.json"):
                self.send_error(404)
                return
            data = self.rfile.read(int(self.headers.get("Content-Length", 0)))
            with open(os.path.join(work, name), "wb") as fh:
                fh.write(data)
            print("recu", name, len(data), flush=True)
            self.send_response(200)
            self.send_header("Content-Length", "2")
            self.end_headers()
            self.wfile.write(b"ok")

    http.server.ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()


if __name__ == "__main__":
    command, work = sys.argv[1], os.path.abspath(sys.argv[2])
    if command == "serve":
        serve(work, int(sys.argv[3]))
    else:
        mux(work, os.path.abspath(sys.argv[3]))
