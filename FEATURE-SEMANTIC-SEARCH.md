# Feature proposal: semantic code search

- [FEATURE-COMMIT-FILES.md](FEATURE-COMMIT-FILES.md)
- [FEATURE-COMMIT-VIEW.md](FEATURE-COMMIT-VIEW.md)
- [FEATURE-SEMANTIC-SEARCH.md](FEATURE-SEMANTIC-SEARCH.md)
- [FEATURE-EXPLAIN-LINE.md](FEATURE-EXPLAIN-LINE.md)

## Requirement

All four tools serve live code review. In a Teams meeting with a shared screen, the developer jumps
to the relevant code, moves through it, and walks the team through what changed. Finding and
stepping through the changes has to be fast, easy and intuitive, so the audience follows the
explanation, not the tooling.

For this feature that means:

- **When someone asks "where do we handle X?", the answer appears within a second or two.** The
  index is built before the meeting; a query never waits for indexing.
- **Each result shows the construct's name and enough code in the preview** to recognise it before
  jumping.
- **Enter jumps to the code, and `<C-o>` returns** to where the presentation was.

## Description

Search a chosen project by meaning. A query in plain words returns the files, classes, functions and
other constructs that deal with that concept, ranked by how closely they match, even when no
identifier or comment contains the words. Example queries:

- "retry with backoff"
- "where permissions are checked"
- "repository pattern"
- "invoice rounding"
- "function that formats dates for the API"

It adds to the existing exact searches and replaces none of them:

| Question                            | Key                                      |
| ----------------------------------- | ---------------------------------------- |
| Which file is called this?          | `<leader>sf`                             |
| Where does this exact text appear?  | `<leader>sg`, `<leader>sw`               |
| Which symbol has this name?         | `<leader>ss`, `<leader>sS`, `<leader>st` |
| **What code deals with this idea?** | new                                      |

**How such tools usually work:**

1. The code is cut into chunks along syntax boundaries, such as functions and classes.
2. A model turns each chunk into an embedding: a vector that places chunks with similar meaning near
   each other.
3. The vectors are stored in an index.
4. A query is turned into a vector the same way, and the nearest chunks come back.

Hybrid engines also mix in keyword ranking (BM25), so exact names still score.

The results appear in a picker showing the file and line, the construct's name and a preview. Enter
jumps to the construct.

## Additional considerations

1. **Privacy.** Code must stay on the machine, so the embedding model runs locally.
2. **Languages and size.** Must cover any language and project size.
3. **Hardware and time.** Indexing happens in the background. Search must be fast.
4. **Query styles.** Plain-language queries and also "find code like this selection".
5. **Granularity.** Results per construct is a listing of related functions and classes per file files (ranked).
6. **An LLM in the loop?** No LLM in the loop: pure retrieval, no model beyond the embeddings.
7. **Install footprint.** What is acceptable: a Rust binary (cargo is installed in WSL), an npm
   package, a Python package. Any easily redistributable solution works.
8. **Platforms**: Linux, WSL, Windows.
9. **Language of the code.** Comments, docs and domain terms in English.

### For live review sessions

10. Will these searches happen live in meetings, where speed matters more than depth? YES
11. Should the search also be limited, on request, to the files you changed on the branch being
    reviewed? NO

## Similar tooling

**Already in this config (exact, not by meaning):** LSP workspace symbols (`<leader>sS`) match symbol
names fuzzily, and ripgrep (`<leader>sg`) matches text.

**Command-line tools that search by meaning.** Each prints file and line results that an fzf-lua
picker can show.

| Tool                  | How it works                                                                                                                                                                                                                          | Notes                                                                                              |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| **ck** (BeaconBay/ck) | Rust CLI. Local embeddings through fastembed (ONNX models on the CPU): bge-small by default, nomic-v1.5 and jina-code optional. Tree-sitter chunks at function and class boundaries. Regex, semantic and hybrid modes; an MCP server. | `cargo install ck-search`. Skips `.git`, `node_modules`, `target/` and similar folders by default. |
| **osgrep**            | npm package; local embeddings through transformers.js. A local-only rewrite inspired by Mixedbread's mgrep.                                                                                                                           | Young project.                                                                                     |
| **grepai**            | Go CLI; embeddings through Ollama, LM Studio or OpenAI.                                                                                                                                                                               | With OpenAI, code is sent to a third party.                                                        |
| **vecgrep**           | Embeddings through a local Ollama.                                                                                                                                                                                                    | Needs Ollama.                                                                                      |
| **zg** (zvec-grep)    | Vector search plus BM25 combined with ripgrep; bundled local models; incremental index updates.                                                                                                                                       | Announced August 2026.                                                                             |
| **embgrep**           | Local embeddings; no API keys and no vector database server.                                                                                                                                                                          | Python package.                                                                                    |

**Tools built for Neovim**

| Tool                                       | How it works                                                                                                                                  | Notes                                                                                                                                                          |
| ------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **VectorCode**                             | Python. Tree-sitter chunks, a Chroma vector store, a CLI, a Lua API and an MCP server. Integrates with CodeCompanion.nvim and minuet-ai.nvim. | Built mainly to feed context to LLM assistants rather than for a person searching. Pre-1.0 and labelled beta; the latest release I could confirm is from 2025. |
| **codebase-semantic-search** (jiangyinzuo) | A CLI, a Neovim plugin and an MCP server; local models or an OpenAI-compatible API.                                                           | Tree-sitter chunking for Python and C++ only.                                                                                                                  |

**Asking an AI agent instead (no index):** Claude Code (already in use) or CodeCompanion.nvim can
answer "where is X handled?" in plain language by searching with grep and the language server. That
is slower and costs tokens, but it also explains what it found.

Most of the command-line tools are young projects from 2025–2026; check their activity before
choosing one.

## Further design questions

1. **Engine inside or outside Neovim?** An external CLI keeps `init.lua` small: a picker that runs
   the tool is roughly 15 lines. A Neovim-native index with an embedding server would not fit the
   single-file rule.
2. **Embedding model.** A small general model (bge-small), a code-specific one (jina-code), or a
   larger one through Ollama? Compare quality and CPU speed on your own queries.
3. **Chunking.** Syntax-aware chunks (functions, classes) or fixed-size windows? Should each chunk's
   text include its file path, class name and docstring?
4. **Ranking.** Vectors alone, hybrid with BM25, or a re-ranking model on top?
5. **The index.**
   - Where it lives: inside the project (which then needs a `.gitignore` entry) or under `~/.cache`.
   - When it updates: on demand, on save, or from a git hook.
   - It should respect `.gitignore`.
6. **Interface.** An fzf-lua picker (`fzf_exec`) with file:line entries and the standard previewer.
   Enter jumps, `alt-q` sends the results to the quickfix list. The key belongs under `<leader>s`:
   `<leader>sm` ("meaning") and `<leader>sc` ("concept") are both free.
7. **Choosing the project.** By default the current git root; also a way to pick another project?
8. **Query from a selection.** In visual mode, search for code similar to the selected lines.
9. **Installing the tool.** If it is in Mason's registry, mason-tool-installer can install it like
   the language servers. Otherwise document it in [LINUX-SETUP.md](LINUX-SETUP.md).
10. **Judging quality.** Keep a short list of queries with the locations they should find, per
    project, to compare tools and models.

### For live review sessions

11. **Indexing ahead of time.** Update on save or with a key before the meeting, never on the query
    path.
12. **Readable results.** At a large font the picker must show the construct's name and path on one
    line, with the code in the preview.
13. **Scope switch.** The whole project, or only the files changed on the branch.
14. **Getting back.** `<C-o>` returns to where you were presenting, and `<leader>sr` reopens the last
    results.

## Other machine-learning options

Three other techniques were suggested for this feature: a vector database (pgvector), a decision
model (TypeSafe's Jev, or Kev run locally), and a classifier (random forest). None of them replaces
the embedding search above. pgvector could store the index. The other two could only help rank or
label what the search finds.

### pgvector: works, but heavier than needed

[pgvector](https://github.com/pgvector/pgvector) adds vector columns and nearest-neighbour indexes
to PostgreSQL, so it could hold the index (step 3 under "How such tools usually work"). Postgres
full-text search (`tsvector`) next to it gives hybrid ranking in a single SQL query.

The cost is a database server running next to the editor on every machine (Windows, WSL, Arch). One
developer's codebase is tens of thousands of chunks. An index kept in a file is just as fast at that
size and needs no server: ck's built-in index, sqlite-vec or LanceDB. pgvector is worth it only for
an index shared by a team, or where Postgres already runs.

### Decision models: Jev, or Kev run locally

**What they are.** Jev is TypeSafe's commercial "System One" model, a cloud API.
[Kev](https://github.com/jaredpalmer/kev) is an open "Jev-like family of decision models built on
top of Qwen3.5/3.8 you can train and run on your own". Both take a text (the _state_) and typed
questions: yes/no (`noul`), multiple choice (`choice`) or a rating (`score`). They return calibrated
probabilities, not generated text.

They do not search. Neither has embeddings or an index. They answer questions about a text they are
given, so they can only work on chunks that something else has already found.

**Kev in place of Jev.** The README says the TypeSafe Python SDK "works against a Kev server
unchanged". The server exposes `POST /v1/systemone` and listens on 127.0.0.1 by default:

```bash
uv run --extra serve python -m kev.serve --run jaredpalmer/kev-4b --port 8009
```

```python
client = TypeSafeClient(api_key="local", base_url="http://127.0.0.1:8009", model="kev-latest")
```

This settles Additional question 1 (privacy) for this stage: code never leaves the machine, and no
service is paid per request. The code and the Qwen base models are Apache-2.0. The README states no
separate licence for the Kev weights.

**Checkpoints and hardware** (from the Kev README):

| Checkpoint | CUDA                   | Mac (MLX)                                    |
| ---------- | ---------------------- | -------------------------------------------- |
| Kev-0.8B   | L4, any 4 GB GPU       | any Apple Silicon Mac                        |
| Kev-4B     | L40S, H100             | 32 GB Mac                                    |
| Kev-9B     | L40S, H100             | 32 GB Mac or larger (expected, not measured) |
| Kev-27B    | B200, H200, H100 80 GB | 96–128 GB Mac (expected, not measured)       |

`--device cpu` runs it without a GPU, but the README gives no CPU timings. Windows is not mentioned.
The published speed is from data-centre GPUs: Kev-4B answers six questions about a short text in 18
ms on an H100. On a laptop CPU under WSL, the likely hardware here (Additional question 3), each
request will be much slower. That has not been measured.

**Quality compared with Jev.** These figures come from Kev's own test suites. Jev was run only on
their development sets, and the README warns that "this isn't a controlled comparison". On sources
not seen in training, accuracy is 0.817 for Kev-4B, 0.820 for Kev-9B, 0.851 for Kev-27B and 0.857
for Jev. Kev-0.8B, the only checkpoint that fits a small GPU, is far weaker. Within a 5% error
budget it can decide 14% of questions on its own, where Kev-4B to 27B manage 52–69% and Jev 70%.
Kev's design follows
["Jev's Architecture Unmasked"](https://archerhume.com/posts/jevs-architecture-unmasked), a
third-party essay that infers Jev's design from 10,000 API calls. Its author calls it "quite
speculative".

**Where a decision model could fit:**

1. **Re-ranking at query time.** Send each of the top ~30 hits as the state, with the question
   "Does this code implement _retry with backoff_?" (`noul`). Sort by the probability and drop
   results below a threshold. Calibrated scores are good at removing near-misses. But that is one
   request per candidate. On a CPU this probably breaks the "answer within a second or two"
   requirement. It suits a machine with a GPU, or searches done outside live meetings.
2. **Labelling at index time.** Ask each chunk once which of the project's features it belongs to,
   from a list kept per project (`choice`: "auth", "billing", "date formatting for the API", …).
   Store the label next to the vector. A search can then filter or boost by label at no extra cost,
   and the labels add up to a map of where each feature lives. Slow inference does no harm here,
   because it runs before the meeting (design question 11). This is the more realistic use on
   CPU-only hardware.

Both are optional stages after the retrieval tool, not replacements for it. Kev is a Python service
with model weights of 1–51 GB. It is a large install for a small part of the job (Additional
question 7), so try it only once plain retrieval has been judged against the query list (design
question 10).

### Random forest: not for finding, maybe later for ranking

A classifier cannot find code that matches a query. It could re-rank results using features such as
embedding similarity, BM25 score, whether a file or symbol name matches, the kind of symbol, and how
recently the code changed. That is "learning to rank", where gradient-boosted trees are the more
usual choice. It needs labelled examples: a record of which results were actually opened for which
queries. Collecting them is a project of its own, and the gain over hybrid ranking is small. Leave
it until the rest works and the data exists.

## Proposed design

1. **Find candidates** with an external tool. It splits code at function and class boundaries and
   ranks by keywords and meaning together. ck does this locally on the CPU and prints file:line
   results.
2. **Re-rank (optional)** with a cross-encoder, or with Kev where a GPU is available (see above).
3. **Expand through the language server.** The top hits are only seeds. Follow their callers,
   callees and references with the existing call hierarchy (`<leader>ci`, `<leader>co`) and
   references, so the result covers the feature's whole footprint rather than ten similar snippets.
   This is what answers "show me everything to do with feature X".
4. **Show the results** in an fzf-lua picker grouped by file, then class, then function, on
   `<leader>sm`. Enter jumps, `alt-q` sends the results to the quickfix list, `<C-o>` returns.
5. **Index ahead of time,** on save or from a git hook, never while a query waits. Keep the index
   under `~/.cache` and respect `.gitignore`.

The engine stays outside Neovim. `init.lua` gains only the picker, about 15 lines.

**First step:** answer Additional questions 1, 3 and 9. Then install ck on one real project and run
about ten queries whose right answers are known (design question 10). That shows whether plain
retrieval is good enough before pgvector, Kev or a classifier is added.

## Sources

- [ck documentation](https://beaconbay.github.io/ck/features/semantic-search.html),
  [ck FAQ](https://beaconbay.github.io/ck/guide/faq.html),
  [ck on Linux Links](https://www.linuxlinks.com/ck-semantic-code-search/)
- [osgrep](https://www.sourcepulse.org/projects/19356928)
- [grepai](https://pkg.go.dev/github.com/yoanbernabeu/grepai)
- [vecgrep](https://pkg.go.dev/github.com/abdul-hamid-achik/vecgrep@v0.4.0)
- [zg, "From rg to zg: Local Search Beyond Keywords"](https://zvec.org/en/blog/2026-08-28-zvec-grep-open-source/)
- [embgrep](https://pypi.org/project/embgrep/)
- [VectorCode](https://github.com/davidyz/vectorcode),
  [its CodeCompanion extension](https://codecompanion.olimorris.dev/extensions/vectorcode),
  [VectorCode on PyPI](https://pypi.org/project/VectorCode/)
- [codebase-semantic-search](https://gxx.netlify.app/jiangyinzuo/codebase-semantic-search)
- [pgvector](https://github.com/pgvector/pgvector)
- [Kev README](https://github.com/jaredpalmer/kev),
  [Kev models on Hugging Face](https://huggingface.co/jaredpalmer)
- ["Jev's Architecture Unmasked"](https://archerhume.com/posts/jevs-architecture-unmasked)
