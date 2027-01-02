"""Run the local MinerU parsing pipeline and validate its output."""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
import urllib.parse
from collections.abc import Sequence
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Final

MINERU_KIT: Final = "mineru-kit"
MINERU: Final = "mineru"
TIERS: Final = ("flash", "basic", "standard", "advanced")
FORMATS: Final = ("markdown", "middle_json", "zip")
OCR_MODES: Final = ("auto", "txt", "ocr")
INSTALL_COMMAND: Final = 'uv tool install --python 3.12 "mineru>=4.0,<5"'
SUPPORTED_SUFFIXES: Final = frozenset(
    {
        ".pdf",
        ".png",
        ".jpg",
        ".jpeg",
        ".webp",
        ".bmp",
        ".tif",
        ".tiff",
        ".gif",
        ".doc",
        ".docx",
        ".ppt",
        ".pptx",
        ".xls",
        ".xlsx",
        ".odt",
        ".ods",
        ".odp",
        ".epub",
        ".ofd",
        ".html",
        ".htm",
        ".mht",
        ".mhtml",
        ".csv",
        ".tsv",
    }
)
MARKDOWN_IMAGE_PATTERN: Final = re.compile(r"!\[[^\]]*\]\(([^)]+)\)")
HTML_IMAGE_PATTERN: Final = re.compile(
    r"<img\b[^>]*\bsrc=[\"']([^\"']+)[\"']",
    re.IGNORECASE,
)


class PipelineError(RuntimeError):
    """Raised when the pipeline cannot complete or validate a parse."""


@dataclass(frozen=True)
class ExecutableInfo:
    """Availability and version information for one MinerU CLI."""

    name: str
    available: bool
    path: str | None
    version: str | None


@dataclass(frozen=True)
class MarkdownStats:
    """Structural counts and image-reference checks for a Markdown output file."""

    path: str
    size_bytes: int
    characters: int
    lines: int
    headings: int
    display_math_blocks: int
    table_lines: int
    image_references: int
    missing_images: tuple[str, ...]
    empty: bool


def _write_stdout(text: str) -> None:
    sys.stdout.write(text)


def _write_stderr(text: str) -> None:
    sys.stderr.write(text)


def _format_executable(info: ExecutableInfo) -> str:
    if not info.available:
        return f"{info.name}: unavailable"
    version = info.version.replace("\n", "; ") if info.version else "unknown version"
    return f"{info.name}: {version} ({info.path})"


def inspect_executable(name: str) -> ExecutableInfo:
    """Return availability, path, and version for a MinerU CLI.

    Args:
        name: Executable name looked up on `PATH`.

    Returns:
        Availability and version details for the executable.
    """
    path = shutil.which(name)
    if path is None:
        return ExecutableInfo(name=name, available=False, path=None, version=None)
    try:
        completed = subprocess.run(
            [path, "--version"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )
    except OSError as exc:
        return ExecutableInfo(
            name=name,
            available=False,
            path=path,
            version=str(exc),
        )
    output = (completed.stdout or completed.stderr).strip()
    version = output if completed.returncode == 0 and output else None
    return ExecutableInfo(
        name=name,
        available=completed.returncode == 0,
        path=path,
        version=version,
    )


def _image_targets(text: str) -> list[str]:
    targets = [match.group(1) for match in MARKDOWN_IMAGE_PATTERN.finditer(text)]
    targets.extend(match.group(1) for match in HTML_IMAGE_PATTERN.finditer(text))
    return targets


def _image_target_exists(base_dir: Path, target: str) -> bool | None:
    cleaned = target.strip().strip("<>")
    if not cleaned or cleaned.startswith(("http://", "https://", "data:")):
        return None
    candidates = [cleaned]
    first_token = cleaned.split(maxsplit=1)[0]
    if first_token != cleaned:
        candidates.append(first_token)
    for candidate in candidates:
        decoded = urllib.parse.unquote(candidate)
        path = Path(decoded)
        resolved = path if path.is_absolute() else base_dir / path
        if resolved.is_file():
            return True
    return False


def inspect_markdown(path: Path) -> MarkdownStats:
    """Return structural statistics and missing images for a Markdown output.

    Args:
        path: Markdown file produced by MinerU.

    Returns:
        Counts and missing-image details for the file.

    Raises:
        PipelineError: If the file cannot be decoded as UTF-8.
    """
    try:
        text = path.read_text(encoding="utf-8")
    except UnicodeDecodeError as exc:
        raise PipelineError(f"output is not valid UTF-8: {path}") from exc
    lines = text.splitlines()
    image_targets = _image_targets(text)
    missing_images = tuple(
        target
        for target in image_targets
        if _image_target_exists(path.parent, target) is False
    )
    return MarkdownStats(
        path=str(path.resolve()),
        size_bytes=path.stat().st_size,
        characters=len(text),
        lines=len(lines),
        headings=sum(1 for line in lines if re.match(r"^#{1,6}\s", line)),
        display_math_blocks=text.count("$$") // 2,
        table_lines=sum(1 for line in lines if line.lstrip().startswith("|")),
        image_references=len(image_targets),
        missing_images=missing_images,
        empty=not text.strip(),
    )


def _markdown_warnings(stats: MarkdownStats) -> list[str]:
    warnings: list[str] = []
    if stats.empty:
        warnings.append("output is empty or contains only whitespace")
    if stats.missing_images:
        warnings.append("missing image files: " + ", ".join(stats.missing_images))
    return warnings


def _format_markdown_summary(stats: MarkdownStats) -> str:
    lines = [
        f"characters: {stats.characters}",
        f"lines: {stats.lines}",
        f"headings: {stats.headings}",
        f"display_math_blocks: {stats.display_math_blocks}",
        f"table_lines: {stats.table_lines}",
        f"images: {stats.image_references}",
    ]
    if stats.missing_images:
        lines.append("missing_images: " + ", ".join(stats.missing_images))
    return "\n".join(lines) + "\n"


def _emit_json(payload: object) -> None:
    _write_stdout(json.dumps(payload, ensure_ascii=False, indent=2) + "\n")


def _check_output_exists(path: Path) -> None:
    if not path.exists():
        raise PipelineError(f"output was not created: {path}")
    if path.is_file() and path.stat().st_size == 0:
        raise PipelineError(f"output is empty: {path}")
    if path.is_dir() and not any(path.iterdir()):
        raise PipelineError(f"output directory is empty: {path}")


def handle_check(args: argparse.Namespace) -> int:
    """Report whether the MinerU CLIs are available.

    Args:
        args: Parsed command-line arguments.

    Returns:
        Zero when `mineru-kit` is available, otherwise one.
    """
    infos = (inspect_executable(MINERU_KIT), inspect_executable(MINERU))
    payload = {info.name: asdict(info) for info in infos}
    if args.json:
        _emit_json(payload)
    else:
        for info in infos:
            _write_stdout(_format_executable(info) + "\n")
    kit, mineru = infos
    if not kit.available:
        _write_stderr(
            f"error: {MINERU_KIT} is required; install with: {INSTALL_COMMAND}\n"
        )
        return 1
    if not mineru.available:
        _write_stderr(
            f"warning: {MINERU} is unavailable; document-library commands need it\n"
        )
    return 0


def handle_parse(args: argparse.Namespace) -> int:
    """Run MinerU parse on an input file and validate the result.

    Args:
        args: Parsed command-line arguments.

    Returns:
        Zero on a clean parse, otherwise one.

    Raises:
        PipelineError: If inputs, tooling, or the parse output are invalid.
    """
    input_path = args.input.expanduser()
    if not input_path.is_file():
        raise PipelineError(f"input file not found: {input_path}")
    suffix = input_path.suffix.lower()
    if suffix not in SUPPORTED_SUFFIXES:
        raise PipelineError(f"unsupported input extension: {suffix or '<none>'}")
    if args.pages and suffix != ".pdf":
        raise PipelineError("--pages is only valid for PDF input")
    output_path = args.output.expanduser()
    if output_path.exists() and output_path.is_dir():
        raise PipelineError(f"output path is a directory: {output_path}")
    if output_path.exists() and not args.force:
        raise PipelineError(f"output exists: {output_path}; pass --force to overwrite")
    kit = shutil.which(MINERU_KIT)
    if kit is None:
        raise PipelineError(f"{MINERU_KIT} not found; install with: {INSTALL_COMMAND}")
    output_path.parent.mkdir(parents=True, exist_ok=True)
    if output_path.exists() and args.force:
        output_path.unlink()
    command = [
        kit,
        "parse",
        str(input_path),
        "--output",
        str(output_path),
        "--tier",
        args.tier,
        "--format",
        args.output_format,
    ]
    if args.pages:
        command.extend(["--pages", args.pages])
    if args.ocr_mode:
        command.extend(["--ocr-mode", args.ocr_mode])
    try:
        completed = subprocess.run(
            command,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )
    except OSError as exc:
        raise PipelineError(f"failed to run {MINERU_KIT}: {exc}") from exc
    if completed.returncode != 0:
        if completed.stdout.strip():
            _write_stderr(completed.stdout.rstrip() + "\n")
        if completed.stderr.strip():
            _write_stderr(completed.stderr.rstrip() + "\n")
        raise PipelineError(
            f"{MINERU_KIT} parse failed with exit code {completed.returncode}"
        )
    _check_output_exists(output_path)
    partial = bool(args.pages and args.pages.strip().lower() != "all")
    warnings: list[str] = []
    if partial:
        warnings.append(
            f"partial page range requested ({args.pages}); "
            "do not claim full-document coverage"
        )
    stats: MarkdownStats | None = None
    if args.output_format == "markdown":
        if not output_path.is_file():
            raise PipelineError(f"Markdown output is not a file: {output_path}")
        stats = inspect_markdown(output_path)
        warnings.extend(_markdown_warnings(stats))
    payload = {
        "input": str(input_path.resolve()),
        "output": str(output_path.resolve()),
        "tier": args.tier,
        "format": args.output_format,
        "pages": args.pages or "all",
        "partial": partial,
        "warnings": warnings,
        "stats": asdict(stats) if stats is not None else None,
    }
    if args.json:
        _emit_json(payload)
    else:
        _write_stdout(
            f"parsed: {input_path} -> {output_path}\n"
            f"tier: {args.tier} | format: {args.output_format} | "
            f"pages: {payload['pages']}\n"
        )
        if stats is not None:
            _write_stdout(_format_markdown_summary(stats))
        for warning in warnings:
            _write_stdout(f"warning: {warning}\n")
    if stats is not None and (stats.empty or stats.missing_images):
        return 1
    return 0


def handle_validate(args: argparse.Namespace) -> int:
    """Validate an existing Markdown conversion output.

    Args:
        args: Parsed command-line arguments.

    Returns:
        Zero when no structural problems are found, otherwise one.
    """
    output_path = args.output.expanduser()
    if not output_path.is_file():
        raise PipelineError(f"Markdown file not found: {output_path}")
    stats = inspect_markdown(output_path)
    warnings = _markdown_warnings(stats)
    payload = {"stats": asdict(stats), "warnings": warnings}
    if args.json:
        _emit_json(payload)
    else:
        _write_stdout(_format_markdown_summary(stats))
    return 1 if warnings else 0


def build_parser() -> argparse.ArgumentParser:
    """Build the command-line parser for the MinerU pipeline.

    Returns:
        Configured argument parser with `check`, `parse`, and `validate`.
    """
    parser = argparse.ArgumentParser(
        prog="mineru_pipeline.py",
        description="Run the local MinerU parsing pipeline and validate output.",
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    check_parser = subparsers.add_parser(
        "check",
        help="Report whether the MinerU CLIs are available.",
    )
    check_parser.add_argument("--json", action="store_true")
    check_parser.set_defaults(handler=handle_check)

    parse_parser = subparsers.add_parser(
        "parse",
        help="Parse one input file and validate the generated output.",
    )
    parse_parser.add_argument("input", type=Path)
    parse_parser.add_argument("--output", "-o", type=Path, required=True)
    parse_parser.add_argument("--tier", choices=TIERS, default="standard")
    parse_parser.add_argument(
        "--pages",
        help="PDF pages such as '1-5,8', 'r3-r1', or 'all'.",
    )
    parse_parser.add_argument(
        "--format",
        dest="output_format",
        choices=FORMATS,
        default="markdown",
    )
    parse_parser.add_argument("--ocr-mode", choices=OCR_MODES, default=None)
    parse_parser.add_argument("--force", action="store_true")
    parse_parser.add_argument("--json", action="store_true")
    parse_parser.set_defaults(handler=handle_parse)

    validate_parser = subparsers.add_parser(
        "validate",
        help="Validate an existing Markdown conversion output.",
    )
    validate_parser.add_argument("output", type=Path)
    validate_parser.add_argument("--json", action="store_true")
    validate_parser.set_defaults(handler=handle_validate)

    return parser


def main(argv: Sequence[str] | None = None) -> int:
    """Run the pipeline CLI and return the process exit code.

    Args:
        argv: Optional argument list; defaults to `sys.argv[1:]`.

    Returns:
        Zero on success, non-zero on validation or invocation failure.
    """
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        return args.handler(args)
    except PipelineError as exc:
        _write_stderr(f"error: {exc}\n")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
