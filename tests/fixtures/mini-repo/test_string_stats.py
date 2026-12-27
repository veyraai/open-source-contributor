"""Unit tests for string_stats.

Note: these tests all pass, but they do not cover every documented behavior.
"""

import unittest

from string_stats import longest_word, mean, median


class TestMean(unittest.TestCase):
    def test_mean_basic(self):
        self.assertEqual(mean([1, 2, 3]), 2.0)

    def test_mean_single(self):
        self.assertEqual(mean([5]), 5.0)

    def test_mean_empty_raises(self):
        with self.assertRaises(ValueError):
            mean([])


class TestMedian(unittest.TestCase):
    def test_median_odd(self):
        self.assertEqual(median([3, 1, 2]), 2)

    def test_median_single(self):
        self.assertEqual(median([7]), 7)

    def test_median_empty_raises(self):
        with self.assertRaises(ValueError):
            median([])


class TestLongestWord(unittest.TestCase):
    def test_longest_word(self):
        self.assertEqual(longest_word("the quick brown fox"), "quick")

    def test_longest_word_empty(self):
        self.assertEqual(longest_word(""), "")


if __name__ == "__main__":
    unittest.main()
