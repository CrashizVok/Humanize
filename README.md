<!--
Copyright (c) 2026 Regő Botond Ronyecz (CrashiZ)
SPDX-License-Identifier: MIT
Licensed under the MIT License. See LICENSE.
-->

<div align="center">

<img src="assets/banner.png" alt="Humanize: structure first, surface second" width="100%">

<br>

**Make generated text read as if a person wrote it.**
Two passes, structure before surface, and one voice across both. English. No dependencies, no API, no build step.

<br>

[![license](https://img.shields.io/badge/license-MIT-ffd426?style=flat-square)](LICENSE)
![format](https://img.shields.io/badge/format-agent%20skill-7ee787?style=flat-square)
![voice](https://img.shields.io/badge/voice-curious%2C%20open%2C%20twenties-3776ab?style=flat-square)
![benchmark](https://img.shields.io/badge/benchmark-30%20cells-ffd426?style=flat-square)
![status](https://img.shields.io/badge/status-v1.1.0-orange?style=flat-square)

[**How it works**](#how-it-works) · [**Benchmark**](#benchmark) · [**Install**](#install) · [**Files**](#files)

<br></div>

> [!WARNING]
> Humanize makes text read like a person wrote it. It does not make text undetectable, and no skill can promise that: in the paper this one builds on, supervised detectors on raw text still hit 99.7 to 99.9% macro-F1. Treat it as an editing discipline, not a bypass.

<table>
<tr>
<td width="33%" valign="top"><b>Fixes</b><br>Structural tells first: the paragraph that states its own point, the tidy one-track causal chain, the unnamed source, the missing reader. Then surface tells: stock words, em dashes, forced triples, bold-label lists, even cadence.</td>
<td width="33%" valign="top"><b>Needs</b><br>Nothing but the text and its facts. The skill asks for a missing name, date or number before writing, and never invents one to fill the gap.</td>
<td width="33%" valign="top"><b>Costs</b><br>A little friction on purpose. Load-bearing gaps get one question before the draft, not four during it. Rewrites keep their length instead of shrinking.</td>
</tr>
</table>

## How it works

<p align="center"><img src="assets/how-it-works.png" alt="Draft goes through the structural pass, then the surface pass, then out" width="100%"></p>

Two passes run in a fixed order. The structural pass asks six questions of the draft: does it state its own point, is the causal chain too clean, is anything named, is the reader in the room, does time run straight, was every choice the obvious one. The surface pass then applies 35 numbered patterns from Wikipedia's "Signs of AI writing" plus the rhythm rules, and it runs second because the decisions it cannot see are the ones a reader hears.

Four rules sit above both passes: invent nothing, lose nothing, match the writer, keep personality out of reference text. The order matters. A sample of the user's own writing beats every rule, including the voice. With no sample, the voice is not optional: the skill writes as one specified character, a curious person in their twenties who explains things to a smart friend outside the field. When the specific detail a sentence needs does not exist, the skill stops and works a ladder: offer to look it up, report what it found and wait, ask the user, or announce what it is about to invent. A draft that ships with a `[[? … ]]` marker is a correct outcome, not a failure.

## Benchmark

30 cells: 6 fixtures against 5 conditions, one DeepSeek V4.1 Flash run each at temperature 0.7. Fixtures are a marketing blog post, a cold email, an incident finding that has to stay dry, a 60-second talk, an already-human essay, and a draft with an unsourced customer story. Each carries facts that must survive: RFC 7489, CVE-2021-44228, €4,900, 14 January, a 40% drop. The plain-humanizer column is [blader/humanizer](https://github.com/blader/humanizer) v4.0.0, the pattern-led tool this skill was written against.

<p align="center"><img src="assets/benchmark.png" alt="Flags per 100 words and length ratio for each condition" width="100%"></p>

| Condition | Flags per 100 words | Cells with a flag | Facts kept | Length | stdev | Under 8 words |
|---|---|---|---|---|---|---|
| raw draft, no rewrite | 2.75 | 5/6 | 100% | 1.00 | 6.6 | 19.7% |
| plain humanizer | 1.49 | 6/6 | 97.8% | 0.80 | 5.8 | 12.5% |
| skill, structure only | 0.78 | 4/6 | 97.8% | 1.00 | 7.2 | 24.6% |
| skill, surface only | 0.47 | 3/6 | 100% | 1.06 | 7.1 | 19.8% |
| **skill, both layers** | 1.07 | 5/6 | 95.6% | 1.00 | 6.7 | 25.1% |

Flags come from the checker this skill was developed with: 28 on the six raw fixtures, 11 after both passes. That is 2.6x, against 2.3x for the plain humanizer. Paired per fixture the skill beats the plain humanizer on 5 and loses on 1 (Wilcoxon p = 0.31), so the advantage is consistent in direction and too small to call at six pairs.

The full skill scores worse than either layer alone, which is not a typo. The voice makes prose conversational and keeps its length, and the flags that survive are `burstiness` and `monotony`, the checker's proxies for even sentence length rather than for slop. Two layers of editing can trade surface flags for a human cadence. The table measures the first and cannot see the second.

<p align="center"><img src="assets/flags.png" alt="Flag count per fixture and condition" width="100%"></p>

### Why both layers, and not just one

Neither layer alone clears the board, and they do not fix the same things.

| Fixture | Raw | Plain | Structure only | Surface only | Both |
|---|---|---|---|---|---|
| en-blog | 15 | 3 | 2 | 0 | 0 |
| en-email | 2 | 1 | 0 | 0 | 1 |
| en-doc | 7 | 4 | 3 | 3 | 4 |
| en-talk | 1 | 1 | 1 | 1 | 1 |
| en-good | 3 | 1 | 0 | 1 | 3 |
| en-gap | 0 | 2 | 2 | 0 | 2 |

The structural pass takes the marketing blog from 15 to 2 and the cold email from 2 to 0. The surface pass takes the same blog to 0 and leaves the email at 0 as well. The talk stays at 1 under every condition, because its only flag is a closing line that no rewrite removed, and the incident finding needs both passes without either one finishing it: 3 flags from structure, 3 from surface, 4 from both. Short texts are where the checker is least reliable, and the email at 94 words is the clearest example.

The cadence numbers come from the same rows. The shipped combination holds a sentence-length stdev of 6.7 with 25.1% of sentences under eight words; the plain humanizer cuts to 0.80 of source length and lands at 5.8 and 12.5%. Cutting long sentences without writing short ones is the failure this skill warns about in its own text, and the numbers show it happening to the tool that only deletes.

### What it costs

One fixture is the honest failure. On the marketing blog the skill replaced a sourced customer case with a `[[? source and percentage needed here ]]` marker, because the statistic in that paragraph carried no attribution it could verify, and the model wrote "Adoption is still low, and I have not found a figure I trust enough to quote". The marker mechanism worked and the judgement did not: the draft did name where the number came from, and a cautious rewrite threw that away. That is the 95.6% facts-kept row.

The other additions were domain vocabulary: DNS and TXT records, DKIM selectors, one `From`
header. Standard for the subject, and none of them is a name or a number. On the fixture with an unnamed customer story, the skill kept it unnamed and supplied no name, date or figure. In an earlier run the same setting invented connective detail in four drafts of eight, so the no-invention rule is a live constraint here rather than a solved problem.

On already-human prose the skill is careful but not invisible, and this is the open failure in the table: the essay takes 0 flags under structure alone, 1 under the plain humanizer, and 3 under the full skill. It changed a handful of phrases, kept every sentence and kept the closing paragraph, at 173 words against a 178-word source. The plain humanizer deleted a full content sentence from the same essay. Editing text that needed no edit is the price of enforcing a voice, and the benchmark does not settle whether the price is worth paying.

### What this measures, and what it does not

The flags are a surface proxy. The checker cannot see the structural layer, and it fires `burstiness` on the human-written control fixture too, so a clean report is not a pass and a flag is not a verdict. Absolute sentence-length numbers mean little at 90 to 250 words; the comparison between conditions is the measurement.

One model, one sample per cell and six fixtures show which layer does what and catch the failure modes above, but they cannot support a stable percentage advantage over another tool.

## Install

The skill is a directory with `SKILL.md` at the root. Copy or clone it into your agent's skill folder.

```sh
git clone https://github.com/CrashizVok/Humanize.git ~/.config/opencode/skills/humanize
```

For Claude Code, the same directory goes to `.claude/skills/humanize/`, because the persistent mode reads that path and writes `.claude/.humanize-mode`:

```sh
git clone https://github.com/CrashizVok/Humanize.git .claude/skills/humanize
```

Wire the guard hook once, and the mode survives a long session instead of fading:

```json
{"hooks": {"UserPromptSubmit": [{"hooks": [{"type": "command",
  "command": "sh .claude/skills/humanize/hooks/humanize-guard.sh"}]}]}}
```

## Usage

| Input | Behavior |
|---|---|
| `/humanize <text>` | one-shot rewrite, plus a short note on what was left alone |
| `/humanize <path>` | rewrite the file in place, prose only, code and data byte-identical |
| `/humanize` | turn the persistent mode on: every human-read piece after it runs under the rules |
| `/humanize off` | turn it off, and report the state it read back |
| `/humanize status` | print whether the mode is on |

Without a command, the description in `SKILL.md` is what makes an agent load it: ask for a text to be humanized, de-AI'd, or to stop sounding like AI.

## Files

| File | Purpose |
|---|---|
| `SKILL.md` | the skill: two layers, the voice, four rules, the specifics ladder, the gate |
| `ACTIVE.md` | the short always-on rule sheet the mode reinjects |
| `references/narrative-structure.md` | the 30 structural features, human and AI means, ten themes |
| `references/surface-patterns.md` | 35 numbered surface patterns plus the rhythm rules |
| `references/formats.md` | speech, document, email, blog and chat differences |
| `hooks/humanize-guard.sh` | reinjects `ACTIVE.md` every turn while the mode is on |
| `scripts/mode.sh` | `on`, `off`, `status`, and it reports the state it read back (Claude Code layout) |
| `assets/` | banner and the three figures in this README |

## Research basis

The order of the two passes is not a preference. The structural layer comes from [StoryScope](https://arxiv.org/abs/2604.03136) (Russell, Rajendhran, Pham, Iyyer, Wieting; arXiv 2604.03136), which induced 304 narrative features over 10,272 prompts and 61,608 stories of about 5,000 words each. A classifier given only narrative features, with no stylistic cues at all, still separated AI from human stories at 93.2% macro-F1, keeping more than 97% of the performance of models that see style too. Thirty core features carry most of that signal: AI stories over-explain their theme and favor tidy, single-track plots.

That study measured fiction. Every number quoted in `references/narrative-structure.md` comes from that setting. Applying it to a document, a speech or an email is an extension, marked as such in the file, and it was not measured there. The benchmark above is the only measurement this skill has outside fiction, and it is one model, six fixtures, one sample.

The surface layer comes from Wikipedia's [Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing), maintained by WikiProject AI Cleanup, gathered into a working checklist by [blader/humanizer](https://github.com/blader/humanizer) (MIT).

## Limits

It cannot see what a detector sees, and it should not be sold as if it can. The structural advice is measured on fiction, not on the documents most people will run it on. The skill will occasionally over-trust its own caution and mark a sourced fact as missing, as the benchmark shows. Long documents plus a reasoning model can exhaust a token budget mid-rewrite; give it room. More in [SKILL.md](SKILL.md), especially "What this does not claim".

## License

MIT. See [LICENSE](LICENSE).

## Author

Regő Botond Ronyecz (CrashiZ), https://github.com/CrashizVok
