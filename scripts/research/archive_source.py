#!/usr/bin/env python3
"""
Archive Source Management Tool for CardPG Research Vault.

Manages ingestion, text extraction, traceability metadata, and catalog migration
for sources in design/research/sources/.

Standards:
- Bundle layout: design/research/sources/<track>/<slug>/
    - metadata.yaml        (Lightweight provenance and catalog manifest)
    - source.<ext>         (Unaltered raw capture: .pdf, .html, or legacy .md)
    - extracted.<ext>      (Derived working text: .txt for PDF, .md for HTML)
"""

import argparse
from contextlib import contextmanager
import datetime
import fcntl
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
import textwrap
from html.parser import HTMLParser
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple
import yaml

try:
    from pdf_extract import extract_pdf_text_auto
except ImportError:
    from .pdf_extract import extract_pdf_text_auto


class MetadataHTMLParser(HTMLParser):
    """Extracts common bibliographic meta tags from raw HTML."""

    def __init__(self):
        super().__init__()
        self.title: Optional[str] = None
        self.in_title = False
        self.title_text = []
        self.meta_tags: Dict[str, List[str]] = {}

    def handle_starttag(self, tag, attrs):
        if tag == "title":
            self.in_title = True
        elif tag == "meta":
            attrs_dict = {k.lower(): v for k, v in attrs}
            name = attrs_dict.get("name") or attrs_dict.get("property")
            content = attrs_dict.get("content")
            if name and content:
                name_lower = name.lower()
                self.meta_tags.setdefault(name_lower, []).append(content)

    def handle_endtag(self, tag):
        if tag == "title":
            self.in_title = False
            if self.title_text:
                self.title = "".join(self.title_text).strip()

    def handle_data(self, data):
        if self.in_title:
            self.title_text.append(data)


def get_repo_root() -> Path:
    """Finds the cardpg repository root."""
    return Path(__file__).resolve().parents[2]


def get_sources_root() -> Path:
    """Returns the design/research/sources directory."""
    return get_repo_root() / "design" / "research" / "sources"


def run_cmd(cmd: List[str], cwd: Optional[Path] = None, check: bool = True) -> subprocess.CompletedProcess:
    """Executes a subprocess command safely."""
    return subprocess.run(cmd, cwd=cwd, check=check, text=True, capture_output=True)


@contextmanager
def vault_write_lock(repo_root: Path):
    """Serialize catalog YAML edits and nested git commits across concurrent agents.

    Uses an advisory flock in the system temp directory (avoiding untracked lockfiles
    inside the repo) so parallel source_harvester runs do not overwrite each other's
    *-sources.yaml updates or collide on design/research/sources/.git/index.lock.
    """
    repo_hash = hashlib.sha256(str(repo_root.resolve()).encode("utf-8")).hexdigest()[:12]
    lock_path = Path(tempfile.gettempdir()) / f"cardpg-archive-source-{repo_hash}.lock"
    with open(lock_path, "w", encoding="utf-8") as lock_file:
        fcntl.flock(lock_file, fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(lock_file, fcntl.LOCK_UN)


def extract_html_metadata(html_content: str) -> Dict[str, Any]:
    """Parses meta tags to extract title, authors, DOI, etc."""
    parser = MetadataHTMLParser()
    try:
        parser.feed(html_content)
    except Exception:
        pass

    meta = parser.meta_tags
    title = (
        meta.get("citation_title", [None])[0]
        or meta.get("og:title", [None])[0]
        or meta.get("dc.title", [None])[0]
        or parser.title
    )

    authors = (
        meta.get("citation_author")
        or meta.get("dc.creator")
        or meta.get("author")
        or []
    )

    doi = (
        meta.get("citation_doi", [None])[0]
        or meta.get("dc.identifier", [None])[0]
    )

    date_str = (
        meta.get("citation_publication_date", [None])[0]
        or meta.get("citation_date", [None])[0]
        or meta.get("dc.date", [None])[0]
    )

    year = None
    if date_str:
        match = re.search(r"\b(18|19|20)\d{2}\b", date_str)
        if match:
            year = int(match.group(0))

    return {
        "title": title,
        "authors": authors,
        "doi": doi,
        "year": year,
    }


LIGATURE_MAP = {
    "\ufb00": "ff",
    "\ufb01": "fi",
    "\ufb02": "fl",
    "\ufb03": "ffi",
    "\ufb04": "ffl",
    "\ufb05": "ft",
    "\ufb06": "st",
}

EXOTIC_SPACES = {
    "\u00a0": " ",
    "\u2007": " ",
    "\u2009": " ",
    "\u200a": " ",
    "\u202f": " ",
}

ZERO_WIDTH_CHARS = {
    "\u200b": "",
    "\u200c": "",
    "\u200d": "",
    "\ufeff": "",
}

# Adobe PUA small-caps (U+F761..U+F77A -> a..z); math-delimiter PUA glyphs (U+F8EB..U+F8FD) stay intact.
PUA_SMALL_CAPS_MAP = {
    chr(0xF761 + i): chr(ord("a") + i)
    for i in range(26)
}

EXTRACTED_TEXT_TRANSLATION = str.maketrans({
    **LIGATURE_MAP,
    **EXOTIC_SPACES,
    **ZERO_WIDTH_CHARS,
    **PUA_SMALL_CAPS_MAP,
})

SOFT_HYPHEN_WRAP_RE = re.compile(r"(?<=[A-Za-z])\xad\n[ \t]*(?=[a-z])")


def normalize_extracted_text(text: str) -> str:
    """Applies deterministic, science-safe character normalization to extracted text.

    Avoids NFKC so scientific notation (m², 10⁻⁶, ½) stays intact.
    """
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    text = text.translate(EXTRACTED_TEXT_TRANSLATION)
    text = SOFT_HYPHEN_WRAP_RE.sub("", text)
    text = text.replace("\xad", "")
    return text


def _read_extraction_mode(pdf_path: Path) -> str:
    """Reads optional extraction_mode ('auto' | 'layout_raw') from bundle metadata.yaml."""
    meta_path = pdf_path.parent / "metadata.yaml"
    if not meta_path.exists():
        return "auto"
    with open(meta_path, "r", encoding="utf-8") as f:
        meta = yaml.safe_load(f) or {}
    if not isinstance(meta, dict):
        return "auto"
    mode = meta.get("extraction_mode") or "auto"
    if mode not in ("auto", "layout_raw"):
        raise ValueError(f"Unsupported extraction_mode {mode!r} in {meta_path}")
    return mode


def extract_pdf_text(pdf_path: Path, txt_path: Path) -> bool:
    """Extracts normalized text from a PDF using geometry-aware decolumnization or layout_raw."""
    try:
        mode = _read_extraction_mode(pdf_path)
        normalized = extract_pdf_text_auto(
            pdf_path,
            normalize_fn=normalize_extracted_text,
            extraction_mode=mode,
        )
        txt_path.write_text(normalized, encoding="utf-8")
        return True
    except Exception as e:
        print(f"Error extracting text from {pdf_path}: {e}", file=sys.stderr)
        return False


def extract_html_text(html_path: Path, md_path: Path) -> bool:
    """Extracts clean markdown from HTML using trafilatura."""
    try:
        import trafilatura
        with open(html_path, "r", encoding="utf-8", errors="ignore") as f:
            html_content = f.read()
        extracted = trafilatura.extract(
            html_content,
            output_format="markdown",
            include_formatting=True,
            include_tables=True,
        )
        if extracted:
            normalized = normalize_extracted_text(extracted)
            with open(md_path, "w", encoding="utf-8") as f:
                f.write(normalized)
            return True
        return False
    except Exception as e:
        print(f"Error extracting text from {html_path}: {e}", file=sys.stderr)
        return False


CHALLENGE_PATTERNS = [
    re.compile(r"verify you are human", re.IGNORECASE),
    re.compile(r"checking your browser", re.IGNORECASE),
    re.compile(r"recaptcha", re.IGNORECASE),
    re.compile(r"hcaptcha", re.IGNORECASE),
    re.compile(r"turnstile", re.IGNORECASE),
    re.compile(r"cf-browser-verification", re.IGNORECASE),
    re.compile(r"attention required! \| cloudflare", re.IGNORECASE),
    re.compile(r"just a moment\.\.\.", re.IGNORECASE),
    re.compile(r"automated access", re.IGNORECASE),
    re.compile(r"blocked by incapsula", re.IGNORECASE),
    re.compile(r"suspected abusive bot traffic", re.IGNORECASE),
    re.compile(r"block high-volume robotic traffic", re.IGNORECASE),
]


def validate_extraction_integrity(
    source_file: Optional[Path],
    extracted_file: Optional[Path],
    min_length: int = 200,
) -> Tuple[bool, str]:
    """Validates that an archived source bundle contains substantive extracted text

    and is not an anti-bot challenge block or empty response.
    """
    content = ""
    target_path: Optional[Path] = None

    if extracted_file and extracted_file.exists():
        target_path = extracted_file
        try:
            content = extracted_file.read_text(encoding="utf-8", errors="ignore").strip()
        except Exception as e:
            return False, f"Could not read extracted text file {extracted_file.name}: {e}"
    elif source_file and source_file.exists() and source_file.suffix.lower() in (".md", ".txt"):
        target_path = source_file
        try:
            content = source_file.read_text(encoding="utf-8", errors="ignore").strip()
        except Exception as e:
            return False, f"Could not read source text file {source_file.name}: {e}"
    else:
        if source_file and source_file.exists():
            return False, f"Missing or nonexistent extracted text file for {source_file.name}."
        return False, "Neither source file nor extracted text file exists."

    if len(content) < min_length:
        return False, f"Extracted text in {target_path.name} is too short ({len(content)} chars < {min_length} chars minimum)."

    content_head = content[:2000]
    for pattern in CHALLENGE_PATTERNS:
        if pattern.search(content_head):
            return False, f"Extracted text contains challenge marker: {pattern.pattern}"

    if source_file and source_file.exists() and source_file.suffix.lower() in (".html", ".htm"):
        try:
            html_text = source_file.read_text(encoding="utf-8", errors="ignore")
            html_head = html_text[:4000]
            for pattern in CHALLENGE_PATTERNS:
                if pattern.search(html_head):
                    return False, f"Source HTML contains challenge signature: {pattern.pattern}"
        except Exception:
            pass

    return True, "Valid"


def register_catalog_entry(
    repo_root: Path,
    track: str,
    slug: str,
    title: str,
    authors: List[str],
    year: Optional[int],
    doi_or_url: str,
    args: argparse.Namespace,
) -> bool:
    """Registers an ingested source directly into design/research/*-sources.yaml."""
    if track == "verisimilitude":
        cat_file = repo_root / "design" / "research" / "verisimilitude-sources.yaml"
        if not cat_file.exists():
            print(f"Warning: {cat_file} not found, skipping catalog registration.")
            return False

        with open(cat_file, "r", encoding="utf-8") as f:
            content = f.read()

        local_ref = f"sources/verisimilitude/{slug}"
        if local_ref in content:
            print(f"  Catalog: Already registered in {cat_file.name}")
            return True

        docs = content.split("\n---\n")
        section = getattr(args, "section", None) or "foundational_scientific_medical"
        target_idx = None
        for i, d in enumerate(docs):
            if f"{section}:" in d:
                target_idx = i
                break

        if target_idx is None:
            # Fallback to foundational_scientific_medical if specified section not found
            for i, d in enumerate(docs):
                if "foundational_scientific_medical:" in d:
                    target_idx = i
                    section = "foundational_scientific_medical"
                    break

        if target_idx is None:
            print(f"Warning: Could not find target section [{section}] in {cat_file.name}", file=sys.stderr)
            return False

        # Determine indentation level of list entries in this target doc
        target_lines = docs[target_idx].splitlines()
        item_indent = "    "
        for line in reversed(target_lines):
            m = re.match(r"^(\s+)-\s+type:", line)
            if m:
                item_indent = m.group(1)
                break

        prop_indent = item_indent + "  "
        desc_indent = item_indent + "    "
        vet_item_indent = item_indent + "    "
        vet_prop_indent = item_indent + "      "
        vet_text_indent = item_indent + "        "

        authors_str = ", ".join(authors) if authors else "Unknown"
        year_str = str(year) if year else "n.d."

        desc = getattr(args, "description", None) or f"Quantitative empirical reference for {title}."
        wrapped_desc = textwrap.fill(desc.strip(), width=76)
        indented_desc = "\n".join(desc_indent + line for line in wrapped_desc.splitlines())

        today_iso = datetime.date.today().isoformat()
        retrieved_by = getattr(args, "retrieved_by", None) or os.environ.get("USER", "Gemini 3.8 Flash (Antigravity)")
        vet_summary = getattr(args, "vetting_summary", None) or f"Empirical literature benchmark for {title}."

        entry_lines = [
            f"{item_indent}- type: {getattr(args, 'entry_type', None) or 'journal_article'}",
            f'{prop_indent}title: "{title}"',
            f'{prop_indent}author: "{authors_str}"',
            f"{prop_indent}year: {year_str}",
            f'{prop_indent}doi_or_url: "{doi_or_url}"',
            f'{prop_indent}local_archive: "{local_ref}"',
            f'{prop_indent}epistemic_grade: "{getattr(args, "epistemic_grade", None) or "primary_academic"}"',
        ]
        if getattr(args, "publication", None):
            entry_lines.append(f'{prop_indent}publication: "{args.publication}"')
        entry_lines.extend([
            f"{prop_indent}description: >",
            indented_desc,
            f"{prop_indent}vetting:",
            f'{vet_item_indent}- date: "{today_iso}"',
            f'{vet_prop_indent}type: "{getattr(args, "vetting_type", None) or "empirical literature verification"}"',
            f'{vet_prop_indent}author: "{retrieved_by}"',
        ])
        if "\n" in vet_summary:
            wrapped_vet = textwrap.fill(vet_summary.strip(), width=76)
            indented_vet = "\n".join(vet_text_indent + line for line in wrapped_vet.splitlines())
            entry_lines.extend([
                f"{vet_prop_indent}summary: >",
                indented_vet,
            ])
        else:
            clean_vet = vet_summary.strip().replace('"', '\\"')
            entry_lines.append(f'{vet_prop_indent}summary: "{clean_vet}"')
        new_entry = "\n".join(entry_lines)

        # Append to target doc
        new_doc = docs[target_idx].rstrip() + "\n" + new_entry + "\n"
        new_docs = list(docs)
        new_docs[target_idx] = new_doc
        new_content = "\n---\n".join(new_docs)

        # Validate valid YAML before writing
        try:
            list(yaml.safe_load_all(new_content))
        except Exception as e:
            print(f"Error: Generated invalid YAML for {cat_file.name}: {e}", file=sys.stderr)
            return False

        with open(cat_file, "w", encoding="utf-8") as f:
            f.write(new_content)

        print(f"  Catalog: Registered in {cat_file.name} under [{section}]")
        return True

    elif track == "ludology":
        cat_file = repo_root / "design" / "research" / "ludology-sources.yaml"
        if not cat_file.exists():
            print(f"Warning: {cat_file} not found, skipping catalog registration.")
            return False

        with open(cat_file, "r", encoding="utf-8") as f:
            content = f.read()

        local_ref = f"sources/ludology/{slug}"
        if local_ref in content:
            print(f"  Catalog: Already registered in {cat_file.name}")
            return True

        authors_str = ", ".join(authors) if authors else "Unknown"
        year_str = str(year) if year else "n.d."

        relevance = getattr(args, "relevance", None) or getattr(args, "description", None) or f"Relevant to CardPG game design and mechanics."
        wrapped_rel = textwrap.fill(relevance.strip(), width=76)
        indented_rel = "\n".join("      " + line for line in wrapped_rel.splitlines())

        entry_lines = [
            f'  - id: "{slug}"',
            f'    title: "{title}"',
            f'    author: "{authors_str}"',
            f"    year: {year_str}",
            f'    url: "{doi_or_url}"',
            f'    local_archive: "{local_ref}"',
            "    relevance_to_cardpg: >",
            indented_rel,
        ]
        key_concepts_arg = getattr(args, "key_concepts", None)
        concepts = [c.strip() for c in (key_concepts_arg or "").split(",") if c.strip()]
        if concepts:
            entry_lines.append("    key_concepts:")
            for c in concepts:
                entry_lines.append(f'      - "{c}"')
        new_entry = "\n".join(entry_lines)

        new_content = content.rstrip() + "\n" + new_entry + "\n"

        # Validate valid YAML before writing
        try:
            list(yaml.safe_load_all(new_content))
        except Exception as e:
            print(f"Error: Generated invalid YAML for {cat_file.name}: {e}", file=sys.stderr)
            return False

        with open(cat_file, "w", encoding="utf-8") as f:
            f.write(new_content)

        print(f"  Catalog: Registered in {cat_file.name}")
        return True

    return False


def cmd_ingest(args):
    repo_root = get_repo_root()
    sources_root = get_sources_root()

    track_dir = sources_root / args.track
    if not track_dir.exists():
        track_dir.mkdir(parents=True, exist_ok=True)

    slug = args.slug
    if not slug:
        if args.file:
            stem = Path(args.file).stem
            slug = re.sub(r"[^a-zA-Z0-9_-]", "-", stem).lower()
        elif args.url:
            last_segment = [s for s in args.url.split("/") if s][-1]
            slug = re.sub(r"[^a-zA-Z0-9_-]", "-", Path(last_segment).stem).lower()
        else:
            print("Error: --slug is required when neither --file nor a clean --url is provided.", file=sys.stderr)
            sys.exit(1)

    dest_dir = track_dir / slug
    dest_dir_existed = dest_dir.exists()
    dest_dir.mkdir(parents=True, exist_ok=True)

    source_file: Optional[Path] = None
    extracted_file: Optional[Path] = None
    tool_used = "manual"
    canonical_url = args.canonical_url or args.url or ""
    fetch_url = args.url or canonical_url

    now_iso = datetime.datetime.now(datetime.timezone.utc).isoformat()
    parsed_meta: Dict[str, Any] = {}

    if args.url:
        is_pdf = args.url.lower().endswith(".pdf") or args.pdf
        if "archive.org" in args.url:
            user_agent = "CardPG-Research-Agent/1.0 (academic research; mailto:admin@cardpg.local)"
            headers = ["-A", user_agent]
        else:
            user_agent = "Mozilla/5.0 (X11; Linux x86_64; rv:128.0) Gecko/20100101 Firefox/128.0"
            headers = [
                "-A", user_agent,
                "-H", "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8",
                "-H", "Accept-Language: en-US,en;q=0.5",
            ]
        if is_pdf:
            source_file = dest_dir / "source.pdf"
            print(f"Fetching PDF from {fetch_url} -> {source_file}...")
            run_cmd(["curl", "-sL", "--compressed"] + headers + [fetch_url, "-o", str(source_file)])
            tool_used = "curl"

            extracted_file = dest_dir / "extracted.txt"
            print(f"Extracting layout text -> {extracted_file}...")
            extract_pdf_text(source_file, extracted_file)
        else:
            source_file = dest_dir / "source.html"
            print(f"Fetching HTML from {fetch_url} -> {source_file}...")
            run_cmd(["curl", "-sL", "--compressed"] + headers + [fetch_url, "-o", str(source_file)])
            tool_used = "curl + trafilatura"

            with open(source_file, "r", encoding="utf-8", errors="ignore") as f:
                parsed_meta = extract_html_metadata(f.read())

            extracted_file = dest_dir / "extracted.md"
            print(f"Extracting clean markdown -> {extracted_file}...")
            extract_html_text(source_file, extracted_file)

    elif args.file:
        src_path = Path(args.file).resolve()
        if not src_path.exists():
            print(f"Error: Source file {src_path} not found.", file=sys.stderr)
            sys.exit(1)

        suffix = src_path.suffix.lower()
        if suffix == ".pdf":
            source_file = dest_dir / "source.pdf"
            shutil.copy2(src_path, source_file)
            tool_used = "local_copy"
            extracted_file = dest_dir / "extracted.txt"
            print(f"Extracting layout text -> {extracted_file}...")
            extract_pdf_text(source_file, extracted_file)
        elif suffix in (".html", ".htm"):
            source_file = dest_dir / "source.html"
            shutil.copy2(src_path, source_file)
            tool_used = "local_copy + trafilatura"
            with open(source_file, "r", encoding="utf-8", errors="ignore") as f:
                parsed_meta = extract_html_metadata(f.read())
            extracted_file = dest_dir / "extracted.md"
            print(f"Extracting clean markdown -> {extracted_file}...")
            extract_html_text(source_file, extracted_file)
        elif suffix == ".md":
            source_file = dest_dir / "source.md"
            shutil.copy2(src_path, source_file)
            tool_used = "local_copy"
        else:
            source_file = dest_dir / f"source{suffix}"
            shutil.copy2(src_path, source_file)
            tool_used = "local_copy"

    title = args.title or parsed_meta.get("title") or slug
    authors = args.authors.split(",") if args.authors else parsed_meta.get("authors") or []
    authors = [a.strip() for a in authors if a.strip()]
    year = args.year or parsed_meta.get("year")
    doi = args.doi or parsed_meta.get("doi")

    metadata = {
        "schema_version": 1,
        "id": slug,
        "title": title,
        "authors": authors,
        "year": year,
        "canonical_url": canonical_url,
    }
    if doi:
        metadata["doi"] = doi
    if args.pmc:
        metadata["pmc_id"] = args.pmc

    acquisition = {
        "timestamp": now_iso,
        "retrieved_by": args.retrieved_by or os.environ.get("USER", "agent"),
        "retrieval_method": args.retrieval_method or ("automated_cli" if args.url else "manual_import"),
        "access_tier": args.access_tier or "unspecified",
        "fetch_url": fetch_url,
        "tool": tool_used,
    }
    metadata["acquisition"] = acquisition

    files_dict = {
        "source": source_file.name if source_file else "",
    }
    if extracted_file and extracted_file.exists():
        files_dict["extracted"] = extracted_file.name
    metadata["files"] = files_dict

    if not getattr(args, "no_verify", False):
        is_valid, reason = validate_extraction_integrity(source_file, extracted_file)
        if not is_valid:
            print(f"\n[ERROR] Ingestion verification failed: {reason}", file=sys.stderr)
            print("Extracted content is empty, incomplete, or an anti-bot challenge block.", file=sys.stderr)
            print("Aborting catalog registration and git commit.", file=sys.stderr)
            if not getattr(args, "keep_failed", False):
                if not dest_dir_existed:
                    shutil.rmtree(dest_dir, ignore_errors=True)
                else:
                    if source_file and source_file.exists():
                        source_file.unlink(missing_ok=True)
                    if extracted_file and extracted_file.exists():
                        extracted_file.unlink(missing_ok=True)
                print(f"Cleaned up unverified files in {dest_dir}. (Use --keep-failed to preserve raw output).")
            else:
                print(f"Preserved unverified files in {dest_dir} (--keep-failed specified).")
            sys.exit(1)

    meta_path = dest_dir / "metadata.yaml"
    with open(meta_path, "w", encoding="utf-8") as f:
        yaml.dump(metadata, f, sort_keys=False, allow_unicode=True)

    print(f"Successfully archived {slug} -> {dest_dir}")
    print(f"  metadata: {meta_path.name}")
    if source_file:
        print(f"  source:   {source_file.name}")
    if extracted_file and extracted_file.exists():
        print(f"  text:     {extracted_file.name}")

    # Require explicit --register-catalog (decoupled from metadata flags like --description
    # or --section) and serialize catalog/git writes against concurrent ingestion runs.
    should_register = getattr(args, "register_catalog", False)
    needs_commit = bool(args.commit)
    if (should_register and args.track in ("verisimilitude", "ludology")) or needs_commit:
        with vault_write_lock(repo_root):
            if should_register and args.track in ("verisimilitude", "ludology"):
                doi_or_url = doi if doi and (doi.startswith("http") or doi.startswith("10.")) else canonical_url
                if doi and not doi_or_url.startswith("http"):
                    doi_or_url = f"https://doi.org/{doi}"
                register_catalog_entry(repo_root, args.track, slug, title, authors, year, doi_or_url, args)

            if needs_commit:
                if (sources_root / ".git").exists():
                    git_res = run_cmd(["git", "-C", str(sources_root), "add", str(dest_dir.relative_to(sources_root))], check=False)
                    if git_res.returncode == 0:
                        commit_res = run_cmd(["git", "-C", str(sources_root), "commit", "-m", f"feat(sources): archive {slug}"], check=False)
                        if commit_res.returncode == 0:
                            print("Committed to nested sources git repository.")
                        else:
                            print(f"Warning: git commit in {sources_root} failed: {commit_res.stderr.strip()}", file=sys.stderr)
                    else:
                        print(f"Warning: git add in {sources_root} failed: {git_res.stderr.strip()}", file=sys.stderr)
                else:
                    print(f"Note: {sources_root} is not a git repository; skipping --commit.", file=sys.stderr)


def load_catalogs_metadata(repo_root: Path) -> Dict[str, Dict[str, Any]]:
    """Reads existing YAML catalogs in design/research to index known metadata."""
    sources_catalog = {}

    def parse_entry(obj):
        if isinstance(obj, dict):
            if "local_archive" in obj:
                rel_path = obj["local_archive"]
                base = os.path.basename(rel_path)
                slug = Path(base).stem
                sources_catalog[slug] = obj
                sources_catalog[base] = obj
            for v in obj.values():
                parse_entry(v)
        elif isinstance(obj, list):
            for item in obj:
                parse_entry(item)

    v_path = repo_root / "design" / "research" / "verisimilitude-sources.yaml"
    if v_path.exists():
        with open(v_path, "r", encoding="utf-8") as f:
            parse_entry(list(yaml.safe_load_all(f)))

    l_path = repo_root / "design" / "research" / "ludology-sources.yaml"
    if l_path.exists():
        with open(l_path, "r", encoding="utf-8") as f:
            parse_entry(list(yaml.safe_load_all(f)))

    return sources_catalog


def cmd_migrate(args):
    repo_root = get_repo_root()
    sources_root = get_sources_root()
    catalogs_meta = load_catalogs_metadata(repo_root)

    tracks = ["verisimilitude", "ludology", "ephemera"]
    migrated_count = 0
    path_map = {}  # old_rel_path -> new_rel_path

    for track in tracks:
        track_dir = sources_root / track
        if not track_dir.exists():
            continue

        for item in sorted(track_dir.iterdir()):
            if item.is_file() and not item.name.startswith("."):
                slug = item.stem
                ext = item.suffix.lower()
                source_bundle_dir = track_dir / slug
                source_bundle_dir.mkdir(parents=True, exist_ok=True)

                dest_source = source_bundle_dir / f"source{ext}"

                # Git mv or shutil move
                old_rel = f"sources/{track}/{item.name}"
                new_rel = f"sources/{track}/{slug}"
                path_map[old_rel] = new_rel
                path_map[item.name] = slug

                print(f"Migrating {item.name} -> {source_bundle_dir.relative_to(sources_root)}/source{ext}")

                # Check if file is tracked by git in nested repo
                has_git = (sources_root / ".git").exists()

                if has_git:
                    # Move via git
                    git_mv = run_cmd(["git", "-C", str(sources_root), "mv", f"{track}/{item.name}", f"{track}/{slug}/source{ext}"], check=False)
                    if git_mv.returncode != 0:
                        shutil.move(item, dest_source)
                else:
                    shutil.move(item, dest_source)

                # PDF text extraction
                extracted_name = None
                if ext == ".pdf":
                    dest_txt = source_bundle_dir / "extracted.txt"
                    print(f"  Extracting PDF text -> {dest_txt.name}...")
                    extract_pdf_text(dest_source, dest_txt)
                    extracted_name = "extracted.txt"

                # Look up catalog metadata
                cat_entry = catalogs_meta.get(slug) or catalogs_meta.get(item.name) or {}
                title = cat_entry.get("title") or slug
                raw_authors = cat_entry.get("author") or cat_entry.get("authors") or []
                if isinstance(raw_authors, str):
                    authors = [a.strip() for a in raw_authors.split(",") if a.strip()]
                elif isinstance(raw_authors, list):
                    authors = raw_authors
                else:
                    authors = []

                year = cat_entry.get("year")
                canonical_url = cat_entry.get("doi_or_url") or cat_entry.get("url") or ""

                meta_data = {
                    "schema_version": 1,
                    "id": slug,
                    "title": title,
                    "authors": authors,
                    "year": year,
                    "canonical_url": canonical_url,
                    "acquisition": {
                        "timestamp": datetime.datetime.now(datetime.timezone.utc).isoformat(),
                        "retrieved_by": "migration_script",
                        "retrieval_method": "legacy_import",
                        "access_tier": cat_entry.get("epistemic_grade", "unspecified"),
                        "fetch_url": canonical_url,
                        "tool": "pdftotext" if ext == ".pdf" else "trafilatura",
                    },
                    "files": {
                        "source": f"source{ext}",
                    }
                }
                if extracted_name:
                    meta_data["files"]["extracted"] = extracted_name

                meta_path = source_bundle_dir / "metadata.yaml"
                with open(meta_path, "w", encoding="utf-8") as f:
                    yaml.dump(meta_data, f, sort_keys=False, allow_unicode=True)

                migrated_count += 1

    print(f"\nTotal sources migrated: {migrated_count}")

    # Update catalogs in design/research
    print("\nUpdating local_archive references in research catalogs...")
    for cat_name in ["verisimilitude-sources.yaml", "ludology-sources.yaml"]:
        cat_file = repo_root / "design" / "research" / cat_name
        if not cat_file.exists():
            continue

        with open(cat_file, "r", encoding="utf-8") as f:
            content = f.read()

        updated_content = re.sub(
            r'(local_archive:\s*["\'])sources/([a-z]+)/([^"\'/\n]+)\.(?:pdf|md)(["\'])',
            r'\1sources/\2/\3\4',
            content,
        )

        if updated_content != content:
            with open(cat_file, "w", encoding="utf-8") as f:
                f.write(updated_content)
            print(f"  Updated {cat_name}")

    # Update markdown links in design/research/extractions/, synthesis/, and consequences/
    print("Updating markdown links in design/research/extractions/, synthesis/, and consequences/...")
    for sub in ("extractions", "synthesis", "consequences"):
        target_dir = repo_root / "design" / "research" / sub
        if target_dir.exists():
            for synth_file in target_dir.rglob("*.md"):
                with open(synth_file, "r", encoding="utf-8") as f:
                    content = f.read()

                updated = re.sub(
                    r'(sources/([a-z]+)/([^/)\s"\'#]+))\.(pdf|md)',
                    r'sources/\2/\3/source.\4',
                    content,
                )

                if updated != content:
                    with open(synth_file, "w", encoding="utf-8") as f:
                        f.write(updated)
                    print(f"  Updated links in {synth_file.relative_to(repo_root)}")


def cmd_check(args):
    sources_root = get_sources_root()

    tracks = ["verisimilitude", "ludology", "ephemera"]
    total = 0
    errors = 0

    print("Checking CardPG Research Sources Vault...\n")

    for track in tracks:
        track_dir = sources_root / track
        if not track_dir.exists():
            continue

        for item in sorted(track_dir.iterdir()):
            if item.name.startswith("."):
                continue
            if item.is_file():
                print(f"[WARN] Flat unmigrated file in track {track}: {item.name}")
                errors += 1
                continue

            total += 1
            bundle = item
            meta_path = bundle / "metadata.yaml"
            if not meta_path.exists():
                print(f"[FAIL] Missing metadata.yaml in {track}/{bundle.name}")
                errors += 1
                continue

            try:
                with open(meta_path, "r", encoding="utf-8") as f:
                    meta = yaml.safe_load(f)
            except Exception as e:
                print(f"[FAIL] Invalid YAML in {track}/{bundle.name}/metadata.yaml: {e}")
                errors += 1
                continue

            files_info = meta.get("files", {})
            source_file = files_info.get("source")
            if not source_file or not (bundle / source_file).exists():
                print(f"[FAIL] Missing source file '{source_file}' in {track}/{bundle.name}")
                errors += 1

            src_path = bundle / source_file if source_file else None
            ext_name = files_info.get("extracted")
            ext_path = bundle / ext_name if ext_name else None
            is_valid, reason = validate_extraction_integrity(src_path, ext_path)
            if not is_valid:
                print(f"[FAIL] Extraction verification failed in {track}/{bundle.name}: {reason}")
                errors += 1

    print(f"\nSummary: Checked {total} sources. Errors/Warnings: {errors}")
    if errors > 0:
        sys.exit(1)


def _reextract_bundle(
    bundle: Path,
    track: str,
    sources_root: Path,
    dry_run: bool,
    pdf_only: bool,
) -> Tuple[str, Optional[Path], str]:
    """Re-extracts one source bundle via a temporary file.

    Returns (status, target_path, detail) where status is one of:
    'changed', 'unchanged', 'skipped', 'failed'.
    """
    pdf_path = bundle / "source.pdf"
    html_path = bundle / "source.html"
    if not html_path.exists():
        html_path = bundle / "source.htm"

    if pdf_path.exists():
        src_path = pdf_path
        ext_name = "extracted.txt"
        extractor = extract_pdf_text
    elif html_path.exists():
        if pdf_only:
            return ("skipped", None, "HTML bundle skipped (--pdf-only)")
        src_path = html_path
        ext_name = "extracted.md"
        extractor = extract_html_text
    else:
        return ("skipped", None, "no source.pdf or source.html")

    ext_path = bundle / ext_name
    with tempfile.TemporaryDirectory(prefix="cardpg-reextract-") as tmp_dir:
        tmp_out = Path(tmp_dir) / ext_name
        if not extractor(src_path, tmp_out):
            return ("failed", ext_path, f"extraction failed for {src_path.name}")
        is_valid, reason = validate_extraction_integrity(src_path, tmp_out)
        if not is_valid:
            return ("failed", ext_path, f"integrity check failed: {reason}")

        new_text = tmp_out.read_text(encoding="utf-8")

    old_text = ext_path.read_text(encoding="utf-8", errors="replace") if ext_path.exists() else None
    if old_text == new_text:
        return ("unchanged", ext_path, "already up to date")

    old_lines = len(old_text.splitlines()) if old_text is not None else 0
    new_lines = len(new_text.splitlines())
    line_delta = new_lines - old_lines
    rel = f"{track}/{bundle.name}/{ext_name}"
    action = "would update" if dry_run else "updated"
    detail = f"{action} {rel} (lines: {old_lines} -> {new_lines}, delta {line_delta:+d})"

    if not dry_run:
        ext_path.write_text(new_text, encoding="utf-8")

    return ("changed", ext_path, detail)


def cmd_reextract(args):
    repo_root = get_repo_root()
    sources_root = get_sources_root()
    tracks = [args.track] if args.track else ["verisimilitude", "ludology", "ephemera"]

    bundles: List[Tuple[str, Path]] = []
    for track in tracks:
        track_dir = sources_root / track
        if not track_dir.exists():
            continue
        for item in sorted(track_dir.iterdir()):
            if item.name.startswith(".") or not item.is_dir():
                continue
            if args.slug and item.name != args.slug:
                continue
            bundles.append((track, item))

    if args.slug and not bundles:
        print(f"Error: Bundle '{args.slug}' not found in selected track(s).", file=sys.stderr)
        sys.exit(1)

    changed_paths: List[Path] = []
    unchanged_count = 0
    skipped_count = 0
    failed_count = 0

    def run_pass():
        nonlocal unchanged_count, skipped_count, failed_count
        for track, bundle in bundles:
            status, target_path, detail = _reextract_bundle(
                bundle=bundle,
                track=track,
                sources_root=sources_root,
                dry_run=args.dry_run,
                pdf_only=args.pdf_only,
            )
            if status == "changed":
                print(f"[CHANGE] {detail}")
                if target_path is not None:
                    changed_paths.append(target_path)
            elif status == "unchanged":
                unchanged_count += 1
            elif status == "skipped":
                skipped_count += 1
            elif status == "failed":
                failed_count += 1
                print(f"[FAIL] {track}/{bundle.name}: {detail}", file=sys.stderr)

    if args.dry_run:
        run_pass()
    else:
        with vault_write_lock(repo_root):
            run_pass()
            if args.commit and failed_count == 0 and changed_paths:
                if (sources_root / ".git").exists():
                    rel_paths = [str(p.relative_to(sources_root)) for p in changed_paths]
                    git_res = run_cmd(["git", "-C", str(sources_root), "add"] + rel_paths, check=False)
                    if git_res.returncode == 0:
                        commit_msg = (
                            f"chore(sources): reextract {args.slug}"
                            if args.slug
                            else "chore(sources): reextract normalized extracted text"
                        )
                        commit_res = run_cmd(
                            ["git", "-C", str(sources_root), "commit", "-m", commit_msg],
                            check=False,
                        )
                        if commit_res.returncode == 0:
                            print("Committed re-extracted files to nested sources git repository.")
                        else:
                            print(
                                f"Warning: git commit in {sources_root} failed: {commit_res.stderr.strip()}",
                                file=sys.stderr,
                            )
                            failed_count += 1
                    else:
                        print(f"Warning: git add in {sources_root} failed: {git_res.stderr.strip()}", file=sys.stderr)
                        failed_count += 1
                else:
                    print(f"Note: {sources_root} is not a git repository; skipping --commit.", file=sys.stderr)

    mode = "Dry-run summary" if args.dry_run else "Re-extraction summary"
    print(
        f"\n{mode}: {len(bundles)} bundles scanned | "
        f"changed: {len(changed_paths)} | unchanged: {unchanged_count} | "
        f"skipped: {skipped_count} | failed: {failed_count}"
    )
    if failed_count > 0:
        sys.exit(1)


def main():
    parser = argparse.ArgumentParser(description="CardPG Research Sources Management Tool")
    subparsers = parser.add_subparsers(dest="command", required=True)

    # Ingest
    ingest_p = subparsers.add_parser("ingest", help="Ingest a new source into the vault")
    source_group = ingest_p.add_mutually_exclusive_group(required=True)
    source_group.add_argument("--url", help="URL to fetch (PDF or web article); mutually exclusive with --file (use --canonical-url to record provenance alongside --file)")
    source_group.add_argument("--file", help="Path to local file to archive (PDF, HTML, MD); mutually exclusive with --url (use --canonical-url to record provenance URL)")
    ingest_p.add_argument("--track", choices=["verisimilitude", "ludology", "ephemera"], default="verisimilitude", help="Target research track")
    ingest_p.add_argument("--slug", help="Kebab-case slug identifier (e.g. author-year-topic)")
    ingest_p.add_argument("--title", help="Document title")
    ingest_p.add_argument("--authors", help="Comma-separated authors")
    ingest_p.add_argument("--year", type=int, help="Publication year")
    ingest_p.add_argument("--canonical-url", help="Canonical publisher URL or DOI landing page")
    ingest_p.add_argument("--doi", help="DOI string (e.g. 10.1016/...)")
    ingest_p.add_argument("--pmc", help="PubMed Central ID (e.g. PMC1234567)")
    ingest_p.add_argument("--retrieved-by", help="Name of researcher or agent persona")
    ingest_p.add_argument("--retrieval-method", choices=["automated_cli", "human_browser", "institutional_library", "manual_import"], help="Retrieval method")
    ingest_p.add_argument("--access-tier", help="Access tier (e.g. tier_1_archive_org, tier_5_pmc)")
    ingest_p.add_argument("--pdf", action="store_true", help="Force treat URL as PDF")
    ingest_p.add_argument("--no-verify", action="store_true", help="Bypass extracted text integrity and anti-bot verification")
    ingest_p.add_argument("--keep-failed", action="store_true", help="Keep downloaded raw files even if verification fails")
    ingest_p.add_argument("--commit", action="store_true", help="Automatically commit to nested sources repository")
    ingest_p.add_argument("--register-catalog", action="store_true", help="Register source into design/research/*-sources.yaml")
    ingest_p.add_argument("--description", help="Summary of empirical data/findings for the catalog entry")
    ingest_p.add_argument("--epistemic-grade", choices=[
        "experimental_archaeology",
        "practitioner_trial",
        "primary_academic",
        "clinical_dataset",
        "historical_treatise",
        "historical_scientific",
        "governmental_standard",
        "extension_bulletin",
        "secondary_academic",
        "craft_treatise",
    ], default="primary_academic", help="Epistemic grade rating for catalog entry")
    ingest_p.add_argument("--section", choices=[
        "foundational_scientific_medical",
        "modeling_crafting_materials_metallurgy",
        "modeling_logistics_transport_materials",
        "modeling_social_psychology_legal",
        "modeling_arcane_sensory_electrotrauma",
        "modeling_injury_damage_harm",
        "modeling_physical_costs_of_effort",
        "modeling_armor_weapons_combat",
    ], default=None, help="Target section in verisimilitude-sources.yaml")
    ingest_p.add_argument("--entry-type", default="journal_article", help="Entry type: journal_article, report, manual, clinical_chapter, etc.")
    ingest_p.add_argument("--publication", help="Journal, publisher, or institution name")
    ingest_p.add_argument("--vetting-summary", help="Summary of empirical vetting evaluation")
    ingest_p.add_argument("--vetting-type", default="empirical literature verification", help="Vetting category type")
    ingest_p.add_argument("--relevance", help="Relevance to CardPG (Track B ludology)")
    ingest_p.add_argument("--key-concepts", help="Comma-separated key concepts (Track B ludology)")

    # Migrate
    subparsers.add_parser("migrate", help="Migrate legacy flat source files to directories")

    # Check
    check_p = subparsers.add_parser("check", help="Verify vault source bundles and metadata integrity")
    check_p.add_argument("--citations", action="store_true", help="Also audit structured citation quotes in syntheses")
    check_p.add_argument("-u", "--update-locators", action="store_true", help="Update clickable locator links during citation audit")

    # Reextract
    reextract_p = subparsers.add_parser(
        "reextract",
        help="Deterministically regenerate extracted.* from source.* across existing bundles",
    )
    reextract_p.add_argument(
        "--track",
        choices=["verisimilitude", "ludology", "ephemera"],
        help="Limit re-extraction to a single track",
    )
    reextract_p.add_argument("--slug", help="Limit re-extraction to a single bundle slug")
    reextract_p.add_argument(
        "--dry-run",
        action="store_true",
        help="Preview bundles that would change without modifying files or committing",
    )
    reextract_p.add_argument(
        "--pdf-only",
        action="store_true",
        help="Only re-extract PDF bundles (source.pdf -> extracted.txt)",
    )
    reextract_p.add_argument(
        "--commit",
        action="store_true",
        help="Automatically commit updated extracted files to nested sources repository",
    )

    # Audit Citations
    audit_p = subparsers.add_parser("audit-citations", help="Audit structured citations and verify quotes in research syntheses")
    audit_p.add_argument("targets", nargs="*", help="Markdown file(s) or directories to audit")
    audit_p.add_argument("--all", action="store_true", help="Scan both syntheses and theory readings")
    audit_p.add_argument("-v", "--verbose", action="store_true", help="Verbose output")
    audit_p.add_argument("-u", "--update-locators", action="store_true", help="Update clickable locator links in documents")

    args = parser.parse_args()

    if args.command == "ingest":
        cmd_ingest(args)
    elif args.command == "migrate":
        cmd_migrate(args)
    elif args.command == "reextract":
        cmd_reextract(args)
    elif args.command == "check":
        cmd_check(args)
        if getattr(args, "citations", False):
            print("\nRunning citation quote audit on syntheses...\n")
            audit_cmd = [str(get_repo_root() / "scripts" / "audit-citations")]
            if getattr(args, "update_locators", False):
                audit_cmd.append("-u")
            res = subprocess.run(audit_cmd)
            if res.returncode != 0:
                sys.exit(res.returncode)
    elif args.command == "audit-citations":
        audit_cmd = [str(get_repo_root() / "scripts" / "audit-citations")] + sys.argv[2:]
        res = subprocess.run(audit_cmd)
        sys.exit(res.returncode)


if __name__ == "__main__":
    main()
