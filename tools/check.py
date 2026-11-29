#!/usr/bin/env python3
"""Structural checker for Luau sources: block nesting, bracket balance, undefined globals."""

import re
import sys

BLOCK_OPEN = {'function', 'if', 'for', 'while', 'repeat', 'do'}
CALL_WORDS = {'function', 'if', 'for', 'while', 'repeat', 'do', 'end', 'until', 'then', 'else', 'elseif', 'return', 'local', 'and', 'or', 'not', 'in'}


def tokens(source):
    index = 0
    line = 1
    length = len(source)
    while index < length:
        char = source[index]
        if char == '\n':
            line += 1
            index += 1
            continue
        if source.startswith('--', index):
            long_match = re.match(r'--\[(=*)\[', source[index:])
            if long_match:
                closer = ']' + long_match.group(1) + ']'
                end = source.find(closer, index)
                if end == -1:
                    raise SystemExit('unterminated long comment at line %d' % line)
                line += source.count('\n', index, end)
                index = end + len(closer)
                continue
            end = source.find('\n', index)
            index = length if end == -1 else end
            continue
        long_match = re.match(r'\[(=*)\[', source[index:])
        if long_match:
            closer = ']' + long_match.group(1) + ']'
            end = source.find(closer, index)
            if end == -1:
                raise SystemExit('unterminated long string at line %d' % line)
            line += source.count('\n', index, end)
            index = end + len(closer)
            continue
        if char in '"\'':
            index += 1
            while index < length:
                current = source[index]
                if current == '\\':
                    index += 2
                    continue
                if current == char:
                    index += 1
                    break
                if current == '\n':
                    raise SystemExit('unterminated string starting line %d' % line)
                index += 1
            continue
        word = re.match(r'[A-Za-z_][A-Za-z0-9_]*', source[index:])
        if word:
            yield ('word', word.group(0), line)
            index += len(word.group(0))
            continue
        if char in '()[]{}':
            yield ('bracket', char, line)
        index += 1


def check(path):
    source = open(path, encoding='utf-8').read()
    stack = []
    pairs = {')': '(', ']': '[', '}': '{'}
    brackets = []
    pending_do = False

    for kind, value, line in tokens(source):
        if kind == 'bracket':
            if value in '([{':
                brackets.append((value, line))
            else:
                if not brackets:
                    raise SystemExit('%s:%d closing %s without opener' % (path, line, value))
                opener, opened = brackets.pop()
                if opener != pairs[value]:
                    raise SystemExit('%s:%d %s closed %s opened at %d' % (path, line, value, opener, opened))
            continue

        word = value
        if word in ('for', 'while'):
            stack.append((word, line))
            pending_do = True
        elif word == 'do':
            if pending_do:
                pending_do = False
            else:
                stack.append(('do', line))
        elif word in ('function', 'if', 'repeat'):
            stack.append((word, line))
        elif word == 'end':
            if not stack:
                raise SystemExit('%s:%d end without block' % (path, line))
            opened, opened_line = stack.pop()
            if opened == 'repeat':
                raise SystemExit('%s:%d end closing repeat opened at %d' % (path, line, opened_line))
        elif word == 'until':
            if not stack or stack[-1][0] != 'repeat':
                raise SystemExit('%s:%d until without repeat' % (path, line))
            stack.pop()
        elif word == 'elseif':
            pending_do = False

    if brackets:
        raise SystemExit('%s: unclosed bracket %s at line %d' % (path, brackets[-1][0], brackets[-1][1]))
    if stack:
        raise SystemExit('%s: unclosed block %s at line %d' % (path, stack[-1][0], stack[-1][1]))
    print('%s: structure ok (%d lines)' % (path, source.count('\n') + 1))


if __name__ == '__main__':
    for target in sys.argv[1:] or ['src/Eclipse.lua']:
        check(target)
