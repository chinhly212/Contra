#!/usr/bin/env python3
"""List app-owned classes and declared method names from Android DEX files.
Usage: python dex_class_map.py classes.dex [classes2.dex ...]
No third-party packages required. This is an inventory tool, not a decompiler.
"""
import struct
import sys
from pathlib import Path

PREFIX = "Lcom/tieuhongtuyen/vtranslate/"

def parse(path):
    data = Path(path).read_bytes()
    if data[:4] != b"dex\n":
        raise ValueError(f"{path}: not a DEX file")
    u32 = lambda off: struct.unpack_from("<I", data, off)[0]

    def uleb(off):
        value = shift = 0
        while True:
            byte = data[off]
            off += 1
            value |= (byte & 0x7f) << shift
            if byte < 0x80:
                return value, off
            shift += 7

    string_count, string_off = u32(56), u32(60)
    type_count, type_off = u32(64), u32(68)
    method_count, method_off = u32(88), u32(92)
    class_count, class_off = u32(96), u32(100)

    strings = []
    for i in range(string_count):
        off = u32(string_off + 4 * i)
        _, off = uleb(off)
        end = data.index(0, off)
        strings.append(data[off:end].decode("utf-8", "replace"))
    types = [strings[u32(type_off + 4 * i)] for i in range(type_count)]
    methods = []
    for i in range(method_count):
        class_idx, proto_idx, name_idx = struct.unpack_from("<HHI", data, method_off + 8 * i)
        methods.append((types[class_idx], strings[name_idx], proto_idx))

    def declared_methods(off):
        if not off:
            return []
        static_fields, off = uleb(off)
        instance_fields, off = uleb(off)
        direct_methods, off = uleb(off)
        virtual_methods, off = uleb(off)
        for count in (static_fields, instance_fields):
            for _ in range(count):
                _, off = uleb(off)
                _, off = uleb(off)
        found = []
        for count in (direct_methods, virtual_methods):
            idx = 0
            for _ in range(count):
                diff, off = uleb(off)
                _, off = uleb(off)
                code_off, off = uleb(off)
                idx += diff
                _, name, proto = methods[idx]
                found.append((name, proto, bool(code_off)))
        return found

    result = []
    for i in range(class_count):
        off = class_off + 32 * i
        descriptor = types[u32(off)]
        if descriptor.startswith(PREFIX):
            result.append((descriptor, declared_methods(u32(off + 24))))
    return result

if __name__ == "__main__":
    for filename in sys.argv[1:]:
        classes = parse(filename)
        print(f"## {filename}: {len(classes)} app-owned classes")
        for descriptor, methods in classes:
            print("\n" + descriptor[1:-1].replace("/", "."))
            for name, proto, has_code in methods:
                suffix = "" if has_code else " [abstract/native]"
                print(f"  {name} (proto#{proto}){suffix}")
