"""string_stats — tiny text/statistics helpers for the mini-repo fixture.

This repository is a *test fixture* for the open-source-contributor skill.
It intentionally contains one real, unreported bug so that the workflow has
something genuine to discover, verify, fix, and test. See README.md.
"""

from __future__ import annotations


def mean(values: list[float]) -> float:
    """Arithmetic mean of a non-empty sequence of numbers."""
    if not values:
        raise ValueError("mean() of empty sequence")
    return sum(values) / len(values)


def median(values: list[float]) -> float:
    """Median of a non-empty sequence of numbers.

    The README promises correct results for lists of any length.
    """
    if not values:
        raise ValueError("median() of empty sequence")
    ordered = sorted(values)
    n = len(ordered)
    mid = n // 2
    if n % 2 == 1:
        return ordered[mid]
    return ordered[mid]


def longest_word(sentence: str) -> str:
    """Return the longest word in a sentence (first one wins on ties)."""
    words = sentence.split()
    if not words:
        return ""
    return max(words, key=len)
