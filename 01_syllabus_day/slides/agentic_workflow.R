# Install required packages if not already installed
if (!requireNamespace("xaringan", quietly = TRUE)) install.packages("xaringan")
if (!requireNamespace("rmarkdown", quietly = TRUE)) install.packages("rmarkdown")
if (!requireNamespace("pagedown", quietly = TRUE)) install.packages("pagedown")

# Create an R Markdown file for the presentation
writeLines(
  "---
title: 'Agentic Workflows for Code and Concepts'
author: 'Jared Edgerton'
output:
  xaringan::moon_reader:
    css: [default, metropolis, metropolis-fonts]
    nature:
      highlightStyle: github
      highlightLines: true
      countIncrementalSlides: false
      slideNumberFormat: ''   # remove slide numbers entirely
---

# From Chat to Agent

A chat answers a question. An agent works on your project:
- Reads the files in your folder
- Runs code and looks at the output
- Follows written rules that you control
- Reports back with evidence

The rules live in plain text files (`.md`), so they can be read, versioned, and improved like code.

---

# The One Rule

> Agents find problems, you make decisions.

In practice:
- Every reviewing agent reports and stops
- Nothing changes my code or results without my approval
- The agent that fixes a problem cannot approve its own fix

This is the first line of my playbook. Everything else follows from it.

---

# What the Setup Looks Like

One GitHub repo, linked into every Claude Code session:

| Piece | Job | Example |
|---|---|---|
| Rules | Always on | `standards.md` |
| Agents | One narrow job each | `code-reviewer.md` |
| Commands | Run several agents in order | `/review-team` |
| Skills | Loaded only when relevant | `r-plot-style` |
| Hooks | Automatic reminders | Commit and push |

Keep a single source for each rule. Edit it there, not in copies.

---

# The Rules File

From my `standards.md`, shortened:

```
- Set seeds with 123.
- Assertions and validation checks at every major
  pipeline stage. Fail loudly, not silently.
- Write test harnesses with synthetic data before
  running on real data.
- Explain the plan and get agreement before
  implementing several steps.
- Do only what was asked.
- Don't state causes or conclusions as fact until
  verified against data.
```

These are research norms, written down once.

---

# Anatomy of an Agent

From my `code-reviewer.md`, shortened:

```
name: code-reviewer
tools: Read, Grep, Glob, Bash

# Role
You find silent failures, the bugs that produce
plausible-looking wrong numbers.

# Hard rules
- Do not edit source files.
- Every finding must include evidence.
- Label each finding Confirmed or Suspected.
```

A narrow role, hard limits, and a standard of evidence.

---

# Which Agent, and When

| Stage | What I run | What I decide |
|---|---|---|
| Plan | `/plan-review` | Revise, or start coding |
| Pipeline | `code-reviewer` | Which bugs are real |
| New measure | `measurement-validator` | Is it fit for use |
| First results | `/review-team` | Settle disputes, approve fixes |
| Fixing | `/fix-loop` | Merge or not |
| Robustness | `robustness-planner` | Which checks to run |
| Pre-submission | `results-auditor` and others | What to change |

The last column is the part that cannot be delegated.

---

# Code, Step 1: Independent Review

`/review-team` runs two models, blind to each other:
- Claude and GPT each review the code
- Claude and GPT each critique the design
- The findings are merged into one table
- The models debate for at most three rounds

Each model must **keep**, **withdraw**, **adopt**, or **dispute** every finding, with evidence.

Data, code, and output outrank either model's opinion.

---

# Code, Step 2: Decide, Then Fix

First, I read the findings and mark which ones are approved.

Then `/fix-loop` runs:
- It asks me first about any real analysis choice
- The fixer works on a separate Git branch
- It writes a check that fails, then makes the fix
- One finding per commit
- A different agent re-checks each fix
- It stops after three rounds at most

I review the branch and merge it myself.

---

# Concepts, Step 1: Attack the Plan

`/plan-review` runs before any analysis code. It goes after:
- **Estimand.** What is the quantity of interest?
- **Sample.** Who is missing, and why?
- **Measurement.** Does the variable capture the construct?
- **Assumptions.** Which ones are never stated?
- **Robustness.** Could any of the checks actually fail?

The output is a verdict: ready to code, revise the plan, or rethink the design.

---

# Concepts, Step 2: Verify the Inputs

`measurement-validator` tests a constructed measure:
- I name the benchmarks, known cases, and gold set
- A skipped check never counts as a pass
- Validation is never proof that the construct is right

`lit-scout` finds and checks citations:
- Every source is verified, never invented
- It separates direct support from merely related work
- It does not write my prose

---

# Does It Work?

I tested it on a synthetic project with planted problems:

| Planted problems | Caught by the full team |
|---|---|
| 4 coding bugs | 4 |
| 4 design flaws | 4 |

- GPT working alone missed one of the coding bugs
- Claude withdrew 6 weak findings during the debate
- The test was easier than real data, because the agents could see the simulation code

One small test is encouraging. It is not proof.

---

# Where It Goes Wrong

- Two models can agree because they share an assumption
- Debate can soften a serious problem into a minor one
- Too many agents bury real findings in noise
- A clean review does not mean the code is correct

What I do about it:
- Read the evidence, not the verdict
- Rerun one check by hand every time
- Log why each finding was approved or rejected

---

# What This Means in Our Course

AI **may** help you:
- Debug code, explain syntax, and suggest revisions
- Improve grammar and clarity

AI **may not** do your thinking for you:
- Interpretation, explanation, argument, and written analysis are yours
- You are responsible for everything you submit

Using agents to critique a design is how I work on my own research. It is not a way to produce graded analysis.

---

# Start Small

1. Write a one-page rules file for your project
2. Write a brief before you run anything
3. Use one reviewer on one script
4. Read every finding and rerun one check by hand
5. When the agent gets something wrong, fix its file

The goal in week one is to learn what evidence looks like.

---

# Discussion

- Which steps of your workflow would you never hand to an agent?
- How would you know if an agent's review was wrong?
- What belongs in your own rules file?
",
  "agentic_workflow.Rmd"
)

# Render the R Markdown file
rmarkdown::render(
  "agentic_workflow.Rmd",
  output_format = "xaringan::moon_reader"
)

# Convert HTML to PDF
pagedown::chrome_print(
  "agentic_workflow.html",
  output = "agentic_workflow.pdf"
)

# Clean up temporary files
file.remove("agentic_workflow.Rmd", "agentic_workflow.html")

cat("PDF slides have been created as 'agentic_workflow.pdf'")
