"""Decode EXT_meshopt_compression in a GLB so Blender's importer can read it (Mesh2Motion CC0 clips)."""
import json, struct, sys, numpy as np, meshoptimizer as mo

def read_glb(p):
    b = open(p, 'rb').read(); chunks = []; o = 12
    while o < len(b):
        n, t = struct.unpack('<II', b[o:o + 8]); chunks.append((t, b[o + 8:o + 8 + n])); o += 8 + n
    j = json.loads(chunks[0][1]); bins = [c[1] for c in chunks[1:]]
    return j, bins

def decode(j, bins):
    src = bins[0] if bins else b''
    out = bytearray()
    for bv in j['bufferViews']:
        ext = bv.get('extensions', {}).get('EXT_meshopt_compression')
        if ext:
            data = src[ext.get('byteOffset', 0):ext.get('byteOffset', 0) + ext['byteLength']]
            cnt, st, mode = ext['count'], ext['byteStride'], ext['mode']
            if mode == 'ATTRIBUTES':
                raw = np.ascontiguousarray(mo.decode_vertex_buffer(cnt, st, data)).view(np.uint8).reshape(-1).copy()
            elif mode == 'TRIANGLES':
                raw = np.asarray(mo.decode_index_buffer(cnt, st, data)).astype({2: np.uint16, 4: np.uint32}[st]).view(np.uint8)
            else:
                raw = np.asarray(mo.decode_index_sequence(cnt, st, data)).astype({2: np.uint16, 4: np.uint32}[st]).view(np.uint8)
            f = ext.get('filter', 'NONE')
            if f == 'EXPONENTIAL':      # meshoptimizer decodeFilterExp: ldexp(signed 24-bit mantissa, signed 8-bit exponent)
                v = raw.view(np.uint32)
                m = (v << 8).view(np.int32) >> 8; e = v.view(np.int32) >> 24
                raw = np.ldexp(m.astype(np.float64), e).astype(np.float32).view(np.uint8)
            elif f == 'QUATERNION':     # meshoptimizer decodeFilterQuat (stride 8: int16 x4)
                assert st == 8
                q = raw.view(np.int16).reshape(-1, 4).astype(np.int32)
                sf = q[:, 3] | 3; ss = (1 / np.sqrt(2)) / sf.astype(np.float64)
                x, y, z = q[:, 0] * ss, q[:, 1] * ss, q[:, 2] * ss
                w = np.sqrt(np.clip(1 - x * x - y * y - z * z, 0, None))
                rnd = lambda a: np.where(a >= 0, a * 32767 + 0.5, a * 32767 - 0.5).astype(np.int32)
                qc = q[:, 3] & 3; o = np.zeros_like(q); idx = np.arange(len(q))
                for comp, off in ((rnd(x), 1), (rnd(y), 2), (rnd(z), 3), (rnd(w), 0)):
                    o[idx, (qc + off) & 3] = comp
                raw = o.astype(np.int16).view(np.uint8).reshape(-1)
            elif f != 'NONE':
                raise SystemExit('filter not handled: ' + f)
            payload = bytes(raw)[:cnt * st]
        else:
            payload = src[bv.get('byteOffset', 0):bv.get('byteOffset', 0) + bv['byteLength']]
        while len(out) % 4: out.append(0)
        bv.pop('extensions', None); bv['buffer'] = 0; bv['byteOffset'] = len(out); bv['byteLength'] = len(payload)
        out += payload
    while len(out) % 4: out.append(0)
    j['buffers'] = [{'byteLength': len(out)}]
    for k in ('extensionsUsed', 'extensionsRequired'):
        if k in j:
            j[k] = [e for e in j[k] if e != 'EXT_meshopt_compression']
            if not j[k]: del j[k]
    return j, bytes(out)

def write_glb(p, j, binb):
    js = json.dumps(j, separators=(',', ':')).encode()
    while len(js) % 4: js += b' '
    body = struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(binb), 0x004E4942) + binb
    open(p, 'wb').write(struct.pack('<III', 0x46546C67, 2, 12 + len(body)) + body)

if __name__ == '__main__':
    j, bins = read_glb(sys.argv[1]); j, b = decode(j, bins); write_glb(sys.argv[2], j, b)
