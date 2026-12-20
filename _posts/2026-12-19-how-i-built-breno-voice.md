---
layout: post
content_type: article
permalink: /articles/how-i-built-breno-voice/
lang: en
title: "How I built an AI skill to write like me"
date: 2026-12-19
excerpt: "I used 13 articles and 101 answers from my book on Bitcoin to build an AI skill that writes like me. How would I know if it worked?"
description: "How I built breno-voice, tested four versions against my own writing with blind pairwise comparisons, and found out where the skill helped."
tags:
- ai
- writing
- evals
- bitcoin
comments: false
feature: /assets/generated/breno-voice.jpg
---

I have a reasonably large collection of examples of how I would explain Bitcoin to someone who knows very little about it. A few years ago I went through the trouble of coming up with 101 questions this person might ask me, answering all of them and publishing [a book](https://bitcoin101.site/).

It occurred to me that I could use the book to answer a 102nd question. How much of the way I write could I teach an AI using examples from a book I had already written?

There’s a small complication. I could probably write half a dozen different answers to the same question, all of which would sound remarkably like me. How would I know if I was making any progress?

I used an idea from Michael Taylor’s [The Pairwise Gold Triad](https://www.saxifrage.xyz/post/pairwise-gold-triad-eval) to build and evaluate an AI skill I called `breno-voice`.

## TL;DR — How to clone your own writing voice

Fortunately, you can skip the part where you write a book.

1. **Collect your writing.** If you want the skill to write emails, start with your sent folder. Exclude passages you’re quoting from somebody else.
2. **Split the collection three ways.** Use one group to build the skill, another to improve it and a third to find out if you actually did.
3. **Ask the clanker to create `$my-voice`.** Give it the first group and ask it to describe how you introduce an idea, explain it and move on to the next one. Have it turn those observations into a `SKILL.md` and save a few examples in `references/voice.md`.
4. **Remove a paragraph** from each piece in the second group. Save the originals. Give two fresh sessions of the same model the title and the paragraphs immediately before and after the gap. Ask both to fill it in, one with the skill and one without.
5. **Let a third session judge.** Shuffle the two attempts, label them A and B and give the judge both drafts, your original and the surrounding paragraphs. Ask, “Which one comes closer to what I wrote in style, tone and content? Pick one and tell me why.”
6. **Read the losses.** Change one instruction and run the same test against the best answers so far. Keep the judge and its instructions fixed. A new version has to win more than half the comparisons to replace the previous one.
7. **Try the winning skill on the third group** against the same model without the skill. Now you know how well it does on writing you haven’t spent the afternoon optimizing it for.

## What exactly am I teaching the model?

In [question 21 of the book](https://bitcoin101.site/cap%C3%ADtulo%20aberto/2025/01/23/indice/), I explain how to change the rules of Bitcoin. Anyone can download the source code and change the rules. Quite a few people have done it, actually.

I then ask the reader to consider what happens if I make a copy of a contract between two other people and change one of the clauses. I now have a perfectly good copy of a contract that neither of them has agreed to. I still have to convince both of them to abandon the previous contract and adopt mine.

Suppose I now want my clanker to write an article about artificial intelligence. What exactly should it learn from this passage?

What I find useful about the analogy is that by the time I get to the part where I have to convince the two people to sign my contract, the reader has probably already figured out the difficulty of changing the rules of Bitcoin. I can leave a reasonably complicated discussion about distributed consensus to a subsequent question.

I had the agent go through my writing looking for these sorts of decisions and turn them into instructions. Here’s an excerpt from the version I ended up installing, translated from Portuguese.

> If the reason is missing, look for who has the power or the incentive to act, whose permission or trust the system requires and what the person can actually do. If a comparison is missing, put both things through the same test.

The skill itself is fairly small. I kept about 570 words of instructions in `SKILL.md` and another 277 words in `references/voice.md`, with excerpts from my writing and a brief explanation of what I was doing in each one. The contract is one of them.

When I ask an agent to use `$breno-voice`, it can read these two files. It doesn’t need access to my Obsidian vault, my website or any of the evaluation code. I didn’t fine-tune a model.

## Turning a book into a test set

I asked the agent to get the Markdown files for all 13 articles in the [Writing section of my website](https://brenorb.com/articles/) and the 101 numbered answers from the first edition of the book in Obsidian.

During the first run I remembered a rather inconvenient detail about the dataset. Some of the better explanations in my book were written by Satoshi Nakamoto.

We discarded the first batch of drafts and started over. The Python script now treats a quotation as a boundary, even when it spans several paragraphs. Simply deleting it would occasionally leave me with an introduction to an argument immediately followed by my comments on an argument that was no longer there. We also excluded paragraphs containing quoted expressions, which cost us a few perfectly good examples.

Instead of asking the model to reproduce an entire answer, I used Taylor’s suggestion of removing a paragraph from the middle of a text. For each document, the script looked for the three consecutive paragraphs of prose closest to the middle and saved each case as a single line of JSON. Here’s how I split the information between the models.

| Information | Who gets to see it? |
|---|---|
| Title, language, preceding paragraph and following paragraph | Both writers and the judge |
| The paragraph I actually wrote, called the *gold reference* | Only the judge |

Out of 114 documents, 65 yielded a usable example. We selected 20 to develop the skill and set aside another 10 to test the version that won. The examples in the skill came from other documents.

## How much does the skill help?

Consider how much information I’ve already given the model by the time it has read two paragraphs of my writing on the exact subject I want it to write about. It can probably do a fairly good imitation of me already.

So I had the clanker fill in all 20 gaps without the skill. I explicitly asked it to match the author’s style, tone and reasoning. I saved those answers and gave a fresh instance of the same model the exact same task, this time with the skill.

A third instance got my original paragraph and both attempts at reproducing it, labeled A and B. It had to pick the one closest to mine in style, tone and content and briefly explain why. The Python script shuffled the labels so the skill appeared 10 times as A and 10 times as B.

I kept the judge’s instructions, the original paragraphs and the competing answers fixed. If a new version won more than 10 comparisons, its answers would become the ones the next version had to beat.

## Four versions of me

The first version emphasized analogies. In an explanation of subjective value, for instance, the model had me buying a wedding ring for a thousand reais. By the end of the paragraph, I was asking how much the reader would pay if the ring turned out to be gold-plated and nobody could tell the difference. I had simply concluded that trade benefits both parties. Incidentally, the judge liked the ring and gave the skill the point.

For the second version I asked it to follow the previous sentence to its logical conclusion before introducing another example. I managed to lose three more comparisons.

| Skill | Articles | Book answers | Total wins |
|---|---:|---:|---:|
| v1 | 2/6 | 8/14 | 10/20 |
| v2 | 1/6 | 6/14 | 7/20 |
| v3 | 0/6 | 10/14 | 10/20 |
| v4 | 2/6 | 10/14 | 12/20 |

In the third version I added examples of how I move from one idea to the next. I got back to 50%, having managed to lose every single article.

In the fourth I gave priority to whatever I had already written in the surrounding text. Figure out what the reader has understood so far, what the next paragraph takes for granted and how much explaining is actually missing. Sometimes it’s a single question.

In [an article I wrote about Dogecoin](https://brenorb.com/articles/elon-musk-errado/), for instance, both versions calculated that 10 MB blocks every 6 seconds would generate 52.56 TB of data a year if the blocks were full. The version without the skill ended the calculation with an exclamation mark. The one with the skill asked who was going to store all of it.

I had asked who could afford to buy 52 terabytes of hard drives every year. The judge cited that last question as the reason for picking the version with the skill.

## Did it work?

The fourth version was the first to beat the model without the skill. On the 10 examples I had set aside, it won four of the seven book answers and two of the three articles. That gives me the same 60% I got during development, although in this case I’m one paragraph away from a tie.

What I’d like to try next is to go back to the notes I had in Obsidian *before* I wrote an article and give the model those notes. After all, by far the most inconvenient requirement of my current experiment is that in order to find out how well an AI would write my next article, I have to write it first.

Of the 13 articles on my website, only two were in English. One was about [the role of Bitcoin in the era of generative AI](https://brenorb.com/articles/role-bitcoin-gen-ai/) and the other about [training an AI on Miniscript in a week](https://brenorb.com/articles/bolt-fun-story/). The skill lost both comparisons.

I used it to write this one.
