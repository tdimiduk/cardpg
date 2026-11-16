#!/usr/bin/env python3
"""Geometry-aware PDF text extraction using Poppler pdftotext -bbox-layout + -layout.

Segments each PDF page vertically into Y-bands around wide/full-width blocks,
classifies 2-column prose bands (rejecting tables and >2-column layouts),
reconstructs 2-column prose in logical left-then-right reading order from
<word> coordinates, and falls back to pdftotext -layout (or spatial grid
reconstruction on mixed pages) for single-column, tabular, and wide bands.
"""

from dataclasses import dataclass
import re
import shutil
import statistics
import subprocess
from pathlib import Path
from typing import Callable, Dict, List, Optional, Set, Tuple
import xml.etree.ElementTree as ET


# XML 1.0 illegal control characters occasionally emitted by Poppler -bbox-layout.
INVALID_XML_CTRL_RE = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f]")

XHTML_NS = {"x": "http://www.w3.org/1999/xhtml"}

# Punctuation/superscript tokens that attach tightly to a preceding word when gap <= 0.55pt.
TIGHT_ATTACH_RE = re.compile(
    r"^(?:[,.;:!?\)\]}\u00ae\u2020\u2021\u00b0%]+|\[[0-9,\-\u2013]+\]|[0-9]+|[0-9]+(?:peak|max)|[ij]j?|[01]j)$"
)


@dataclass(frozen=True)
class BBoxWord:
    xMin: float
    yMin: float
    xMax: float
    yMax: float
    text: str


@dataclass(frozen=True)
class TextSegment:
    """Horizontal run of words on one <line>, split at wide column gaps."""

    xMin: float
    yMin: float
    xMax: float
    yMax: float
    words: Tuple[BBoxWord, ...]
    block_id: int


@dataclass(frozen=True)
class PageBand:
    """Vertical slice of a page classified as 2-column prose or spatial/layout."""

    yMin: float
    yMax: float
    segments: Tuple[TextSegment, ...]
    kind: str  # "2col_prose", "barrier", "header", "footer", "non_2col"
    is_two_col_prose: bool
    is_prose: bool
    gutter_x: Optional[float]
    reason: str


@dataclass(frozen=True)
class PageGeometry:
    page_num: int
    width: float
    height: float
    bands: Tuple[PageBand, ...]
    margin_watermarks: Tuple[TextSegment, ...]


def run_pdftotext(pdf_path: Path, args: List[str]) -> bytes:
    """Runs pdftotext and returns raw stdout bytes, raising RuntimeError on failure."""
    res = subprocess.run(
        ["pdftotext"] + args + [str(pdf_path), "-"],
        capture_output=True,
        check=False,
    )
    if res.returncode != 0:
        err = res.stderr.decode("utf-8", errors="replace").strip()
        raise RuntimeError(f"pdftotext {' '.join(args)} failed on {pdf_path}: {err}")
    return res.stdout


def extract_layout_pages(pdf_path: Path) -> List[str]:
    """Extracts per-page text via pdftotext -layout, split on form-feed."""
    raw = run_pdftotext(pdf_path, ["-layout"]).decode("utf-8", errors="replace")
    pages = raw.split("\x0c")
    if pages and pages[-1] == "":
        pages = pages[:-1]
    return pages


def _is_rotated_margin_block(
    bx0: float,
    by0: float,
    bx1: float,
    by1: float,
    line_heights: List[float],
    page_w: float,
    page_h: float,
) -> bool:
    """Detects narrow full-height rotated margin watermarks (e.g., NAS footer along left edge)."""
    bw = bx1 - bx0
    bh = by1 - by0
    if bw < 0.10 * page_w and bh > 3.0 * max(bw, 1.0) and bh > 0.15 * page_h:
        if line_heights and max(line_heights) > 40.0:
            return True
    return False


def parse_bbox_pages(
    pdf_path: Path,
) -> List[Tuple[float, float, List[TextSegment], List[TextSegment]]]:
    """Parses pdftotext -bbox-layout XHTML into per-page segments and margin watermarks."""
    raw_bytes = run_pdftotext(pdf_path, ["-bbox-layout"])
    cleaned = INVALID_XML_CTRL_RE.sub("", raw_bytes.decode("utf-8", errors="replace"))
    root = ET.fromstring(cleaned)

    parsed_pages: List[Tuple[float, float, List[TextSegment], List[TextSegment]]] = []
    for pg in root.findall(".//x:page", XHTML_NS):
        w = float(pg.attrib["width"])
        h = float(pg.attrib["height"])

        raw_blocks = []
        max_x = 0.0
        max_y = 0.0
        for bi, blk in enumerate(pg.findall(".//x:block", XHTML_NS)):
            bx0 = float(blk.attrib["xMin"])
            by0 = float(blk.attrib["yMin"])
            bx1 = float(blk.attrib["xMax"])
            by1 = float(blk.attrib["yMax"])
            lines = []
            for ln in blk.findall("x:line", XHTML_NS):
                ly0 = float(ln.attrib["yMin"])
                ly1 = float(ln.attrib["yMax"])
                wds = []
                for wd in ln.findall("x:word", XHTML_NS):
                    t = wd.text or ""
                    if not t:
                        continue
                    wds.append(
                        BBoxWord(
                            float(wd.attrib["xMin"]),
                            float(wd.attrib["yMin"]),
                            float(wd.attrib["xMax"]),
                            float(wd.attrib["yMax"]),
                            t,
                        )
                    )
                if wds:
                    lines.append((ly0, ly1, wds))
            if lines:
                max_x = max(max_x, bx1)
                max_y = max(max_y, by1)
                raw_blocks.append((bi, bx0, by0, bx1, by1, lines))

        # Poppler occasionally emits MediaBox dimensions on rotated pages while coords are rotated.
        if max_x > w + 5.0 or max_y > h + 5.0:
            w, h = h, w

        segs: List[TextSegment] = []
        watermarks: List[TextSegment] = []
        for bi, bx0, by0, bx1, by1, lines in raw_blocks:
            line_heights = [ly1 - ly0 for ly0, ly1, _ in lines]
            if _is_rotated_margin_block(bx0, by0, bx1, by1, line_heights, w, h):
                for _, _, wds in lines:
                    wds_s = tuple(sorted(wds, key=lambda wd: wd.xMin))
                    watermarks.append(
                        TextSegment(
                            min(x.xMin for x in wds_s),
                            min(x.yMin for x in wds_s),
                            max(x.xMax for x in wds_s),
                            max(x.yMax for x in wds_s),
                            wds_s,
                            bi,
                        )
                    )
                continue

            for ly0, ly1, wds in lines:
                wds_sorted = sorted(wds, key=lambda wd: wd.xMin)
                gap_split = max(8.0, 0.85 * (ly1 - ly0))
                cur: List[BBoxWord] = [wds_sorted[0]]
                for wd in wds_sorted[1:]:
                    if wd.xMin - cur[-1].xMax >= gap_split:
                        segs.append(
                            TextSegment(
                                cur[0].xMin,
                                min(x.yMin for x in cur),
                                max(x.xMax for x in cur),
                                max(x.yMax for x in cur),
                                tuple(cur),
                                bi,
                            )
                        )
                        cur = [wd]
                    else:
                        cur.append(wd)
                segs.append(
                    TextSegment(
                        cur[0].xMin,
                        min(x.yMin for x in cur),
                        max(x.xMax for x in cur),
                        max(x.yMax for x in cur),
                        tuple(cur),
                        bi,
                    )
                )

        parsed_pages.append((w, h, segs, watermarks))
    return parsed_pages


def find_vertical_gutter(segs: List[TextSegment], page_w: float) -> Optional[float]:
    """Finds the cleanest vertical column gutter in [0.36*W, 0.64*W] with zero straddling words."""
    all_words = [wd for s in segs for wd in s.words]
    if not all_words:
        return None
    best_x: Optional[float] = None
    best_score = -1.0
    step = max(1.0, page_w / 300.0)
    x = 0.36 * page_w
    while x <= 0.64 * page_w:
        if not any(wd.xMin < x - 1.5 and wd.xMax > x + 1.5 for wd in all_words):
            left_max = max((wd.xMax for wd in all_words if wd.xMax <= x + 1.5), default=0.0)
            right_min = min((wd.xMin for wd in all_words if wd.xMin >= x - 1.5), default=page_w)
            gap = right_min - left_max
            score = gap - abs(x - 0.5 * page_w) * 0.05
            if gap >= 6.0 and score > best_score:
                best_score = score
                best_x = (left_max + right_min) / 2.0
        x += step
    return best_x


def _has_interior_table_gutter(
    side_segs: List[TextSegment], side_xmin: float, side_xmax: float
) -> bool:
    """Rejects >2-column tables where one half of the page contains aligned sub-columns."""
    sw = side_xmax - side_xmin
    if sw < 40.0 or len(side_segs) < 4:
        return False
    wds = [wd for s in side_segs for wd in s.words]
    rows: Dict[int, List[BBoxWord]] = {}
    for s in side_segs:
        yk = round(0.5 * (s.yMin + s.yMax) / 4.0)
        rows.setdefault(yk, []).extend(s.words)
    if len(rows) < 4:
        return False
    x = side_xmin + 0.08 * sw
    end_x = side_xmax - 0.16 * sw
    while x <= end_x:
        if not any(wd.xMin < x - 1.0 and wd.xMax > x + 1.0 for wd in wds):
            l_max = max((wd.xMax for wd in wds if wd.xMax <= x), default=side_xmin)
            r_min = min((wd.xMin for wd in wds if wd.xMin >= x), default=side_xmax)
            if r_min - l_max >= 6.0:
                both = 0
                left_rows = 0
                right_rows = 0
                for rwds in rows.values():
                    has_l = any(wd.xMax <= x for wd in rwds)
                    has_r = any(wd.xMin >= x for wd in rwds)
                    if has_l and has_r:
                        both += 1
                    elif has_l:
                        left_rows += 1
                    elif has_r:
                        right_rows += 1
                if both >= max(3, int(0.35 * len(rows))) or (
                    left_rows >= 3 and right_rows >= 3 and r_min - l_max >= 10.0
                ):
                    return True
        x += 3.0
    return False


def classify_band(
    segs: List[TextSegment], page_w: float
) -> Tuple[bool, str, Optional[float]]:
    """Classifies whether a Y-band represents 2-column prose (vs tables or 1-column text)."""
    if len(segs) < 8:
        return False, f"too_few({len(segs)})", None
    gx = find_vertical_gutter(segs, page_w)
    if gx is None:
        return False, "no_gutter", None

    left_segs = [s for s in segs if s.xMax <= gx + 2.0]
    right_segs = [s for s in segs if s.xMin >= gx - 2.0]
    if len(left_segs) < 4 or len(right_segs) < 4:
        return False, f"side({len(left_segs)},{len(right_segs)})", gx

    ly0, ly1 = min(s.yMin for s in left_segs), max(s.yMax for s in left_segs)
    ry0, ry1 = min(s.yMin for s in right_segs), max(s.yMax for s in right_segs)
    if min(ly1, ry1) - max(ly0, ry0) <= 0.0:
        return False, "no_y_overlap", gx

    l_xmin, l_xmax = min(s.xMin for s in left_segs), max(s.xMax for s in left_segs)
    r_xmin, r_xmax = min(s.xMin for s in right_segs), max(s.xMax for s in right_segs)
    lw = l_xmax - l_xmin
    rw = r_xmax - r_xmin
    if lw < 0.22 * page_w or rw < 0.22 * page_w:
        return False, f"narrow({lw / page_w:.2f},{rw / page_w:.2f})", gx

    if _has_interior_table_gutter(left_segs, l_xmin, l_xmax) or _has_interior_table_gutter(
        right_segs, r_xmin, r_xmax
    ):
        return False, "interior_gutter", gx

    l_wpl = statistics.mean(len(s.words) for s in left_segs)
    r_wpl = statistics.mean(len(s.words) for s in right_segs)
    if l_wpl < 3.2 or r_wpl < 3.2:
        return False, f"wpl({l_wpl:.1f},{r_wpl:.1f})", gx

    l_fill = sum(1 for s in left_segs if (s.xMax - s.xMin) >= 0.55 * lw) / len(left_segs)
    r_fill = sum(1 for s in right_segs if (s.xMax - s.xMin) >= 0.55 * rw) / len(right_segs)
    if l_fill < 0.35 or r_fill < 0.35:
        return False, f"fill({l_fill:.2f},{r_fill:.2f})", gx

    return True, "2col_prose", gx


def _looks_like_wide_prose(segs: List[TextSegment], page_w: float) -> bool:
    """Checks if a wide barrier band is flowing prose (not a table/equation/figure)."""
    if len(segs) < 3:
        return False
    xmin = min(s.xMin for s in segs)
    xmax = max(s.xMax for s in segs)
    if xmax - xmin < 0.40 * page_w:
        return False
    if _has_interior_table_gutter(segs, xmin, xmax):
        return False
    mean_wpl = statistics.mean(len(s.words) for s in segs)
    return mean_wpl >= 5.0


def segment_page(page_w: float, page_h: float, segs: List[TextSegment]) -> List[PageBand]:
    """Segments a page vertically into Y-bands around wide/central-crossing segments."""
    if not segs:
        return []

    raw_barriers = [
        s
        for s in segs
        if (s.xMin < 0.42 * page_w and s.xMax > 0.58 * page_w)
        or (s.xMax - s.xMin > 0.55 * page_w)
    ]
    barrier_ids = {id(s) for s in raw_barriers}
    non_barriers = [s for s in segs if id(s) not in barrier_ids]

    # Also treat vertically isolated lines crossing 0.50*W as barriers when centered or in margin zones.
    for s in non_barriers:
        if s.xMin < 0.50 * page_w and s.xMax > 0.50 * page_w:
            has_y_partner = any(
                o is not s and min(s.yMax, o.yMax) - max(s.yMin, o.yMin) > 0.0
                for o in non_barriers
            )
            if not has_y_partner:
                xc = 0.5 * (s.xMin + s.xMax)
                if 0.36 * page_w <= xc <= 0.64 * page_w or s.yMax < 0.22 * page_h or s.yMin > 0.85 * page_h:
                    raw_barriers.append(s)
                    barrier_ids.add(id(s))
    non_barriers = [s for s in segs if id(s) not in barrier_ids]

    # Discard lone 1-line "barriers" tightly sandwiched (< 6pt above and below) inside active 2-col prose
    # (e.g., an OCR stray glyph bridging the column gutter on a single line as in butler-2007 p. 17).
    barriers: List[TextSegment] = []
    for s in raw_barriers:
        has_close_barrier = any(
            o is not s and max(0.0, max(o.yMin - s.yMax, s.yMin - o.yMax)) <= 12.0
            for o in raw_barriers
        )
        if not has_close_barrier and 0.14 * page_h <= s.yMin and s.yMax <= 0.86 * page_h:
            close_above = any(
                0.0 <= s.yMin - o.yMax <= 6.0 and (o.xMax < 0.52 * page_w or o.xMin > 0.48 * page_w)
                for o in non_barriers
            )
            close_below = any(
                0.0 <= o.yMin - s.yMax <= 6.0 and (o.xMax < 0.52 * page_w or o.xMin > 0.48 * page_w)
                for o in non_barriers
            )
            if close_above and close_below:
                continue
        barriers.append(s)

    barrier_ids = {id(s) for s in barriers}

    # Include trailing/short lines from the same Poppler block (e.g., last short line of an abstract)
    # when that block is predominantly wide barriers (not a 2-col merged block).
    block_counts: Dict[int, Tuple[int, int]] = {}
    for s in segs:
        b_cnt, nb_cnt = block_counts.get(s.block_id, (0, 0))
        if id(s) in barrier_ids:
            block_counts[s.block_id] = (b_cnt + 1, nb_cnt)
        else:
            block_counts[s.block_id] = (b_cnt, nb_cnt + 1)
    for s in segs:
        if id(s) not in barrier_ids:
            b_cnt, nb_cnt = block_counts[s.block_id]
            if b_cnt >= 2 and b_cnt >= nb_cnt and nb_cnt <= 2:
                barriers.append(s)
                barrier_ids.add(id(s))

    # Merge barrier Y-intervals across normal line/paragraph spacing (<= 12pt).
    merged_barriers: List[Tuple[float, float]] = []
    for y0, y1 in sorted((s.yMin, s.yMax) for s in barriers):
        if merged_barriers and y0 <= merged_barriers[-1][1] + 12.0:
            merged_barriers[-1] = (merged_barriers[-1][0], max(merged_barriers[-1][1], y1))
        else:
            merged_barriers.append((y0, y1))

    barrier_buckets: List[List[TextSegment]] = [[] for _ in merged_barriers]
    gap_buckets: List[List[TextSegment]] = [[] for _ in range(len(merged_barriers) + 1)]

    for s in segs:
        yc = 0.5 * (s.yMin + s.yMax)
        if id(s) in barrier_ids:
            for idx, (by0, by1) in enumerate(merged_barriers):
                if by0 - 1.0 <= yc <= by1 + 1.0:
                    barrier_buckets[idx].append(s)
                    break
        else:
            placed = False
            for idx, (by0, by1) in enumerate(merged_barriers):
                if by0 - 1.0 <= yc <= by1 + 1.0:
                    barrier_buckets[idx].append(s)
                    placed = True
                    break
                if yc < by0 - 1.0:
                    gap_buckets[idx].append(s)
                    placed = True
                    break
            if not placed:
                gap_buckets[-1].append(s)

    bands: List[PageBand] = []

    for b_segs in barrier_buckets:
        if not b_segs:
            continue
        b_sorted = tuple(sorted(b_segs, key=lambda s: (s.yMin, s.xMin)))
        bands.append(
            PageBand(
                yMin=min(s.yMin for s in b_sorted),
                yMax=max(s.yMax for s in b_sorted),
                segments=b_sorted,
                kind="barrier",
                is_two_col_prose=False,
                is_prose=_looks_like_wide_prose(list(b_sorted), page_w),
                gutter_x=None,
                reason="barrier",
            )
        )

    for g_segs in gap_buckets:
        if not g_segs:
            continue
        gs = sorted(g_segs, key=lambda s: (s.yMin, s.xMin))
        sub_bands: List[List[TextSegment]] = [[gs[0]]]
        cur_ymax = gs[0].yMax
        for s in gs[1:]:
            if s.yMin - cur_ymax > 36.0:
                sub_bands.append([s])
                cur_ymax = s.yMax
            else:
                sub_bands[-1].append(s)
                cur_ymax = max(cur_ymax, s.yMax)

        for sb in sub_bands:
            sb_s = sorted(sb, key=lambda s: (s.yMin, s.xMin))
            if len(sb_s) > 2:
                top_y1 = sb_s[0].yMax
                top = [s for s in sb_s if s.yMin <= top_y1 + 2.0]
                rest = [s for s in sb_s if s not in top]
                if rest and top_y1 < 0.14 * page_h and (min(s.yMin for s in rest) - max(s.yMax for s in top)) > 12.0:
                    bands.append(
                        PageBand(
                            yMin=min(s.yMin for s in top),
                            yMax=max(s.yMax for s in top),
                            segments=tuple(top),
                            kind="header",
                            is_two_col_prose=False,
                            is_prose=False,
                            gutter_x=None,
                            reason="header_edge",
                        )
                    )
                    sb_s = rest

            if len(sb_s) > 2:
                max_y = max(s.yMax for s in sb_s)
                bot_near = [s for s in sb_s if s.yMax >= max_y - 12.0]
                bot_y0 = min(s.yMin for s in bot_near)
                bot = [s for s in sb_s if s.yMax >= bot_y0 - 1.0]
                rest = [s for s in sb_s if s not in bot]
                if rest and bot_y0 > 0.85 * page_h and (bot_y0 - max(s.yMax for s in rest)) > 12.0:
                    bands.append(
                        PageBand(
                            yMin=min(s.yMin for s in bot),
                            yMax=max(s.yMax for s in bot),
                            segments=tuple(bot),
                            kind="footer",
                            is_two_col_prose=False,
                            is_prose=False,
                            gutter_x=None,
                            reason="footer_edge",
                        )
                    )
                    sb_s = rest

            ok, reason, gx = classify_band(sb_s, page_w)
            bands.append(
                PageBand(
                    yMin=min(s.yMin for s in sb_s),
                    yMax=max(s.yMax for s in sb_s),
                    segments=tuple(sb_s),
                    kind="2col_prose" if ok else "non_2col",
                    is_two_col_prose=ok,
                    is_prose=ok,
                    gutter_x=gx,
                    reason=reason,
                )
            )

    bands.sort(key=lambda b: b.yMin)
    return bands


def analyze_pdf_geometry(pdf_path: Path) -> List[PageGeometry]:
    """Parses and classifies all pages of a PDF into Y-bands."""
    parsed = parse_bbox_pages(pdf_path)
    out: List[PageGeometry] = []
    for idx, (w, h, segs, watermarks) in enumerate(parsed, 1):
        bands = tuple(segment_page(w, h, segs))
        out.append(
            PageGeometry(
                page_num=idx,
                width=w,
                height=h,
                bands=bands,
                margin_watermarks=tuple(watermarks),
            )
        )
    return out


def _should_join_tight(prev: BBoxWord, cur: BBoxWord) -> bool:
    """Determines whether two adjacent words on a line join without a space."""
    gap = cur.xMin - prev.xMax
    href = min(prev.yMax - prev.yMin, cur.yMax - cur.yMin)
    if gap <= max(0.22, 0.04 * href):
        # Guard against merging single-letter words like 'A' + 'list' in OCR'd PDFs.
        if prev.text in ("A", "I") and cur.text[:1].islower():
            return False
        return True
    if gap <= 0.55:
        if TIGHT_ATTACH_RE.match(cur.text):
            return True
        if len(prev.text) == 1 and prev.text.isupper() and cur.text.isupper() and len(cur.text) >= 2:
            return True
    return False


def _merge_visual_lines(
    segs: List[TextSegment],
) -> List[Tuple[float, float, float, float, int, List[BBoxWord]]]:
    """Groups segments into visual horizontal lines by Y-overlap, returning line metadata + words."""
    if not segs:
        return []
    ordered = sorted(segs, key=lambda s: (s.yMin, s.xMin))
    groups: List[List[TextSegment]] = [[ordered[0]]]
    for s in ordered[1:]:
        ref = groups[-1][0]
        ref_h = max(1.0, ref.yMax - ref.yMin)
        cur_h = max(1.0, s.yMax - s.yMin)
        overlap = min(ref.yMax, s.yMax) - max(ref.yMin, s.yMin)
        if overlap > 0.35 * min(ref_h, cur_h):
            groups[-1].append(s)
        else:
            groups.append([s])

    lines = []
    for grp in groups:
        wds = sorted((wd for s in grp for wd in s.words), key=lambda wd: wd.xMin)
        y0 = min(wd.yMin for wd in wds)
        y1 = max(wd.yMax for wd in wds)
        x0 = wds[0].xMin
        x1 = wds[-1].xMax
        blk_id = grp[0].block_id
        lines.append((x0, y0, x1, y1, blk_id, wds))
    return lines


def _emit_column_prose(segs: List[TextSegment], char_w: float) -> str:
    """Reconstructs sequential prose text for one column of a 2-column prose band."""
    vlines = _merge_visual_lines(segs)
    if not vlines:
        return ""

    dys = []
    for i in range(1, len(vlines)):
        yc_prev = 0.5 * (vlines[i - 1][1] + vlines[i - 1][3])
        yc_cur = 0.5 * (vlines[i][1] + vlines[i][3])
        dy = yc_cur - yc_prev
        if dy > 2.0:
            dys.append(dy)
    typical_dy = statistics.median(dys) if dys else 10.0

    col_xmin = min(vl[0] for vl in vlines)
    col_xmax = max(vl[2] for vl in vlines)
    col_width = max(1.0, col_xmax - col_xmin)

    out_parts: List[str] = []
    for idx, (x0, y0, x1, y1, blk_id, wds) in enumerate(vlines):
        if idx > 0:
            px0, py0, px1, py1, pblk_id, _ = vlines[idx - 1]
            yc_prev = 0.5 * (py0 + py1)
            yc_cur = 0.5 * (y0 + y1)
            dy = yc_cur - yc_prev
            href = max(4.0, y1 - y0)

            is_para = False
            if dy > 1.35 * typical_dy:
                is_para = True
            elif blk_id != pblk_id and (dy > 1.12 * typical_dy or px1 < col_xmax - 0.15 * col_width):
                is_para = True
            elif (x0 - col_xmin) >= 0.85 * href and px0 <= col_xmin + 0.4 * href and px1 < col_xmax - 0.10 * col_width:
                is_para = True

            if is_para:
                out_parts.append("")

        buf: List[str] = [wds[0].text]
        prev_wd = wds[0]
        for wd in wds[1:]:
            gap = wd.xMin - prev_wd.xMax
            href = max(4.0, min(prev_wd.yMax - prev_wd.yMin, wd.yMax - wd.yMin))
            if _should_join_tight(prev_wd, wd):
                buf.append(wd.text)
            elif gap > max(8.0, 1.3 * href):
                spaces = max(2, min(20, round(gap / max(3.5, char_w))))
                buf.append(" " * spaces + wd.text)
            else:
                buf.append(" " + wd.text)
            prev_wd = wd
        out_parts.append("".join(buf).rstrip())

    return "\n".join(out_parts)


def _emit_spatial_band(segs: List[TextSegment], page_min_x: float, char_w: float) -> str:
    """Reconstructs spatial column alignment for wide/tabular/header/footer bands on mixed pages."""
    all_words = sorted(
        (wd for s in segs for wd in s.words),
        key=lambda wd: (wd.yMin, wd.xMin),
    )
    if not all_words:
        return ""

    # Group words into visual lines using running core y-band.
    vlines: List[Tuple[float, float, List[BBoxWord]]] = []
    for wd in all_words:
        if vlines:
            ly0, ly1, lwds = vlines[-1]
            lh = max(1.0, ly1 - ly0)
            wh = max(1.0, wd.yMax - wd.yMin)
            overlap = min(ly1, wd.yMax) - max(ly0, wd.yMin)
            if overlap > 0.25 * min(lh, wh):
                lwds.append(wd)
                # Keep core line height bounded to first word's baseline/cap band to avoid runaway drift.
                vlines[-1] = (min(ly0, wd.yMin), max(ly1, wd.yMax), lwds)
                continue
        vlines.append((wd.yMin, wd.yMax, [wd]))

    dys = []
    for i in range(1, len(vlines)):
        yc_prev = 0.5 * (vlines[i - 1][0] + vlines[i - 1][1])
        yc_cur = 0.5 * (vlines[i][0] + vlines[i][1])
        dy = yc_cur - yc_prev
        if dy > 2.0:
            dys.append(dy)
    typical_dy = statistics.median(dys) if dys else 10.0

    lines_out: List[str] = []
    for idx, (y0, y1, wds) in enumerate(vlines):
        if idx > 0:
            py0, py1, _ = vlines[idx - 1]
            dy = 0.5 * (y0 + y1) - 0.5 * (py0 + py1)
            if dy > 1.45 * typical_dy:
                lines_out.append("")

        wds_s = sorted(wds, key=lambda wd: wd.xMin)
        target_start = max(0, round((wds_s[0].xMin - page_min_x) / char_w))
        buf: List[str] = [" " * target_start, wds_s[0].text]
        col = target_start + len(wds_s[0].text)
        prev = wds_s[0]
        for wd in wds_s[1:]:
            gap = wd.xMin - prev.xMax
            href = max(4.0, min(prev.yMax - prev.yMin, wd.yMax - wd.yMin))
            if _should_join_tight(prev, wd):
                buf.append(wd.text)
                col += len(wd.text)
            elif gap <= max(7.5, 1.1 * href):
                buf.append(" " + wd.text)
                col += 1 + len(wd.text)
            else:
                tcol = max(col + 2, round((wd.xMin - page_min_x) / char_w))
                buf.append(" " * (tcol - col) + wd.text)
                col = tcol + len(wd.text)
            prev = wd
        lines_out.append("".join(buf).rstrip())

    return "\n".join(lines_out)


# Unhyphenated standalone word tokens and inline hyphenated compounds for vocabulary guarding.
UNHYPHENATED_WORD_RE = re.compile(r"(?<![A-Za-z-])[A-Za-z]{2,}(?![A-Za-z-])")
HYPHENATED_COMPOUND_RE = re.compile(r"(?<![A-Za-z-])[A-Za-z]+-[A-Za-z]+(?:-[A-Za-z]+)*(?![A-Za-z-])")

# Double-hyphen line-break wrap (e.g., "post-\n-exercise" -> "post-exercise").
DOUBLE_HYPHEN_WRAP_RE = re.compile(
    r"([A-Za-z]*[a-z]{2,})-[ \t]*\n([ \t]*)(-[a-z]{2,})"
    r"([.,;:!?\)\]\u00ae\u2020\u2021'\"\u201d\u2019]*(?:\[[0-9,\-\u2013]+\])?)([ \t]*)(?:(?<=[ \t])|(?=\n|$))"
)

# Single-hyphen line-break wrap (e.g., "concen-\ntrations" -> "concentrations").
SINGLE_HYPHEN_WRAP_RE = re.compile(
    r"([A-Za-z]*[a-z]{2,})-[ \t]*\n([ \t]*)([a-z]{2,})"
    r"([.,;:!?\)\]\u00ae\u2020\u2021'\"\u201d\u2019]*(?:\[[0-9,\-\u2013]+\])?)([ \t]*)(?:(?<=[ \t])|(?=\n|$))"
)

# Multi-space interior column gap in -layout lines (indicates a table/multi-column row).
TABULAR_GAP_RE = re.compile(r"\S {3,}\S")


def _is_non2col_page_prose(geom: PageGeometry) -> bool:
    """Heuristically determines if a non-2-column page is predominantly flowing 1-col prose."""
    body_bands = [b for b in geom.bands if b.kind not in ("header", "footer")]
    total_segs = sum(len(b.segments) for b in body_bands)
    if total_segs < 4:
        return False

    prose_segs = 0
    for b in body_bands:
        segs = list(b.segments)
        if not segs:
            continue
        xmin = min(s.xMin for s in segs)
        xmax = max(s.xMax for s in segs)
        if _has_interior_table_gutter(segs, xmin, xmax):
            continue
        mean_wpl = statistics.mean(len(s.words) for s in segs)
        if mean_wpl >= 4.0:
            prose_segs += len(segs)

    return prose_segs >= 5 and prose_segs >= 0.55 * total_segs


def _query_aspell_accepted(candidates: Set[str]) -> Set[str]:
    """Batch-checks candidate words via `aspell list --lang=en`, degrading gracefully if absent."""
    if not candidates:
        return set()
    aspell_bin = shutil.which("aspell")
    if not aspell_bin:
        return set()
    try:
        sorted_cands = sorted(candidates)
        res = subprocess.run(
            [aspell_bin, "list", "--lang=en"],
            input="\n".join(sorted_cands),
            text=True,
            capture_output=True,
            check=False,
        )
        if res.returncode != 0:
            return set()
        rejected = {line.strip().lower() for line in res.stdout.splitlines() if line.strip()}
        return {c for c in sorted_cands if c not in rejected}
    except Exception:
        return set()


def _line_has_tabular_gap(text: str, start: int, end: int) -> bool:
    """Checks whether the enclosing line before `start` or the continuation line around `end` contains a multi-space table gap."""
    line1_start = text.rfind("\n", 0, start) + 1
    line2_start = text.rfind("\n", 0, end) + 1
    line2_end = text.find("\n", end)
    if line2_end == -1:
        line2_end = len(text)
    line1 = text[line1_start:start]
    line2 = text[line2_start:line2_end]
    return bool(TABULAR_GAP_RE.search(line1) or TABULAR_GAP_RE.search(line2))


def dehyphenate_prose_chunks(
    page_chunks: List[List[Tuple[str, bool, bool]]],
) -> List[List[str]]:
    """Applies hybrid guarded ASCII de-hyphenation exclusively to classified prose chunks.

    Each chunk is `(text, is_prose, check_tabular_lines)`. Non-prose chunks (tables,
    diagrams, headers/footers) are returned untouched.
    """
    doc_unhyphenated: Set[str] = set()
    doc_hyphenated: Set[str] = set()
    aspell_candidates: Set[str] = set()

    for chunks in page_chunks:
        for text, is_prose, _ in chunks:
            if not is_prose:
                continue
            for tok in UNHYPHENATED_WORD_RE.findall(text):
                doc_unhyphenated.add(tok.lower())
            for comp in HYPHENATED_COMPOUND_RE.findall(text):
                low = comp.lower()
                doc_hyphenated.add(low)
                parts = low.split("-")
                for i in range(len(parts) - 1):
                    doc_hyphenated.add(f"{parts[i]}-{parts[i + 1]}")

    for chunks in page_chunks:
        for text, is_prose, _ in chunks:
            if not is_prose:
                continue
            for m in SINGLE_HYPHEN_WRAP_RE.finditer(text):
                prefix, suffix = m.group(1), m.group(3)
                joined = (prefix + suffix).lower()
                comp = f"{prefix}-{suffix}".lower()
                if comp not in doc_hyphenated and joined not in doc_unhyphenated:
                    aspell_candidates.add(joined)

    aspell_accepted = _query_aspell_accepted(aspell_candidates)

    def _format_unwrapped(text: str, m: re.Match) -> str:
        prefix, indent, suffix, punct, _ = m.groups()
        joined = f"{prefix}{suffix}{punct}"
        if m.end() < len(text) and text[m.end()] != "\n":
            return f"{joined}\n{indent}"
        return joined

    def _unwrap_text(text: str, check_tabular: bool) -> str:
        # 1. Unwrap double-hyphen wraps (post-\n-exercise -> post-exercise).
        def _dbl_repl(m: re.Match) -> str:
            if check_tabular and _line_has_tabular_gap(text, m.start(), m.end()):
                return m.group(0)
            return _format_unwrapped(text, m)

        text = DOUBLE_HYPHEN_WRAP_RE.sub(_dbl_repl, text)

        # 2. Unwrap attested single-hyphen wraps when not attested as a hyphenated compound.
        def _sgl_repl(m: re.Match) -> str:
            if check_tabular and _line_has_tabular_gap(text, m.start(), m.end()):
                return m.group(0)
            prefix, _, suffix, _, _ = m.groups()
            joined_low = (prefix + suffix).lower()
            comp_low = f"{prefix}-{suffix}".lower()
            if comp_low in doc_hyphenated:
                return m.group(0)
            if joined_low not in doc_unhyphenated and joined_low not in aspell_accepted:
                return m.group(0)
            return _format_unwrapped(text, m)

        return SINGLE_HYPHEN_WRAP_RE.sub(_sgl_repl, text)

    cleaned_pages: List[List[str]] = []
    for chunks in page_chunks:
        out_chunks: List[str] = []
        for text, is_prose, check_tabular in chunks:
            if is_prose:
                out_chunks.append(_unwrap_text(text, check_tabular))
            else:
                out_chunks.append(text)
        cleaned_pages.append(out_chunks)
    return cleaned_pages


def extract_pdf_pages_structural(
    pdf_path: Path,
    normalize_fn: Optional[Callable[[str], str]] = None,
) -> Tuple[List[List[Tuple[str, bool, bool]]], List[PageGeometry]]:
    """Extracts per-page band chunks [(text, is_prose, check_tabular_lines), ...] and geometry."""
    layout_pages = extract_layout_pages(pdf_path)
    geoms = analyze_pdf_geometry(pdf_path)

    if len(layout_pages) != len(geoms):
        raise RuntimeError(
            f"Page count mismatch for {pdf_path}: -layout has {len(layout_pages)}, "
            f"-bbox-layout has {len(geoms)}"
        )

    def _norm(s: str) -> str:
        return normalize_fn(s) if normalize_fn is not None else s

    page_chunks: List[List[Tuple[str, bool, bool]]] = []
    for layout_text, geom in zip(layout_pages, geoms):
        if not any(b.is_two_col_prose for b in geom.bands):
            is_prose_1col = _is_non2col_page_prose(geom)
            page_chunks.append([(_norm(layout_text), is_prose_1col, True)])
            continue

        all_segs = [s for b in geom.bands for s in b.segments]
        cws = [
            (wd.xMax - wd.xMin) / len(wd.text)
            for s in all_segs
            for wd in s.words
            if len(wd.text) >= 4
        ]
        char_w = max(2.5, min(8.0, statistics.median(cws))) if cws else 4.5
        page_min_x = min(s.xMin for s in all_segs) if all_segs else 0.0

        chunks: List[Tuple[str, bool, bool]] = []
        for band in geom.bands:
            if band.is_two_col_prose and band.gutter_x is not None:
                gx = band.gutter_x
                left_segs = [s for s in band.segments if s.xMax <= gx + 2.0]
                right_segs = [s for s in band.segments if s.xMin >= gx - 2.0]
                left_txt = _norm(_emit_column_prose(left_segs, char_w))
                right_txt = _norm(_emit_column_prose(right_segs, char_w))
                if left_txt and right_txt:
                    # Keep mid-word column-break hyphenation in a single chunk so de-hyphenation joins it.
                    if left_txt.rstrip().endswith("-") and right_txt.lstrip()[:1].islower():
                        chunks.append((left_txt.rstrip() + "\n" + right_txt.lstrip(), True, False))
                    else:
                        chunks.append((left_txt, True, False))
                        chunks.append((right_txt, True, False))
                elif left_txt:
                    chunks.append((left_txt, True, False))
                elif right_txt:
                    chunks.append((right_txt, True, False))
            else:
                spatial_txt = _norm(_emit_spatial_band(list(band.segments), page_min_x, char_w))
                if spatial_txt:
                    chunks.append((spatial_txt, band.is_prose, not band.is_prose))

        if geom.margin_watermarks:
            wm_text = _norm(
                "\n".join(
                    " ".join(wd.text for wd in seg.words) for seg in geom.margin_watermarks
                )
            )
            if wm_text.strip():
                chunks.append((wm_text, False, False))

        page_chunks.append(chunks)

    return page_chunks, geoms


def extract_pdf_text_auto(
    pdf_path: Path,
    normalize_fn: Callable[[str], str],
    extraction_mode: str = "auto",
) -> str:
    """Extracts full normalized PDF text in 'auto' (geometry-aware) or 'layout_raw' mode."""
    if extraction_mode == "layout_raw":
        raw = run_pdftotext(pdf_path, ["-layout"]).decode("utf-8", errors="replace")
        return normalize_fn(raw)

    page_chunks, _ = extract_pdf_pages_structural(pdf_path, normalize_fn=normalize_fn)
    cleaned_pages = dehyphenate_prose_chunks(page_chunks)

    rendered_pages = []
    for idx, (orig_chunks, new_chunks) in enumerate(zip(page_chunks, cleaned_pages)):
        # Preserve exact -layout output on un-dehyphenated non-2col pages.
        if len(orig_chunks) == 1 and orig_chunks[0][0] == new_chunks[0]:
            rendered_pages.append(new_chunks[0])
        else:
            rendered_pages.append("\n\n".join(new_chunks))

    if not rendered_pages:
        return ""
    return normalize_fn("\x0c".join(rendered_pages) + "\x0c")
