# synthetic-solidago

**License: synthetic, public domain (CC0).** Every couplet and lead below was written for this repo. It is not copied
from, paraphrased from or checked against any published key. Species names are real *Solidago* names (facts, not
copyrightable) but the characters used to separate them are simplified and **must not be used to identify a plant.**

What it's for: a tiny key (3 couplets, 4 names) so the GetCouplet slice, the web page and the iOS app have the same
rows to read in dev and tests. The design packet's fuller synthetic fixture (~100 taxa, trait matrix) replaces it.

| File | What |
|---|---|
| `up.sql` | Inserts the key `synthetic-solidago` (idempotent: deletes its own rows first) |
| `down.sql` | Removes the key's rows and nothing else |

Load / unload: `scripts/load-fixture synthetic-solidago` / `scripts/load-fixture --down synthetic-solidago`.
