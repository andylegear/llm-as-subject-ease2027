# Workflow

This directory is a git repository with two remotes:

- `origin`: https://github.com/andylegear/llm-as-subject-ease2027.git (backup and history)
- `overleaf`: https://git.overleaf.com/6b09a985b735b4dbc19fbbb5 (live editor)

## Build locally

```powershell
cd C:\dev\aiMcpResearch\easePaper\paper
pwsh -NoProfile -File .\build.ps1          # main.pdf; prints page count and where references start
pwsh -NoProfile -File .\tools\anon_scan.ps1 # identifying strings in sources and PDF
```

## Sync after local edits

```powershell
git add -A
git commit -m "Describe the change"
.\scripts\sync-overleaf.ps1 run
```

The script pulls from both remotes, merges, and pushes to both. It refuses to run with uncommitted
changes or unresolved conflicts. Authentication is handled by git's credential manager.

## After editing on Overleaf

```powershell
git pull --no-rebase overleaf main
```

## Rules

- Never put either repository URL, author names or affiliations in the paper sources outside acmart's
  `\anon[submitted]{camera-ready}`; acknowledgements go in the `acks` environment (hidden for review).
- The only archive DOI cited is the anonymised one (10.5281/zenodo.24572634).
- Every number in the prose comes from `numbers.tex`.
