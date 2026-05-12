import re
import argparse
import sys
from pathlib import Path


def remove_natspec(source: str) -> str:
    """Remove all NatSpec/doc comments from Solidity source code."""

    result = []
    i = 0
    n = len(source)

    while i < n:
        # ── skip string literals (single or double quoted) ────────────────
        if source[i] in ('"', "'"):
            quote = source[i]
            result.append(source[i])
            i += 1
            while i < n:
                ch = source[i]
                result.append(ch)
                if ch == '\\':          # escaped character — skip next
                    i += 1
                    if i < n:
                        result.append(source[i])
                elif ch == quote:
                    break
                i += 1
            i += 1
            continue

        # ── detect comment-like sequences starting with '/' ───────────────
        if source[i] == '/' and i + 1 < n:
            next_ch = source[i + 1]

            # /** … */ — NatSpec block comment → DROP
            if next_ch == '*' and i + 2 < n and source[i + 2] == '*':
                end = source.find('*/', i + 3)
                if end == -1:
                    # unterminated — drop to end of file
                    break
                i = end + 2
                # eat a trailing newline so we don't leave a blank line
                if i < n and source[i] == '\n':
                    i += 1
                continue

            # /* … */ — regular block comment → KEEP
            if next_ch == '*':
                end = source.find('*/', i + 2)
                if end == -1:
                    result.append(source[i:])
                    break
                result.append(source[i:end + 2])
                i = end + 2
                continue

            # /// … — NatSpec line comment → DROP
            if next_ch == '/' and i + 2 < n and source[i + 2] == '/':
                end = source.find('\n', i + 3)
                if end == -1:
                    # last line, no newline — drop to end
                    break
                i = end + 1   # skip the newline too
                continue

            # // … — regular line comment → KEEP
            if next_ch == '/':
                end = source.find('\n', i + 2)
                if end == -1:
                    result.append(source[i:])
                    break
                result.append(source[i:end + 1])
                i = end + 1
                continue

        result.append(source[i])
        i += 1

    cleaned = ''.join(result)

    # collapse 3+ consecutive blank lines down to 2
    cleaned = re.sub(r'\n{3,}', '\n\n', cleaned)

    return cleaned


def main():
    parser = argparse.ArgumentParser(
        description='Remove NatSpec/doc comments from a Solidity file.'
    )
    parser.add_argument('input', help='Path to the .sol input file')
    group = parser.add_mutually_exclusive_group()
    group.add_argument('-o', '--output', help='Write result to this file')
    group.add_argument('--inplace', action='store_true',
                       help='Overwrite the input file')
    args = parser.parse_args()

    src_path = Path(args.input)
    if not src_path.exists():
        sys.exit(f'Error: file not found: {args.input}')

    source = src_path.read_text(encoding='utf-8')
    cleaned = remove_natspec(source)

    if args.inplace:
        src_path.write_text(cleaned, encoding='utf-8')
        print(f'Updated in place: {src_path}')
    elif args.output:
        Path(args.output).write_text(cleaned, encoding='utf-8')
        print(f'Written to: {args.output}')
    else:
        print(cleaned)


if __name__ == '__main__':
    main()

