"""Read an extraction with hundreds of megabytes of nested constructors."""
import json
import re


def stream(path):
    # Parse one declaration at a time. The Rocq pretty printer can wrap
    # separators even at very large print widths.
    with open(path, encoding="utf8") as src:
        buf = src.read(65536)
        header = re.match(r'\s*(\{.*?)"declarations"\s*:\s*\[', buf, re.S)
        if not header:
            raise ValueError("missing extraction header")
        meta = json.loads(header[1] + '"declarations":[]}')
        if meta["what"] != "module" or meta["used_modules"] or meta["need_magic"]:
            raise ValueError("expected a standalone module without magic")
        buf = buf[header.end():]
        decoder = json.JSONDecoder()
        while True:
            buf = buf.lstrip()
            try:
                obj, end = decoder.raw_decode(buf)
            except json.JSONDecodeError:
                chunk = src.read(max(262144, len(buf)))
                if not chunk:
                    raise
                buf += chunk
                continue
            yield obj
            buf = buf[end:].lstrip()
            if len(buf) < 8:
                buf = (buf + src.read(262144)).lstrip()
            if buf.startswith("]"):
                if not re.fullmatch(r"\]\s*\}\s*", buf + src.read()):
                    raise ValueError("trailing extraction content")
                return
            if not buf.startswith(","):
                raise ValueError("invalid declaration separator")
            buf = buf[1:]
