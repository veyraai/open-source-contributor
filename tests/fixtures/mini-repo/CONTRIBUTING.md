# Contributing to string_stats (fixture)

Thanks for your interest in improving this tiny library.

## Ground rules

1. Every change must come with a unit test in `test_string_stats.py`.
2. Follow PEP 8; the project has no external dependencies.
3. Commit messages follow Conventional Commits, e.g. `fix: handle even-length
   median correctly`.
4. Run the full test suite before opening a PR:

   ```bash
   python3 -m unittest discover
   ```

## Reporting bugs

Open a GitHub issue with the input, the expected result, and the actual
result. Security-sensitive reports should go to the maintainers privately
first (see SECURITY.md in the parent project for the general practice).
