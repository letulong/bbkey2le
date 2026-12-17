import sys, struct, subprocess

src, out_bin = sys.argv[1], sys.argv[2]
obj = out_bin + ".o"
subprocess.check_call([
    "clang", "-x", "c", "--target=aarch64-none-elf",
    "-O2", "-ffreestanding", "-fno-builtin", "-fno-stack-protector",
    "-fno-asynchronous-unwind-tables", "-fno-jump-tables",
    "-c", src, "-o", obj
])

data = open(obj, "rb").read()
e_shoff = struct.unpack_from("<Q", data, 40)[0]
e_shentsize, e_shnum, e_shstrndx = struct.unpack_from("<HHH", data, 58)
def sec(i):
    return struct.unpack_from("<IIQQQQIIQQ", data, e_shoff + i * e_shentsize)
shstr_off = sec(e_shstrndx)[4]
def sname(noff):
    return data[shstr_off + noff:data.find(b"\x00", shstr_off + noff)].decode()

secs = [sec(i) for i in range(e_shnum)]
names = [sname(s[0]) for s in secs]

BASE = 0x400000
HDR_SIZE = 0x1000
vaddr = BASE + HDR_SIZE
blob = bytearray()
sec_vaddr = {}

for i, s in enumerate(secs):
    sh_type, sh_flags, _, _, sh_off, sh_size, _, _, sh_align, _ = s[1], s[2], s[3], s[4], s[4], s[5], s[6], s[7], max(16, s[8]), s[9]
    if (sh_flags & 0x2) and sh_size > 0:
        if (sh_flags & 0x1):  # SHF_WRITE - forbid writable globals/bss so segment stays strictly R+X
            raise RuntimeError(f"Writable section {names[i]} not allowed in pure-RX ELF")
        pad = (sh_align - (len(blob) % sh_align)) % sh_align
        blob.extend(b"\x00" * pad)
        sec_vaddr[i] = vaddr + len(blob)
        if s[1] == 8:
            raise RuntimeError(f"NOBITS section {names[i]} not allowed")
        blob.extend(data[s[4]:s[4] + sh_size])

symtab_i = next(i for i, s in enumerate(secs) if s[1] == 2)
strtab_i = secs[symtab_i][6]
strtab = data[secs[strtab_i][4]:secs[strtab_i][4] + secs[strtab_i][5]]
def sym(idx):
    off = secs[symtab_i][4] + idx * 24
    st_name, st_info, st_other, st_shndx, st_value, st_size = struct.unpack_from("<IBBHQQ", data, off)
    name = strtab[st_name:strtab.find(b"\x00", st_name)].decode()
    if st_shndx == 0:
        raise RuntimeError(f"Undefined symbol: {name}")
    addr = (sec_vaddr.get(st_shndx, 0) + st_value) if st_shndx < 0xff00 else st_value
    return name, addr

entry = next(sym(idx)[1] for idx in range(1, secs[symtab_i][5] // 24) if sym(idx)[0] == "_start")

for i, s in enumerate(secs):
    if s[1] != 4: continue
    target_sec = s[7]
    if target_sec not in sec_vaddr: continue
    tbase = sec_vaddr[target_sec] - (BASE + HDR_SIZE)
    for r in range(0, s[5], 24):
        r_offset, r_info, r_addend = struct.unpack_from("<QQq", data, s[4] + r)
        rtype = r_info & 0xffffffff
        rsym = r_info >> 32
        _, sym_addr = sym(rsym)
        S = sym_addr + r_addend
        P = BASE + HDR_SIZE + tbase + r_offset
        off = tbase + r_offset
        if rtype in (283, 282):
            imm26 = ((S - P) >> 2) & 0x03ffffff
            insn = struct.unpack_from("<I", blob, off)[0]
            struct.pack_into("<I", blob, off, (insn & 0xfc000000) | imm26)
        elif rtype == 275:
            page_diff = ((S & ~0xfff) - (P & ~0xfff)) >> 12
            immlo = (page_diff & 0x3) << 29
            immhi = ((page_diff >> 2) & 0x7ffff) << 5
            insn = struct.unpack_from("<I", blob, off)[0]
            struct.pack_into("<I", blob, off, (insn & 0x9f00001f) | immlo | immhi)
        elif rtype == 277:
            imm12 = (S & 0xfff) << 10
            insn = struct.unpack_from("<I", blob, off)[0]
            struct.pack_into("<I", blob, off, (insn & 0xffc003ff) | imm12)
        elif rtype == 286:
            imm12 = ((S & 0xfff) >> 3) << 10
            insn = struct.unpack_from("<I", blob, off)[0]
            struct.pack_into("<I", blob, off, (insn & 0xffc003ff) | imm12)
        elif rtype == 284:
            imm12 = (S & 0xfff) << 10
            insn = struct.unpack_from("<I", blob, off)[0]
            struct.pack_into("<I", blob, off, (insn & 0xffc003ff) | imm12)
        elif rtype == 285:
            imm12 = ((S & 0xfff) >> 2) << 10
            insn = struct.unpack_from("<I", blob, off)[0]
            struct.pack_into("<I", blob, off, (insn & 0xffc003ff) | imm12)
        elif rtype == 299:  # LDST128_ABS_LO12_NC
            imm12 = ((S & 0xfff) >> 4) << 10
            insn = struct.unpack_from("<I", blob, off)[0]
            struct.pack_into("<I", blob, off, (insn & 0xffc003ff) | imm12)
        elif rtype == 257:
            struct.pack_into("<Q", blob, off, S)
        else:
            raise RuntimeError(f"Unsupported reloc type {rtype} for {sym(rsym)[0]}")

file_sz = HDR_SIZE + len(blob)
# e_phnum = 2: PT_LOAD (PF_R|PF_X=5) + PT_GNU_STACK (PF_R|PF_W=6)
ehdr = struct.pack("<16sHHIQQQIHHHHHH",
    b"\x7fELF\x02\x01\x01" + b"\x00"*9,
    2, 183, 1, entry, 64, 0, 0, 64, 56, 2, 64, 0, 0)
phdr_load = struct.pack("<IIQQQQQQ",
    1, 5, 0, BASE, BASE, file_sz, file_sz, 0x1000)
phdr_stack = struct.pack("<IIQQQQQQ",
    0x6474e551, 6, 0, 0, 0, 0, 0, 16)
out = bytearray(HDR_SIZE)
out[0:len(ehdr)] = ehdr
out[64:64+len(phdr_load)] = phdr_load
out[64+56:64+56+len(phdr_stack)] = phdr_stack
out.extend(blob)
open(out_bin, "wb").write(out)
print(f"Built RX ELF {out_bin}: entry={hex(entry)} size={len(out)}")
