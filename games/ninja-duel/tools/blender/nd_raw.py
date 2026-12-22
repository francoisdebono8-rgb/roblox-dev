"""The meshes as bytes, for Studio's EditableMesh (22/12: « studio sans contrôle »).

An FBX has to be read from the Mac's disk by Studio's assistant. This way does not: the pieces modelled in
Blender are packed here, tools/envoi/mesh_rbxm.luau puts them in .rbxm files (plain text values), Studio's
import_rbxm brings them in, and tools/envoi/envoi_mesh.luau draws each one again with an EditableMesh and
publishes it as a Mesh (the assistant's own « asset:write » right). The numbers come back by name.

A piece, little endian, in Roblox's axes, its box centred on 0:
  "ND1" + a zero byte, then nv nn nc nt (u32)
  nv x 3 f32 positions, nn x 3 i8 normals (/127), nc x 3 u8 colours (sRGB), padded to 4 bytes,
  nt x 3 u32 vertices, nt x 3 u32 normals, nt x 3 u32 colours
"""
import base64, json, os, struct
import numpy as np
import zstandard


def face_normals(V, T):
    a, b, c = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]
    n = np.cross(b - a, c - a)
    return n


def unit(n):
    q = np.linalg.norm(n, axis=1, keepdims=True)
    return np.where(q > 1e-12, n / np.maximum(q, 1e-12), np.array([[0.0, 1.0, 0.0]]))


def smooth_normals(V, T):
    """A normal a vertex: its faces' normals, each by the angle it opens there (as Blender)."""
    fn = unit(face_normals(V, T))
    out = np.zeros_like(V)
    for k in range(3):
        a = V[T[:, k]]
        u, w = unit(V[T[:, (k + 1) % 3]] - a), unit(V[T[:, (k + 2) % 3]] - a)
        ang = np.arccos(np.clip((u * w).sum(1), -1, 1))
        np.add.at(out, T[:, k], fn * ang[:, None])
    return unit(out)


def pack(V, T, C, N=None, flat=None):
    """V nv x 3, T nt x 3, C nv x 3 (sRGB 0..1). N: a normal a vertex, else flat (a normal a face: `flat` says
    which face of the model each triangle is of) or smooth."""
    V = np.asarray(V, np.float64)
    T = np.asarray(T, np.int64)
    ok = (T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])
    T = T[ok]
    if N is not None:
        N, TN = unit(np.asarray(N, np.float64)), T
    elif flat is not None:
        face = np.asarray(flat, np.int64)[ok]
        n = np.zeros((face.max() + 1 if len(face) else 0, 3))
        np.add.at(n, face, face_normals(V, T))
        N, TN = unit(n), np.repeat(face[:, None], 3, 1)
    else:
        N, TN = smooth_normals(V, T), T
    q = np.clip(np.round(N * 127), -127, 127).astype(np.int8)
    q, back = np.unique(q, axis=0, return_inverse=True)
    TN = back.reshape(-1)[TN]
    col = np.clip(np.round(np.asarray(C, np.float64) * 255), 0, 255).astype(np.uint8)
    col, back = np.unique(col, axis=0, return_inverse=True)
    TC = back.reshape(-1)[T]
    # the same point twice is one vertex (its corners keep their own normals and colours)
    keep, back = np.unique(np.round(V, 4), axis=0, return_inverse=True)
    TV = back.reshape(-1)[T]
    ok = (TV[:, 0] != TV[:, 1]) & (TV[:, 1] != TV[:, 2]) & (TV[:, 0] != TV[:, 2])
    TV, TN, TC = TV[ok], TN[ok], TC[ok]
    b = b"ND1\0" + struct.pack("<4I", len(keep), len(q), len(col), len(TV))
    b += keep.astype("<f4").tobytes() + q.tobytes() + col.tobytes()
    b += b"\0" * (-len(b) % 4)
    b += TV.astype("<u4").tobytes() + TN.astype("<u4").tobytes() + TC.astype("<u4").tobytes()
    return b


CHUNK = 150000


def save(rows, out, stem, each=3.0):
    """rows: (name, bytes). JSON files of about `each` MB of text, for mesh_rbxm.luau: {name: [size, chunk, …]}."""
    os.makedirs(out, exist_ok=True)
    files, cur, weight = [], {}, 0
    z = zstandard.ZstdCompressor(level=19)
    raw = 0
    for name, b in rows:
        t = base64.b64encode(z.compress(b)).decode()
        raw += len(t)
        if cur and weight + len(t) > each * 1e6:
            files.append(cur); cur, weight = {}, 0
        cur[name] = [len(b)] + [t[i:i + CHUNK] for i in range(0, len(t), CHUNK)]
        weight += len(t)
    if cur:
        files.append(cur)
    for k, f in enumerate(files):
        json.dump(f, open(os.path.join(out, "%s%02d.json" % (stem, k + 1)), "w"))
    print(len(rows), "meshes,", raw // 1024, "KB of text in", len(files), "files")
