#!/usr/bin/env python3
"""Concatenate src/parts in load order into dist/Eclipse.lua."""

import os

PARTS = [
    '01_core.lua',
    '02_window.lua',
    '03_toggle.lua',
    '04_slider.lua',
    '05_widgets.lua',
    '06_list.lua',
    '07_init.lua',
]

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, 'src', 'parts')
TARGET_DIR = os.path.join(ROOT, 'dist')
TARGET = os.path.join(TARGET_DIR, 'Eclipse.lua')

def build():
    chunks = []
    for name in PARTS:
        path = os.path.join(SOURCE, name)
        with open(path, encoding='utf-8') as handle:
            chunks.append(handle.read())
    os.makedirs(TARGET_DIR, exist_ok=True)
    content = ''.join(chunks)
    with open(TARGET, 'w', encoding='utf-8') as handle:
        handle.write(content)
    return content

if __name__ == '__main__':
    content = build()
    print('%s: %d lines, %d bytes' % (TARGET, content.count('\n') + 1, len(content)))
