# aoc-st-base

Pharo 13 code and utilities used as a base image for Advent of Code.

## Load from GitHub

```smalltalk
Metacello new
  baseline: 'AoCBase';
  repository: 'github://joeygibson/aoc-st-base:main';
  onConflictUseIncoming;
  load.
```

The default group loads `AoC-Base` and its pinned Array2D dependency. To load
the utility tests as well:

```smalltalk
Metacello new
  baseline: 'AoCBase';
  repository: 'github://joeygibson/aoc-st-base:main';
  onConflictUseIncoming;
  load: 'Tests'.
```

For an existing local clone, replace the repository URL with its Tonel URL,
for example:

```smalltalk
Metacello new
  baseline: 'AoCBase';
  repository: 'tonel:///path/to/aoc-st-base';
  onConflictUseIncoming;
  load.
```

Open the day/project generator with:

```smalltalk
AoCCodeCreator open
```
