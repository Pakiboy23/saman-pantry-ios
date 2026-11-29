# Samaan Pantry: Product Thesis v2
One page. Updated as the product evolves. When a design decision comes up, answer it against this doc first. If the doc doesn't resolve it, the doc gets updated.

v2 (28 Nov 2026) makes the product recipe first, as Haaris decided. It replaces the pantry-first v1. Public copy follows `docs/launch/copy.md`.


## What it is
A native iOS app that turns the recipes a desi family carries in voice notes and memory into recipes you keep and cook from. The pantry and shopping lists are the kitchen around the recipe, not the lead.

"Samaan" is Urdu for provisions. The product is shaped around how Pakistani and South Asian households actually cook: spoken, code-switched, and measured by andaza.


## Who it's for
Primary user (v1): the 25 to 35 year old diaspora adult who cooks desi food regularly and wants to keep the dishes only one person in the family knows how to make. They record a parent or grandparent at the stove or on the phone, in mixed Urdu, Hindi, Punjabi, and English.

The person being recorded is the source, not the user. The app has to work for them without asking them to change how they talk.

Explicitly not the primary user at launch:

- Multi-person households with shared responsibility (planned for v2, see below)
- Older parents and aunties operating the app themselves
- Non-desi users (they can use it, but the product isn't shaped around them)


## The problem
A recipe kept in memory is one phone call away from being lost. Recipe apps want exact numbers, written English, and a web page to import. Family recipes have none of those. Generic speech engines mangle desi words, and a well-meaning parser turns "thora sa namak" into a guessed number. The result is either no record at all or a record that isn't what they said.


## The core loop
Capture → extract → keep → cook → missing ingredients to a list → mark bought → pantry updates.

- **Capture:** record (up to 10 minutes), choose an audio file, paste a link, or paste text.
- **Extract:** ingredients and steps come out in the words they said. Andaza stays andaza.
- **Keep:** every recipe starts private. Sharing to a family cookbook or the Community book is the owner's choice.
- **Cook and restock:** missing ingredients go to a shopping list in one tap. Checking an item off restocks the matching pantry item.

The pantry loop (see what's low → list → shop → bought → pantry updates) is the second half of this loop, not a separate product. Everything either serves the loop or gets cut.


## What it is not
- A meal planner
- A recipe discovery product or a web-recipe manager. Link import exists, but the product is family recipes
- A grocery delivery product
- A household management system (v1)
- A generic inventory tracker
- A sustainability or waste-reduction app

We don't compete with Paprika or Whisk on saving web recipes. The edge is the recipe nobody wrote down.


## Community book (public, opt-in)
Every recipe starts private, however it was captured. The owner taps "Share to Community" to publish a card to the signed-in Community book, newest first (migration `20261123000000_community_opt_in`, shipped in 1.8). Cards show title, steps, original ingredient phrases, attribution, and who added it. Andaza stays as written. `raw_transcript` and recordings never appear on a card. A shared link card shows the source link and attribution. "Remove from Community" takes the card down and keeps the recipe. A second recipe of the same dish is a second card. Readers may add a note; they cannot edit steps. Adding missing ingredients writes only that reader's own list. Reading the book is free and does not use the extract quota. No household mode, no shared list, no new extractor.

## Private family cookbooks (1.6)
Invite-only cookbooks on the Recipes tab Families shelf. A member sees a snapshot, not the author's recording. Starting a family needs Samaan Pro or a grandfathered account; joining is free. Saving a local copy stays private (`.url`, Community flag off) so it does not publish to the Community book. This is not household mode: no shared pantry, no shared list. See `docs/family-cookbooks.md`.


## Why this approach
- Native, not hybrid. People open it at the stove and at the store. It has to feel fast and quiet.
- Spoken first. Families pass recipes on by talking, so capture starts with a recording, not a form.
- Culturally specific by design. Starting broad and localizing later produces a generic app that impresses no one. Starting specific produces a product with a voice.
- Small surface area, deep loop. One thing done correctly beats five things done partially.


## Success criteria
What "this worked" looks like, for this project specifically:

- 500 weekly active users within 12 months of public launch
- Average user opens it twice a week or more
- At least 50 users who would be visibly upset if it shut down
- Portfolio credibility that makes the next Samaan Technologies product easier to take seriously
- Small, honest revenue from a paid tier. Not a VC-scale outcome.

This is a product meant to be loved by a small audience, not scaled to millions.


## v2: household mode
Household sharing is designed into the data model from day one but is not shipped at launch. Conditions for turning it on:

- 500+ weekly active users on v1
- 30%+ of active users ask to share with a partner or roommate
- Bidirectional sync is stable in production

Until those conditions are met, household mode stays off the roadmap. The Community book and private family cookbooks are not household mode.


## Non-negotiables
- Andaza stays andaza. Never guess a number the speaker didn't say, and keep their words with the recipe.
- Every recipe is private until its owner shares it. Recordings and transcripts never go on a public card.
- Marking an item bought must restock pantry. No lying to the user. Do not restore ReorderView.
- Pantry and shopping list are one loop, not two separate features.
- Sync must work bidirectionally.
- No feature ships unless it advances the core loop.
