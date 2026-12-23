# Agent Development Guide

This file is the canonical repository-level instruction for AI coding agents and human contributors. Read it before changing project files. When a task conflicts with this guide, the user-approved project decisions and official university templates take precedence; record unresolved conflicts rather than silently guessing.

## 1. Project scope and document model

`cuzthesis` is a multi-document graduation-project template set. It contains several independent document types:

- thesis (bachelor, academic master, professional master; doctor is placeholder-only),
- assignment,
- opening report,
- literature review.

The thesis is one document type, not the parent of the other graduation documents. Keep this domain hierarchy:

```text
src/
├── common/                 # facts/commands shared by multiple document types
├── thesis/                 # thesis-only implementation
│   ├── common/             # thesis-only setup and metadata
│   ├── frontmatter/
│   ├── mainmatter/
│   └── backmatter/
├── assignment/
├── opening/
└── review/
```

Do not move `frontmatter`, `mainmatter`, or `backmatter` back to the `src/` root.

## 2. Shared metadata boundaries

- `src/common/project-metadata.tex` is the single source of truth for project facts genuinely shared by multiple document types: Chinese/English thesis title, student, student ID, supervisor, major, class, school/department, graduation year, degree level, etc.
- `src/common/commands.tex` may contain only commands genuinely used across document types.
- `src/thesis/common/initialization.tex` is an active thesis-specific setup file. It is **not** a compatibility wrapper and must not be removed merely because a `metadata` file exists. It owns thesis-only fields and loads project metadata.
- Do not recreate deleted compatibility shims such as `src/common/metadata.tex`, `src/common/initialization.tex`, or old root-level `src/frontmatter`, `src/mainmatter`, `src/backmatter`, `src/thesis_bachelor`, `src/thesis_master` paths.
- A field belongs in shared metadata because it represents a shared project fact, not merely because several TeX files happen to reference it. Keep document-specific fields local.

## 3. Directory and compatibility policy

- Use the current canonical paths shown above for all new code and documentation.
- Before deleting or moving a file, search all source, tests, scripts, documentation, and build configuration for references.
- Do not keep obsolete wrappers indefinitely. Compatibility wrappers require an explicit compatibility need and a removal condition.
- Never create a second source of truth for project metadata.

## 4. Document-class architecture

- Preserve one `cuzthesis` class with options for bachelor, academic master, and professional master.
- Doctor support is placeholder-only until an official doctoral template is supplied. Do not invent doctoral formatting.
- Preserve bachelor output unless a user-approved requirement explicitly changes it.
- Academic/professional master differences should be implemented as explicit configuration/content differences, not duplicated whole class implementations.
- Thesis frontmatter, mainmatter, and backmatter are separate responsibilities. Keep thesis-specific shared implementation under `src/thesis/common/`.

## 5. Evidence and implementation discipline

- Treat the supplied Zhejiang University of Media and Communications Word template and approved phase design documents as primary requirements sources.
- Distinguish implemented, compiled, visually inspected, and institutionally verified. A successful LaTeX build is not proof of visual or institutional compliance.
- Do not claim tests passed unless they were run in the current working copy and their exit status/output was checked.
- For format requirements not specified by the supplied template, record an open question; do not silently infer a rule.
- Keep bibliography backend/version requirements explicit and testable. Do not claim GB/T 7714—2025 compliance from a 2015 style merely because compilation succeeds.

## 6. Regression requirements

For changes affecting shared class/style code, test at least:

1. bachelor,
2. academic master,
3. professional master,
4. doctor placeholder behavior (where relevant),
5. assignment, opening report, and literature review when shared metadata or commands change.

If a required tool/package is unavailable, report the blocked test and its cause. Do not replace a blocked test with an unrelated smoke test and call it equivalent.

## 7. Bibliography policy

- The university Word template explicitly requests GB/T 7714—2025 and numerical citation style. In its正文示例, the citation runs `[2]`, `[70,83]`, `[255-256]`, `[258]63`, and `[258]89-92` are all marked with Word `superscript=true`; therefore in-text numeric citations MUST be superscript square-bracket labels. This is a confirmed requirement, not an open question.
- The repository's historical `gbt7714-plain.bst` and `gbt7714-unsrt.bst` are GB/T 7714—2015 artifacts; they are not acceptable evidence of 2025 compliance.
- Any chosen implementation must be tested against the repository fixture covering the university's example categories and newer resource types (including datasets and preprints where supported by the standard).
- Prefer preserving existing `natbib` citation commands if an up-to-date GB/T 7714—2025 BibTeX implementation can meet the required output. Consider `biblatex + biber` if it provides materially better or more complete coverage and its migration cost is justified.
- Do not change the backend solely because Biber happens to be installed on one developer machine.
- Keep citation presentation separate from bibliography backend. The required presentation is superscript square-bracket numerical citations, with sorted/compressed multi-citations and page locators checked against the Word examples. Both BibTeX/natbib and BibLaTeX/Biber candidates must be tested against this exact presentation.

## 8. Change and delivery workflow

- Work in a copy of the latest user-approved project archive; never overwrite the uploaded source archive.
- Keep each phase focused and update README, tests, and this guide when architecture or workflow decisions change.
- Each phase report must include: scope, changes, tests actually run, blocked/failed tests, unresolved issues, and next-phase recommendations.
- Do not push to GitHub unless the user explicitly authorizes it.
