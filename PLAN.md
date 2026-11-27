# Plan: first draft of the EASE 2027 paper

Working directory: `easePaper/paper/`. This plan supersedes the section structure in
`EASE2027_Drafting_Package/` (19 lessons, 9 sections), which predates the 12-lesson A/B restructure,
the terminology decision and the RQ/contribution set. Where the two disagree, the extended abstract
and `/memories/repo/ease-paper-writing.md` win.

## 1. Fixed decisions carried into the draft

- **Title:** Lessons Learned from Experiments with an LLM as the Subject of Study.
- **Terminology:**
  - "Subject of study" means what the experiment measures. It is not Baltes et al.'s *LLMs as Subjects*.
  - In their taxonomy the work is *Benchmarking LLMs*, and the lessons extend to *LLMs for Tools*.
  - Never write "LLM subject" or "stochastic subject".
- **Research statement, then RQ1–RQ4, then C1–C4,** with backward signposting in every section:
  - RQ1: problems that arise or worsen when the subject of study is an LLM.
  - RQ2: how much each problem distorted our data and conclusions.
  - RQ3: guidance coverage in Baltes et al. and Sallou et al.
  - RQ4: how often published studies document the practices.
  - C1: twelve typed lessons by study stage.
  - C2: graded evidence of each problem's effect.
  - C3: the mapping of lessons to guidance.
  - C4: the sample-based documentation estimate.
- **Twelve lessons, typed A/B.** Expand 8 in full: L1, L2, L3, L7, L8, L9, L10, L11. Cover L4, L5, L6 and L12 in the catalogue table plus one short paragraph each.
- **Guidance coding** (`p3_10`, L6/Sallou now partial):
  - explicit: L4, L5, L6, L9;
  - partial: L1, L2, L3, L7, L8, L12;
  - none: L10, L11.
- **Documentation in the 30 papers:**
  - 5 of the 7 lessons with a direct checklist item are documented by fewer than 20% of papers;
  - execution-related practices: 14/150 cells (9.3%);
  - methods-hygiene practices: 100/180 cells (55.6%).
- **Novelty is scoped.** We claim:
  - the gap in SE guidance;
  - the gap in documentation;
  - the operational detail of how each problem appears in an LLM experiment.

  We do not claim to be first to observe any problem. L10 is established in principle (Arcuri & Briand).
- **Never mention:**
  - Manus, Copilot as an analyst, or the cross-check;
  - the § symbol;
  - em dashes (as in the ICSA paper).
- **Baltes & Treude 2026** is cited only if it has been formally published by submission time.
- **AI statement (agreed 27 Nov):**
  > "Generative AI tools assisted with language editing, literature search and analysis code; the authors reviewed and verified all content. An LLM was also used as a research instrument (Section 3.4)."

  It names no vendors and does not mention the cross-check.
- **Companion study (agreed 27 Nov):** cited as "Anonymous (2027), under review". An anonymised copy is
  offered to the chairs through EasyChair.
- **Figure 1 (agreed 27 Nov):** keep the measurement-chain figure for now. If space runs short it goes first.

## 2. EASE 2027 compliance

| Requirement | How the draft meets it |
|---|---|
| ACM template | `\documentclass[sigconf,review,anonymous]{acmart}`, the same acmart that already builds the extended abstract. CCS concepts and keywords included. |
| Length | 10 pages, including figures, tables and the end statements; up to 2 extra pages for references only. A build script reports the page on which the references start. |
| Double-anonymous review | `\anon{submitted}{camera-ready}` macro as in the ICSA paper. Authors are hidden by the `anonymous` option. The companion study is cited in the third person as an anonymised entry. The Zenodo link is the anonymised DOI 10.5281/zenodo.24572634 only. Checks: the PDF metadata, and a scripted scan for names, Lero, Limerick, GitHub user names, product and company names, and the full-archive DOI 24572636. |
| Data availability | A section after the conclusion: the anonymised archive (data, harness, analysis scripts, the 30 paper IDs, the eligibility record, judge outputs). It states what is redacted and why. |
| Use of generative AI | A section, as ACM's authorship policy requires, using the agreed wording in section 1. The LLM judge is also described in the method. |
| Acknowledgements | `\anon{}{...}`: empty for review; funding and grant text for camera-ready. |
| Official call | Re-check the submission section of the call in a browser before the final build. The page fetch did not return that section. The drafting package records `sigconf,review,anonymous` and 10+2 pages, verified 26 Nov 2026. |

## 3. Paper structure and page budget (10.0 pages)

| # | Section | Pages | RQ / C | Content |
|---|---|---:|---|---|
| | Abstract | 0.25 | | About 200 words; written last |
| 1 | Introduction | 1.00 | all | Problem, research statement, RQ1–4, C1–C4, roadmap. **Table 1:** terminology, the extended-abstract table expanded with columns for what is measured and the main validity question. |
| 2 | Background and related work | 1.25 | RQ3 context | Baltes et al. taxonomy and guidelines; Sallou et al. threats; reproducibility studies (Angermeir et al. and others); LLM-evaluation methodology from outside SE; experience-based methods papers (Carver et al.). Positioning paragraph with the scoped novelty. Follows `RELATED_WORK_OUTLINE.md` cut to 1.25 pages. |
| 3 | Study and method | 1.25 | method for RQ1–4 | **3.1 The source study:** context only; companion paper cited anonymously; no model rankings. **3.2 From field notes to lessons:** 30 notes → audit → evidence grades (measured, bounded, provenance) → A/B inclusion rule → 12 lessons. **3.3 Guidance coding:** RQ3 codes and their definitions. **3.4 Documentation check:** RQ4 funnel 109 → 48 main track → 41 with experiments → 30 eligible (14 benchmark LLMs, 16 evaluate LLM-based tools); 13-item checklist; LLM judge calibrated on 10 human-coded papers (κ 0.70). |
| 4 | Twelve lessons | 4.00 | RQ1, RQ2 → C1, C2 | **Table 2:** catalogue with L#, A/B, stage, rule, evidence grade, guidance code and documented n/30. **Figure 1:** the measurement chain, from stimulus through adapter, API, model, response, harness, storage and repair to analysis, with each lesson placed where it breaks the chain. Three subsections by decision. Each full lesson follows a fixed pattern: *what happened → why an LLM makes it a problem → rule → graded evidence → what it means for researchers*. The last element is required. |
| 5 | What guidance advises and studies document | 1.00 | RQ3, RQ4 → C3, C4 | **Table 3:** lesson × Baltes × Sallou × checklist count. The "report, but do not check" pattern. The execution-versus-methods-hygiene gap. Two or three short examples of good reporting from the corpus. |
| 6 | Discussion | 1.25 | synthesis | Cross-cutting insights; see section 4 of this plan. |
| 7 | Threats to validity | 0.70 | | Single study as the origin; retrospective audit; a single coder for the guidance; LLM judge and dependent calibration; documentation is not practice; one venue and year; terminology scope. |
| 8 | Conclusion | 0.30 | C1–C4 | One-sentence rule; what to do in the next experiment. |
| | Data availability, use of AI, acknowledgements | 0.25 | | See section 2 above |
| | **Total** | **10.00** | | References are extra (up to 2 pages) |

## 4. Interpretation first: the insights the paper is built around

Following the research group's advice, the statistics are evidence, not the story. Each insight is a
claim that one researcher can tell another. Each cites the numbers that support it and states how strong that
evidence is (its grade). Every number has to pass the "so what" test. Candidate insights, to be checked against the data while drafting:

1. **The harness is part of the instrument.** Adapters, tool schemas, parsers and repair scripts implement
   both the treatment and the measurement (L1, L2, L3, L11).
   - 12,400 runs received the tool result as a user message.
   - In 4,035 of 4,146 substitutions the model submitted the identifier it had decoded from the token.
   - 264 runs were re-rolled.
   - Implication: describing the model and the prompt does not describe the experiment.
2. **The failures that destroy evidence also hide themselves.**
   - 27 of 37 incidents were silent.
   - Refusals in the tool arms cannot be observed.
   - Stop reasons and served model versions were never stored.
   - Implication: the most LLM-specific lessons (L8, L9) can only carry bounded or provenance evidence. This is a finding, not just a weakness: such problems can only be shown if you record more than you plan to analyse.
3. **The guidance asks researchers to report settings, not to check them.**
   - Six lessons are only partly covered, and in most of them the guidance says "report the setting".
   - A study that follows the guidance can still report a temperature the API never accepted (L7: 6,000 runs).
   - Implication: reporting a setting is not the same as checking that it took effect.
4. **Engineering habits turn into sampling decisions.** With a stochastic model:
   - a retry is a resample (L11);
   - a rerun is a new observation (L10);
   - neither guidance document covers either;
   - the principle is established elsewhere (Arcuri & Briand), so the contribution is showing how it bites in LLM harnesses.
5. **Small changes in rates can flip conclusions.**
   - Re-rolled outcomes would move the best-ranked model to fourth place (bounded).
   - Keeping the wrong duplicate moved one model's failure rate from 0.50% to 0.87%.
   - Implication: judge data problems by their effect on conclusions, not by their share of runs.
6. **Published studies document design but not execution:** 9.3% against 55.6%. Reviewers cannot check
   what is not reported. This links back to insight 3.

Keep the remaining statistics as a source base for Tables 2 and 3 and for the archive, not for the prose. None of the following go in the main text unless they carry an insight:
- model rankings;
- the GMM and ρ analyses;
- bootstrap intervals;
- per-model rates.

## 5. Sources by section

| Need | Source |
|---|---|
| Direction, wording, RQs and contributions | `extendedAbstract/extended_abstract.tex` |
| Decisions and red lines | `/memories/repo/ease-paper-writing.md`; `PAPER_NOTES.md` sections 10–12 (keep the red lines; drop the cross-check rows) |
| Lesson paragraphs (old IDs → new IDs per memory) | `PAPER_NOTES.md` sections 4.4–4.5; `LESSONS.csv`; `EVIDENCE_BANK.csv` |
| RQ2 evidence and grades | `mainAnalysis/copilot/COPILOT_ANALYSIS.md`, `CLAIMS_LEDGER.csv`, `INCIDENT_LEDGER.csv`, `tables/` |
| RQ3 | `groundingOptionDSubExperiment/analysis/copilot/tables/p3_10_lesson_guidance*.csv`; `manusResearch/output_prompt2/GUIDANCE_CODING_CHECK.csv` |
| RQ4 and the funnel | `groundingOptionDSubExperiment/analysis/COMBINED_ANALYSIS.md`; `data/eligibility.csv` |
| Related work and citations | `manusResearch/output_prompt1/` (REFERENCES.bib, RELATED_WORK_OUTLINE, GAPS_AND_NOVELTY, LESSON_EVIDENCE_MATRIX); `output_prompt2/CITABLE_STATEMENTS.md` |
| Reviewer objections | `manusResearch/output_prompt2/CORE_REFERENCES_REVIEW.md`, Task 6. Each objection is answered somewhere in the text. |
| Style reference | `paper/` (ICSA 2027): `\RQ{}`/`\Contrib{}` macros, research statement as a quote, named contributions |

## 6. Files and version control in `easePaper/paper/`

`easePaper/paper/` is its own git repository. It is set up like the ICSA paper and has two remotes:
- `origin`: https://github.com/andylegear/llm-as-subject-ease2027.git (backup and history);
- `overleaf`: https://git.overleaf.com/6b09a985b735b4dbc19fbbb5 (live editor; project 6b09a985b735b4dbc19fbbb5).

Authentication uses git's credential manager; no tokens are stored or printed. The sync script is adapted
from `paper/scripts/sync-overleaf.ps1`: it pulls from both remotes, merges and pushes to both, and refuses
to run with uncommitted changes. Neither repository URL appears anywhere in the paper.

Keep the files compatible with Overleaf: `main.tex` at the root, plain `\input` of sections, and only
packages that are in TeX Live. Commit only source files; build outputs are ignored as in `paper/.gitignore`.

```
main.tex              acmart sigconf,review,anonymous; \anon; macros \RQ \Contrib \Lesson
numbers.tex           one \newcommand per reported number, each with a one-line source comment
sections/00_abstract.tex ... 08_conclusion.tex, 09_statements.tex
tables/terms.tex, lessons.tex, guidance.tex
figures/measurement_chain.tex   (TikZ)
references.bib        only entries cited in the text
build.ps1             pdflatex + bibtex x2; prints the page count and the page where references start
tools/anon_scan.ps1   identifying-string scan over .tex/.bib and the PDF text and metadata
tools/refcheck.ps1    reference checker on the cited entries; DataCite DOIs listed for manual check
scripts/sync-overleaf.ps1   two-remote sync
WORKFLOW.md           sync instructions (as in the ICSA paper)
.gitignore            build outputs
```

`numbers.tex` makes every figure in the prose come from a single place: change it once and it updates everywhere.

## 7. Work order and checkpoints

1. **Repository and skeleton:**
   - `git init` and add both remotes;
   - pull whatever the Overleaf project already contains, so nothing there is overwritten;
   - create the template, macros, `numbers.tex` and empty sections;
   - make sure the build passes;
   - first commit, then sync to both remotes. Check that the project compiles on Overleaf.

   After each later step: commit and sync, so you can review on Overleaf.
2. **Section 4 (Lessons) and Tables 1 and 2.** This is the core of the paper, so it is written first. **Checkpoint A: you review.**
3. **Sections 5 and 3:** RQ3/RQ4 results and the method.
4. **Section 6 (Discussion):** the insights in section 4 of this plan. **Checkpoint B: you review.** This is the section your colleagues' advice is about.
5. **Section 2 (Related work).** Every citation is chosen from the verified Manus base. Known fixes:
   - Ko et al.: year 2015;
   - Falessi et al.: year 2010;
   - the Hershcovich title;
   - Baltes & Treude excluded unless published.
6. **Sections 1, 7, 8, the abstract and the end statements.**
7. **Compliance pass:**
   - page budget;
   - signposting of every RQ and C;
   - no §, em dash, "LLM subject" or Manus mention;
   - anonymity scan, including the PDF metadata.
8. **Reference check:**
   - run `check_references.py` on the final `references.bib`;
   - check DataCite DOIs (arXiv, Zenodo, LIPIcs) by hand;
   - fix every real mismatch.
9. **Archive sync:** rebuild the anonymised and full Zenodo drafts to pick up the L6 recode, and add the
   30 paper IDs if they are not already listed. Do not publish without your explicit go-ahead.
   **Checkpoint C: full draft.**

## 8. Decisions (resolved 27 Nov 2026)

- **Q1 AI statement:** accepted as worded in section 1.
- **Q2 Companion study:** anonymised self-citation, plus a copy for the chairs through EasyChair.
- **Q3 Version control:** GitHub plus Overleaf, as described in section 6.
- **Q4 Figure 1:** keep for now; review once the page count is known.
