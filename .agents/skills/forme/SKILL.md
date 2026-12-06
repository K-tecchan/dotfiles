---
name: forme
description: Generate __FORME/FORME.md, a personal reading guide for any repository (open source, company-internal, private, or personal), under the repository root. It summarizes the repository layout, prerequisite knowledge, and related terminology with reference links. Use when the user says things like "I want to read this repo", "give me the big picture of this codebase", "help me onboard to this project", "make a FORME.md", or invokes /forme.
argument-hint: "[path to repository (defaults to the current directory)]"
---
# Generate FORME.md

For a repository being read for the first time — open source, company-internal, private, or personal — create a personal reading guide `__FORME/FORME.md` under the repository root.
The reader is "an engineer reading this repository for the first time". Write "what you want in your head before you start reading the code" — do not just paraphrase the README.

## Steps

### 1. Decide the target

- If a path is passed as an argument, use it; otherwise use the current directory.
- Find the repository root with `git rev-parse --show-toplevel`, create the `__FORME/` folder there, and place `FORME.md` inside it.
- If `__FORME/FORME.md` already exists, ask the user whether to overwrite it or update it.

### 2. Survey the repository

Read the following first. Do not read every file.

- `README*`, `CONTRIBUTING*`, `ARCHITECTURE*`, and the table of contents of documents under `docs/`
- Dependency and build definitions: `package.json` / `go.mod` / `Cargo.toml` / `pyproject.toml` / `pom.xml` / `Makefile` / `Dockerfile`, etc.
- Directory layout: look up to depth 2, e.g. with `git ls-files | awk -F/ 'NF>1{print $1"/"$2} NF==1{print $1}' | sort -u` (exclude vendored code and generated files)
- Entry points (`main`, `cmd/`, `bin/`, `src/index.*`, etc.) and the main modules they call
- CI configuration (`.github/workflows/`) and where tests live, to learn the development commands
- If useful, check recent activity with `git log --oneline -20`
- If there is a `CLAUDE.md`, `AGENTS.md`, or similar agent instruction file, read it too — it often states project conventions

For large repositories (rough guide: many top-level directories, monorepos, etc.), you may delegate per-directory investigation to an Explore agent.

### 3. Identify terminology and prerequisite knowledge

Collect candidates from the following angles, then narrow them down to "things you can't read the README or code without knowing".

- **Domain concepts**: terms from the problem domain the system deals with. E.g. for databases, WAL and MVCC; for networking, RTT and congestion control
- **Repository-specific terms**: type names, package names, and coined terms that appear repeatedly in the README or code
- **Technical prerequisites**: language features, frameworks, protocols, specifications (RFCs, etc.), and algorithms in use
- **Surrounding ecosystem**: core dependency libraries, related services or repositories it talks to (APIs, shared libraries, infrastructure), and — for public projects — similar or upstream projects

Order the prerequisites by "the order in which they are easiest to learn".

### 4. Gather reference links

- Priority: documents inside the repository > links the repository itself points to (internal wikis, design docs, issue trackers, related repositories) > official documentation and specifications (RFCs, official sites of languages and frameworks) > well-regarded explanations (MDN, Wikipedia, the authors' blog posts or talks)
- **Never guess URLs.** If WebFetch or WebSearch is available, include only links you have confirmed exist and match the content. Omit links you could not verify, or mark them "(unverified)".
- For private or internal repositories, never send code, internal names, or other repository contents to external search; search only for public, general terms (language features, libraries, specifications). Internal links found in the repository can be listed as-is without fetching; mark them "(internal, unverified)".
- Link to files inside the repository with paths relative to `__FORME/` (e.g. `[docs/design.md](../docs/design.md)`).

### 5. Write FORME.md

Follow the template below. Write it in English. Sections that don't apply may be removed. Clearly mark anything based on guesswork as "guess".

````markdown
# FORME: <repository name>

> Generated: YYYY-MM-DD / Target commit: <git rev-parse --short HEAD>
> Personal reading notes. Content reflects the state at generation time.

## In a nutshell

<2–3 sentences on what problem the system solves and who uses it (end users, other teams, other services, ...)>

## Prerequisites

Knowledge needed to understand the repository, in the order to learn it.

1. **<topic>** — <why it is needed; which part of this repository it relates to>
   - Reference: [<title>](<URL>)

## Glossary

| Term | Meaning | Where it appears in this repo | Reference |
|---|---|---|---|
| <term> | <short explanation> | `path/to/file` | [link](<URL>) |

## Repository layout

```
<repo>/
├── cmd/        # <role>
├── internal/   # <role>
│   ├── foo/    # <role>
│   └── bar/    # <role>
└── docs/       # <role>
```

## Overall flow

<How the main components relate, and how requests/data flow. ASCII diagram if helpful>

## Where to start reading

1. `path/to/entry` — <what you learn here>
2. `path/to/core` — <...>

## Getting started with development

- Build: `<command>`
- Test: `<command>`

## Reference links

- [<title>](<URL>) — <what it covers>
````

### 6. Clean up

- `__FORME/` is a personal folder, so append `__FORME/` to `.git/info/exclude` to keep it out of git (do nothing if it is already there). Do not edit `.gitignore`.
- Do not commit.
- Finally, tell the user the path of the generated file and only 2–3 notable prerequisites or terms. Do not paste the full content into the chat.
