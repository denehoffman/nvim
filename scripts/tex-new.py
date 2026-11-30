#!/usr/bin/env python3
"""Create a paper or slide deck from the bundled LaTeX templates."""

import argparse
import os
from pathlib import Path
import tempfile


def main():
    parser = argparse.ArgumentParser(prog="tex-new", description=__doc__)
    parser.add_argument("kind", choices=("paper", "slides"))
    parser.add_argument("destination", nargs="?", type=Path, default=Path("main.tex"))
    parser.add_argument(
        "--template-dir",
        type=Path,
        default=Path(__file__).resolve().parent.parent / "templates",
        help=argparse.SUPPRESS,
    )
    args = parser.parse_args()
    temporary = None
    try:
        content = (args.template_dir / f"{args.kind}.tex").read_bytes()
        args.destination.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(
            dir=args.destination.parent, prefix=".tex-new-", delete=False
        ) as output:
            temporary = Path(output.name)
            output.write(content)
        os.link(temporary, args.destination)
    except FileExistsError:
        parser.exit(1, f"tex-new: {args.destination} already exists\n")
    except OSError as error:
        parser.exit(1, f"tex-new: {error}\n")
    finally:
        if temporary is not None:
            temporary.unlink()
    print(f"Created {args.destination}")


if __name__ == "__main__":
    main()
