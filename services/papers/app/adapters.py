"""Per-source adapters and the generic fallback (r22).

An adapter decides, for one official site, which pages to follow and which PDF links look like question papers or
answer keys. The generic adapter works for any site: it follows links whose address or text mentions papers, keys or
previous years, and keeps PDFs whose name or row says paper, key or marking scheme. A specific adapter only overrides
what a site does differently. Every PDF link becomes a Candidate with a confidence score from simple signals (paper or
key words, a year, a known exam, a language); a candidate below MIN_CONFIDENCE is logged and not downloaded.

Adapters with their own behaviour: tnpsc (keeps every PDF of the previous-questions and answer-key pages, skips
departmental material), ssc, ibps (exam read from the row), cbse-academic (previous papers and marking schemes by subject).
Every other registry source uses the generic adapter; see the table in README.md.
"""

from __future__ import annotations

import re
from collections.abc import Callable
from dataclasses import dataclass
from urllib.parse import parse_qs, urljoin, urlparse

import requests
from bs4 import BeautifulSoup

from .crawler import SKIP_PATHS, PaperLink, PoliteSession, _clean, _row_text, describe
from .registry import Source

MIN_CONFIDENCE = 0.5
PAPER_WORDS = re.compile(r"question|paper|answer|key|\bqp\b|marking|scheme|previous|pyq|sample|solution|memorandum", re.I)
PAGE_WORDS = re.compile(r"question|answer|key|qpaper|previous|paper|archive|marking|scheme|download", re.I)
KEY_OR_PAPER = re.compile(r"question|paper|answer|key|\bqp\b|marking|scheme|memorandum", re.I)


@dataclass
class Candidate:
    url: str
    page: str
    text: str
    source: str
    exam: str
    kind: str
    year: int | None
    language: str | None
    title: str
    confidence: float
    # Where the bytes are read from when it is not `url` itself (an Internet Archive copy of an official file).
    fetch_url: str | None = None
    # The archive's own SHA-1 of that copy (base32, from the CDX index): the download must match it byte for byte.
    fetch_sha1: str | None = None

    def as_row(self) -> dict:
        return {"url": self.url, "source": self.source, "page": self.page, "text": self.text[:400], "title": self.title,
                "exam": self.exam, "kind": self.kind, "year": self.year, "language": self.language, "confidence": self.confidence,
                "fetchUrl": self.fetch_url, "fetchSha1": self.fetch_sha1}


class GenericAdapter:
    name = "generic"

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        if SKIP_PATHS.search(path):
            return False
        return bool(KEY_OR_PAPER.search(f"{path} {label}"))

    def follow_page(self, src: Source, path: str, label: str) -> bool:
        is_page = path.endswith((".html", ".htm", ".aspx", ".php", ".jsp")) or "." not in path.rsplit("/", 1)[-1]
        return is_page and bool(PAGE_WORDS.search(f"{path} {label}"))

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        d = describe(link)
        text = f"{link.url} {link.text}"
        score = 0.2  # an official host served a PDF
        if PAPER_WORDS.search(text):
            score += 0.3
        if d["year"]:
            score += 0.2
        if not d["exam"].endswith("-other"):
            score += 0.2
        if d["language"]:
            score += 0.1
        return Candidate(link.url, link.page, link.text, src.name, d["exam"], d["kind"], d["year"], d["language"], d["title"], round(min(score, 1.0), 2))


class TnpscAdapter(GenericAdapter):
    name = "tnpsc"

    # Despite its name, /static_pdf/dptpreviousyearquestion/ holds the recruitment papers of the previous-questions page
    # (Group I, CSSE, APP, ...; checked on the live page 2026-12-01), so TNPSC keeps it; departmental tests live elsewhere.
    SKIP = re.compile(r"/static_pdf/(document|departmental|halfyearly|governmentusers|mvi_[^/]*)/|/deptl/", re.I)

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        return not self.SKIP.search(path)  # the listing pages are the previous-paper and answer-key pages

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        c = super().classify(src, link)
        c.confidence = max(c.confidence, 0.6)
        return c


class CbseAdapter(GenericAdapter):
    name = "cbse-academic"

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        return bool(re.search(r"question|paper|marking|scheme|sqp|\bmsc?\b|sample|previous", f"{path} {label}", re.I)) and not SKIP_PATHS.search(path)


def _with(c: Candidate, exam: str | None = None, kind: str | None = None, floor: float = 0.6) -> Candidate:
    if exam:
        c.exam = exam
    if kind:
        c.kind = kind
    c.confidence = max(c.confidence, floor)
    return c


# Priority adapters (r23). Each was written against the live site on 2026-12-01; recorded excerpts are in
# tests/fixtures. Kinds beyond the generic three: suggested_answer (official answers to a descriptive paper),
# mtp (mock test paper) and rtp (revision test paper), all published by the exam body itself.
_ICAI_LEVEL = ((r"foundation|\bfnd\b", "ca-foundation"), (r"intermediate|\binter\b|\bipcc\b", "ca-inter"), (r"\bfinal\b", "ca-final"))
_ICAI_KIND = ((r"sugg|suggested answer", "suggested_answer"), (r"\bmtp\b|mock test|_mtp_", "mtp"), (r"\brtp\b|revision test|_rtp_", "rtp"))


class IcaiAdapter(GenericAdapter):
    """icai.org posts (question papers, suggested answers) and the BoS knowledge portal; PDFs live on resource.cdn.icai.org."""

    name = "icai"

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        return not SKIP_PATHS.search(path) and not re.search(r"schedule|announcement|brochure|notification", f"{path} {label}")

    def follow_page(self, src: Source, path: str, label: str) -> bool:
        return bool(re.search(r"sugg|question.?paper|\bmtp\b|\brtp\b|mock.?test|revision.?test|education_content", f"{path} {label}"))

    def table_links(self, soup, page: str, src: Source) -> list[PaperLink] | None:
        """BoS list pages (education_content_rtp_list.php?c=Final&content_year=May, 2026 and the MTP and
        question-paper lists) are server-rendered tables "Paper | Details". There is no JSON endpoint behind them: the
        course and term filters on the BoS site are ordinary links with query strings (checked on 2026-12-01 by reading
        the page and its three scripts, none of which loads data). The paper name sits in the first cell, so it is
        carried into the link text with the course, term and list kind. Other pages return None: plain anchors."""
        if "boslive.icai.org" not in page or "_list.php" not in page:
            return None
        q = parse_qs(urlparse(page).query)
        course = (q.get("c") or [""])[0]
        term = (q.get("content_year") or [""])[0]
        listing = "rtp" if "_rtp_" in page else "mtp" if "_mtp_" in page else ""
        out: list[PaperLink] = []
        for tr in soup.find_all("tr"):
            a = tr.find("a", href=lambda h: bool(h) and h.lower().split("?")[0].endswith(".pdf"))
            if a is None:
                continue
            cells = [_clean(td.get_text(" ")) for td in tr.find_all("td")]
            name = cells[0] if cells else ""
            text = _clean(f"{course} {listing.upper()} {term} {name}")
            out.append(PaperLink(url=urljoin(page, a["href"].strip()), page=page, text=text[:400], source=src.name))
        return out

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        c = super().classify(src, link)
        ctx = f"{link.page} {link.text} {link.url}".lower()
        exam = next((code for rx, code in _ICAI_LEVEL if re.search(rx, ctx)), "ca-other")  # no level in the row (term compilations): Ops assigns it
        kind = next((k for rx, k in _ICAI_KIND if re.search(rx, ctx)), "question_paper")
        if "hindi" in ctx:
            c.language = "hi"
        return _with(c, exam, kind)


class IcsiAdapter(GenericAdapter):
    """icsi.edu is a single-page app; its own front end reads /api/question-papers/ (sessions) and
    /api/question-papers/<slug>/ (papers of one session). We read the same JSON, politely, instead of HTML."""

    name = "icsi"
    LIST = "https://www.icsi.edu/api/question-papers/"

    def candidates_from_session(self, src: Source, page: str, data: dict) -> list[Candidate]:
        out: list[Candidate] = []
        for card in data.get("cards") or []:
            prog = str(card.get("programme") or "")
            if re.search(r"cseet|entrance", prog, re.I):
                exam = "cs-foundation"  # CSEET: the catalogue code is cs-foundation
            elif re.search(r"professional", prog, re.I):
                exam = "cs-professional"
            else:
                exam = "cs-executive"
            for band in card.get("bands") or []:
                for p in band.get("papers") or []:
                    url = str(p.get("url") or "")
                    if not url.lower().endswith(".pdf"):
                        continue
                    title = f"CS {prog} {p.get('title', '')} ({data.get('label', '')})".strip()
                    kind = "suggested_answer" if re.search(r"suggested|answer", str(p.get("title")), re.I) else "question_paper"
                    lang = str(p.get("language") or "").lower()[:2] or None
                    out.append(Candidate(url, page, title, src.name, exam, kind, data.get("year"), lang, title[:200], 0.9))
        return out

    def api_discover(self, session, src: Source, log: Callable[[str], None], budget: int) -> tuple[list[Candidate], int]:
        if not session.allowed(self.LIST):
            return [], 0
        r = session.get(self.LIST)
        read = 1
        if not r.ok:
            log(f"icsi: session list HTTP {r.status_code}")
            return [], read
        sessions = r.json()
        found: list[Candidate] = []
        for s in sessions if isinstance(sessions, list) else []:
            if read >= budget:
                break
            url = f"{self.LIST}{s.get('slug')}/"
            if not session.allowed(url):
                continue
            rr = session.get(url)
            read += 1
            if rr.ok:
                found.extend(self.candidates_from_session(src, url, rr.json()))
        return found, read


class CtetAdapter(GenericAdapter):
    """ctet.nic.in (WordPress on S3WaaS): final answer keys and archives; PDFs are on cdnbbsr.s3waas.gov.in."""

    name = "ctet"

    def follow_page(self, src: Source, path: str, label: str) -> bool:
        return bool(re.search(r"answer-key|archive|previous|question", path))

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        c = super().classify(src, link)
        t = link.text.lower()
        if not re.search(r"key|answer", t):
            kind = "question_paper"
        elif "final" in t or "final" in link.page.lower():
            kind = "final_key"
        else:
            kind = "answer_key"
        return _with(c, "ctet", kind)


_TRB_EXAM = (
    # "Child development and pedagogy" is a TET paper section; a notification with it is TN TET (01/2022 on 2026-12-02).
    (r"tn\s*tet|teachers?\s+eligibility|\btet\b|child\s+development\s+and\s+pedagogy", "tn-tet"),
    (r"post\s*graduate|\bpg\b|p\.g\.", "tn-trb-pg"),
    (r"polytechnic|lecturer", "tn-trb-poly"),
    (r"graduate\s+assistant|b\.?t\.?\s*assistant|\bbt\b", "tn-trb-bt"),
)
_TRB_SKIP = re.compile(r"result|provisional|selected|press news|^\s*test\s*$", re.I)


class TrbAdapter(GenericAdapter):
    """trb.tn.gov.in answer-key table. Rows rarely repeat the post name, so the exam is carried across the rows of one
    notification number: if any row of notification 03/2017 says TNTET, all its rows are TN TET. Results and selection
    lists are skipped. A notification with no exam words stays trb-tn-other for Ops to assign in Desk."""

    name = "trb-tn"

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        return not SKIP_PATHS.search(path) and "rti" not in path

    def follow_page(self, src: Source, path: str, label: str) -> bool:
        return path.endswith(("answer-keys.php", "tntet.php", "model-paper.php"))

    def table_links(self, soup, page: str, src: Source) -> list[PaperLink]:
        rows: list[tuple[str, str, PaperLink]] = []
        for tr in soup.find_all("tr"):
            a = tr.find("a", href=lambda h: bool(h) and h.lower().split("?")[0].endswith(".pdf"))
            if a is None:
                continue
            cells = [_clean(td.get_text(" ")) for td in tr.find_all("td")]
            notif = re.sub(r"\s+", "", cells[1]) if len(cells) > 1 else ""
            row = " ".join(cells[2:-1]) if len(cells) > 3 else " ".join(cells)
            if _TRB_SKIP.search(row) or not re.search(r"\d", notif):
                continue
            url = urljoin(page, a["href"].strip())
            rows.append((notif, row, PaperLink(url=url, page=page, text=f"{notif} {row}"[:400], source=src.name)))
        exam_of: dict[str, str] = {}
        for notif, row, _ in rows:
            hit = next((code for rx, code in _TRB_EXAM if re.search(rx, row, re.I)), None)
            if hit and notif not in exam_of:
                exam_of[notif] = hit
        out = []
        for notif, _, link in rows:
            link.text = f"[{exam_of.get(notif, 'trb-tn-other')}] {link.text}"
            out.append(link)
        return out

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        c = super().classify(src, link)
        m = re.match(r"\[([a-z0-9-]+)\]", link.text)
        t = link.text.lower()
        # These tables hold keys, and also lists of candidates' roll numbers and marks. Only a row that says so, or the model
        # paper page, is a question paper: papers publish by themselves, and a marks list must never reach learners.
        is_paper = "model-paper" in link.page.lower() or ("question" in t and "key" not in t)
        kind = "question_paper" if is_paper else "final_key" if "final" in t else "answer_key"
        return _with(c, m.group(1) if m else "trb-tn-other", kind)


class UpscAdapter(GenericAdapter):
    """upsc.gov.in previous papers and answer keys. On 2026-12-01 the site answered 403 to robots.txt and to every page
    for a plain crawler, so PoliteSession stays out. The adapter is ready for the day it answers."""

    name = "upsc"

    def follow_page(self, src: Source, path: str, label: str) -> bool:
        return bool(re.search(r"previous-question-papers|answer-keys", path))

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        c = super().classify(src, link)
        t = f"{link.text} {link.url}".lower()
        exam = c.exam  # CSAT (Prelims paper II) is filed under upsc-cse (founder, 2026-12-02); its title keeps "CSAT"
        kind = "final_key" if "key" in t else "question_paper"
        return _with(c, exam, kind, floor=0.5)


class IcmaiAdapter(GenericAdapter):
    """icmai.in question-paper lists (ClntQuestionPaperList?menuId=1..6, checked live 2026-12-02). Each row is
    "Paper-N <name>" linking a PDF on cdn.icmai.in under /upload/students/QuestionPaper/<term>/. Papers 1-4 are
    Foundation, 5-12 Intermediate, 13-20 Final; all file under the cma track with the level in the title. CAT
    (Certificate in Accounting Technicians) papers on the same site are skipped: they are not the CMA course."""

    name = "icmai"

    def accept_pdf(self, src: Source, path: str, label: str) -> bool:
        return "/upload/students/questionpaper/" in path.lower()

    def follow_page(self, src: Source, path: str, label: str) -> bool:
        return "clntquestionpaperlist" in path.lower()

    def classify(self, src: Source, link: PaperLink) -> Candidate:
        c = super().classify(src, link)
        m = re.search(r"paper[\s-]*(\d{1,2})", link.text, re.I)
        n = int(m.group(1)) if m else 0
        level = "Foundation" if 1 <= n <= 4 else "Intermediate" if 5 <= n <= 12 else "Final" if n >= 13 else ""
        term = re.search(r"(june|jun|dec|december)[_\s-]*(20\d\d|\d\d)\b", link.url, re.I)
        if term and c.year is None:
            y = term.group(2)
            c.year = int(y) if len(y) == 4 else 2000 + int(y)
        exam = {"Foundation": "cma-foundation", "Intermediate": "cma-inter", "Final": "cma-final"}.get(level, "cma-other")
        if level:
            name = re.split(r"(?<=\S)\s+(?=paper[\s-]*\d)", link.text.strip(), maxsplit=1, flags=re.I)[0]  # row text repeats the name
            c.title = f"CMA {level} {name}"[:200]
        return _with(c, exam, "question_paper")


class RpscAdapter(GenericAdapter):
    """rpsc.rajasthan.gov.in viewcommon?Slice=QP (question papers) and Slice=AK (answer keys), checked live 2026-12-02.
    Rows are <div class="release-row"> with the title in .release-title, the exam and year in .release-meta and an
    icon-only download link, so the row text is read from the divs, not the anchor. Exam rules then keep RAS papers;
    other posts fall to rpsc-other."""

    name = "rpsc"

    def follow_page(self, src: Source, path: str, label: str) -> bool:
        return False  # the two seed pages list everything

    def table_links(self, soup, page: str, src: Source) -> list[PaperLink] | None:
        out: list[PaperLink] = []
        key_page = "slice=ak" in page.lower()
        for row in soup.select("div.release-row"):
            a = row.find("a", href=lambda h: bool(h) and h.lower().split("?")[0].endswith(".pdf"))
            if a is None:
                continue
            title = _clean(" ".join(d.get_text(" ") for d in row.select(".release-title, .release-meta")))
            text = f"{title} {'answer key' if key_page and 'key' not in title.lower() else ''}".strip()
            out.append(PaperLink(url=urljoin(page, a["href"].strip()), page=page, text=text[:400], source=src.name))
        return out


_UPSC_SKIP = re.compile(
    r"noti|result|rslt|cut.?off|marks|admit|e-?ac|ecard|corrigendum|fee|ticker|press|schedule|time.?table|interview|reco|"
    r"centre|center|advt|notice|withheld|roll|instruction|syllabus|faq|dsp|tentative.?date", re.I)
_UPSC_EXAM = (
    # Letters must not touch the code ("EconomicsPaper" holds "csP"); digits, _ - % and space may.
    (re.compile(r"(?<![a-z])(cs[-_ ]?[pm]|csat)(?![a-z])|civil.?serv", re.I), "upsc-cse"),
    (re.compile(r"(?<![a-z])nda(?![a-z])", re.I), "nda"),
    (re.compile(r"(?<![a-z])cdse?(?![a-z])", re.I), "cds"),
)
_UPSC_KEY = re.compile(r"a(ns)?[-_ ]?key|answer[-_ ]?key|ans[-_]?key", re.I)
_UPSC_PAPER = re.compile(r"\bqp\b|qp[-_]|paper|question|\bgs\b|gs[-_]|csat|gat|math|english|gen.?knw|gk", re.I)


class WaybackAdapter(GenericAdapter):
    """Official files of a body that refuses crawlers, read from the Internet Archive's copies of its own site.

    upsc.gov.in answers 403 to robots.txt and to pages, so it is never contacted. Its files were archived by the
    Wayback Machine at their official addresses; the seed is a CDX query (one request lists every archived PDF under
    /sites/default/files/), and each file is fetched raw from web.archive.org/web/<timestamp>id_/<official url>.
    The candidate keeps the OFFICIAL url (that is what learners and Desk see as the source), and `fetch_url` records
    the archive copy it was read from. web.archive.org has no robots.txt (404 on 2026-12-02), which RFC 9309 reads as
    no restrictions; requests still go one per 1.2 seconds with the crawler's own name. Only question papers and
    official answer keys of CSE, NDA and CDS are kept; notices, results and other exams are skipped."""

    name = "wayback"
    api_owns_seeds = True

    def api_discover(self, session, src: Source, log, budget: int) -> tuple[list[Candidate], int]:
        out: list[Candidate] = []
        read = 0
        for seed in src.seeds[:budget]:
            if not session.allowed(seed):
                continue
            r = session.get(seed, timeout=180)
            read += 1
            if r.ok:
                out.extend(self.candidates_from_cdx(src, r.text))
            else:
                log(f"wayback: CDX HTTP {r.status_code}")
        return out, read

    def candidates_from_cdx(self, src: Source, text: str) -> list[Candidate]:
        best: dict[str, tuple[str, str, str | None]] = {}
        for line in text.splitlines():
            parts = line.split()
            if len(parts) < 2 or not parts[0].lower().split("?")[0].endswith(".pdf"):
                continue
            original, stamp = parts[0], parts[1]
            digest = parts[3] if len(parts) > 3 and re.fullmatch(r"[A-Z2-7]{32}", parts[3]) else None
            name = urlparse(original).path.rsplit("/", 1)[-1]
            official = f"https://upsc.gov.in/sites/default/files/{name}"
            if official not in best or stamp > best[official][1]:
                best[official] = (original, stamp, digest)
        out: list[Candidate] = []
        for official, (original, stamp, digest) in sorted(best.items()):
            name = official.rsplit("/", 1)[-1]
            label = re.sub(r"[_]+", " ", name[:-4])
            if _UPSC_SKIP.search(name):
                continue
            plain = re.sub(r"(?i)prov|ans|key|qp", " ", name)  # "AnsKeyCSP-19" -> "   CSP-19"
            exam = next((code for rx, code in _UPSC_EXAM if rx.search(plain)), None)
            is_key = bool(_UPSC_KEY.search(name))
            if exam is None or not (is_key or _UPSC_PAPER.search(name)):
                continue
            link = PaperLink(url=official, page=src.seeds[0], text=f"UPSC {label}", source=src.name)
            c = self.classify(src, link)
            kind = ("answer_key" if re.search(r"prov|tentative", name, re.I) else "final_key") if is_key else "question_paper"
            c.exam, c.kind = exam, kind
            if c.year is None:
                y = re.search(r"(?<![0-9])(1\d|2\d)(?![0-9])", re.sub(r"\d{6,}", "", label))
                c.year = 2000 + int(y.group(1)) if y else None
            c.fetch_url = f"https://web.archive.org/web/{stamp}id_/{original}"
            c.fetch_sha1 = digest
            c.confidence = max(c.confidence, 0.6)
            out.append(c)
        return out


class SscAdapter(GenericAdapter):
    """ssc.gov.in is a JavaScript app; its lists come from the site's own JSON API (checked 2026-12-02 by watching the
    page's requests): /api/general-website/portal/records?contentType=answer-key | model-questions. Each record
    carries its PDFs as attachments served under /api/attachment/<path>. No browser is needed. robots.txt: none (404).
    Answer-key records are SSC's tentative-key notices; exams are read from the headline (CGL, CHSL, MTS, GD)."""

    name = "ssc"
    api_owns_seeds = True
    ATTRS = "id,headline,examId,examYear,contentType,startDate,endDate,language,createdAt"
    BASE = "https://ssc.gov.in/api/general-website/portal/records"

    def list_url(self, content_type: str, page: int) -> str:
        return (f"{self.BASE}?page={page}&limit=50&contentType={content_type}&key=createdAt&order=DESC"
                f"&isAttachment=true&attributes={self.ATTRS}&language=english")

    def api_discover(self, session, src: Source, log, budget: int) -> tuple[list[Candidate], int]:
        out: list[Candidate] = []
        read = 0
        for ct in ("answer-key", "model-questions"):
            for page in range(1, 101):
                if read >= budget:
                    return out, read
                url = self.list_url(ct, page)
                if not session.allowed(url):
                    return out, read
                r = session.get(url)
                read += 1
                data = r.json() if r.ok else {}
                found = self.candidates_from_records(src, url, data)
                out.extend(found)
                if not data.get("data"):  # the API pages by 10 whatever limit is asked; an empty page is the end
                    break
        return out, read

    def candidates_from_records(self, src: Source, page: str, data: dict) -> list[Candidate]:
        out: list[Candidate] = []
        for rec in data.get("data") or []:
            head = str(rec.get("headline") or "")
            for att in rec.get("attachments") or []:
                path = str(att.get("path") or "").replace("\\", "/")
                if not path.lower().endswith(".pdf"):
                    continue
                url = f"https://ssc.gov.in/api/attachment/{path.lstrip('/')}"
                text = f"{head} {att.get('fileName') or ''} {rec.get('examYear') or ''}"
                c = self.classify(src, PaperLink(url=url, page=page, text=text, source=src.name))
                if rec.get("contentType") == "model-questions":
                    c.kind = "question_paper"
                elif c.kind == "question_paper":
                    c.kind = "answer_key"
                if c.year is None and str(rec.get("examYear") or "").isdigit():
                    c.year = int(rec["examYear"])
                out.append(_with(c, floor=0.6))
        return out


ADAPTERS: dict[str, GenericAdapter] = {
    "generic": GenericAdapter(),
    "tnpsc": TnpscAdapter(),
    "ssc": SscAdapter(),
    "ibps": GenericAdapter(),
    "cbse-academic": CbseAdapter(),
    "icai": IcaiAdapter(),
    "icsi": IcsiAdapter(),
    "icmai": IcmaiAdapter(),
    "rpsc": RpscAdapter(),
    "wayback": WaybackAdapter(),
    "ctet": CtetAdapter(),
    "trb-tn": TrbAdapter(),
    "upsc": UpscAdapter(),
}


def adapter_for(src: Source) -> GenericAdapter:
    return ADAPTERS.get(src.name) or ADAPTERS.get(src.adapter) or ADAPTERS["generic"]


def extract_links(html: str, page: str, src: Source, adapter: GenericAdapter) -> tuple[list[PaperLink], list[str]]:
    """(PDF links worth keeping, pages worth following) from one HTML page of an official site."""
    soup = BeautifulSoup(html, "html.parser")
    pdfs: list[PaperLink] = []
    pages: list[str] = []
    table = getattr(adapter, "table_links", None)
    rows = table(soup, page, src) if table is not None else None
    if rows is not None:
        pdfs = [l for l in rows if urlparse(l.url).netloc.lower() in src.hosts]
    for a in soup.find_all("a", href=True):
        href = urljoin(page, a["href"].strip()).split("#")[0]
        if urlparse(href).netloc.lower() not in src.hosts:
            continue
        path = urlparse(href).path.lower()
        label = _clean(a.get_text(" ")).lower()
        if path.endswith(".pdf"):
            if rows is None and adapter.accept_pdf(src, path, label):
                pdfs.append(PaperLink(url=href, page=page, text=_row_text(a), source=src.name))
        elif adapter.follow_page(src, path, label):
            pages.append(href)
    return pdfs, pages


@dataclass
class Discovery:
    candidates: list[Candidate]
    pages: int
    status: str  # ok | skipped_by_robots | failed
    queue: list[str]  # pages still to read: pass back in to continue
    seen: list[str]


def discover_source(
    session: PoliteSession,
    src: Source,
    log: Callable[[str], None],
    event: Callable[[str, str | None, str | None], None] | None = None,
    max_pages: int | None = None,
    queue: list[str] | None = None,
    seen: list[str] | None = None,
) -> Discovery:
    """Walk one source breadth-first from its seeds, at most `max_pages` pages per call.

    Pass the returned `queue` and `seen` back in to continue where the last call stopped (the crawl job does this so no
    single job runs long). Status is ok, skipped_by_robots (robots.txt refused us or the site blocks bots) or failed
    (nothing could be read).
    """
    adapter = adapter_for(src)
    budget = max_pages if max_pages else src.max_pages
    todo = list(queue) if queue else list(src.seeds)
    visited: set[str] = set(seen or [])
    found: dict[str, Candidate] = {}
    reached = False
    read = 0

    def note(kind: str, url: str | None, detail: str | None = None) -> None:
        if event:
            event(kind, url, detail)

    if not any(session.allowed(s) for s in src.seeds):
        log(f"{src.name}: robots.txt refuses us or the site blocks automated access; skipped")
        for s in src.seeds:
            note("robots_skip", s, ",".join(f"{h}={v}" for h, v in session.robots_status.items()))
        return Discovery([], 0, "skipped_by_robots", [], list(visited))
    api = getattr(adapter, "api_discover", None)
    if getattr(adapter, "api_owns_seeds", False):
        visited.update(src.seeds)  # the API call reads the seeds; never fetch them again as pages
    if api is not None and not queue:
        try:
            cands, n = api(session, src, log, budget)
        except (requests.RequestException, ValueError) as e:
            log(f"{src.name}: API read failed ({e.__class__.__name__})")
            note("fetch_failed", src.seeds[0], e.__class__.__name__)
            cands, n = [], 0
        for c in cands:
            found.setdefault(c.url, c)
        read += n
        reached = reached or bool(cands)
    while todo and read < budget:
        page = todo.pop(0)
        if page in visited or not session.allowed(page):
            continue
        visited.add(page)
        read += 1
        try:
            r = session.get(page)
        except requests.RequestException as e:
            log(f"page failed: {page} ({e.__class__.__name__})")
            note("fetch_failed", page, e.__class__.__name__)
            continue
        if not r.ok:
            note("fetch_failed", page, f"HTTP {r.status_code}")
            continue
        reached = True
        if "html" not in r.headers.get("content-type", "html"):
            continue
        pdfs, pages = extract_links(r.text, page, src, adapter)
        for link in pdfs:
            if link.url not in found:
                c = adapter.classify(src, link)
                if c.confidence >= MIN_CONFIDENCE:
                    found[link.url] = c
                else:
                    note("low_confidence", link.url, f"{c.confidence}")
        todo.extend(p for p in pages if p not in visited and p not in todo)
    for host, status in session.robots_status.items():
        if host in src.hosts and not status.startswith(("allowed", "no_robots")):
            note("blocked_host", host, status)
    for url in session.robots_skipped:
        if urlparse(url).netloc.lower() in src.hosts:
            note("robots_skip", url, None)
    session.robots_skipped.clear()
    return Discovery(list(found.values()), read, "ok" if reached or queue else "failed", todo, sorted(visited))
