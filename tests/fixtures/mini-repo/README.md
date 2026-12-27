# string_stats (mini-repo fixture)

A tiny Python utility library: statistical helpers for numeric lists and
simple text utilities.

> **Note:** this repository is a deliberate *test fixture* for the
> [open-source-contributor](https://github.com/open-source-contributor/open-source-contributor)
> skill. It contains one real, unreported bug so the workflow can be
> demonstrated end to end.

## Features

- `mean(values)` — arithmetic mean of a non-empty list of numbers.
- `median(values)` — median of numbers; correct for lists of any length.
- `longest_word(sentence)` — the longest word in a sentence.

## Usage

```python
from string_stats import mean, median, longest_word

mean([1, 2, 3])            # 2.0
median([3, 1, 2])          # 2
longest_word("the quick brown fox")  # "quick"
```

## Running the tests

```bash
python3 -m unittest discover
```
