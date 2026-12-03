# aoc-st-base

A reusable Pharo 13 toolkit and base image for solving [Advent of Code](https://adventofcode.com/) problems.

The project contains:

- input loading, normalization, parsing, and optional authenticated downloading;
- dense and sparse two-dimensional grids;
- BFS, Dijkstra, A*, flood fill, connected components, and topological sorting;
- cycle detection and fast-forwarding for long simulations;
- interval sets, union-find, priority queues, and combinatorics;
- geometry, lattice-polygon, modular-arithmetic, and integer-equation helpers;
- timed solution execution, reusable SUnit support, project scaffolding, and AoC OCR;
- small extensions to common Pharo collection and geometry classes.

The repository is intended for a full Pharo 13 image. The working base image used with this checkout is normally located at:

```text
~/Documents/Pharo/images/AoC - Base/AoC - Base.image
```

## Contents

- [Installation](#installation)
- [Typical workflow](#typical-workflow)
- [Which utility should I use?](#which-utility-should-i-use)
- [Input and parsing](#input-and-parsing)
- [Dense and sparse grids](#dense-and-sparse-grids)
- [Directions and geometry](#directions-and-geometry)
- [Graph and path search](#graph-and-path-search)
- [Simulation and collection data structures](#simulation-and-collection-data-structures)
- [Combinatorics and mathematics](#combinatorics-and-mathematics)
- [Running and testing solutions](#running-and-testing-solutions)
- [Code generation](#code-generation)
- [OCR](#ocr)
- [Core class extensions](#core-class-extensions)
- [Tests](#tests)
- [Important conventions and limitations](#important-conventions-and-limitations)

## Installation

### Load the default package from GitHub

```smalltalk
Metacello new
  baseline: 'AoCBase';
  repository: 'github://joeygibson/aoc-st-base:main';
  onConflictUseIncoming;
  load.
```

The default group loads:

- `AoC-Base`;
- the pinned `Containers-Array2D` package required by the legacy `CTNewArray2D` helpers.

### Load the toolkit and its tests

```smalltalk
Metacello new
  baseline: 'AoCBase';
  repository: 'github://joeygibson/aoc-st-base:main';
  onConflictUseIncoming;
  load: 'Tests'.
```

### Load from a local clone

The Tonel repository is the root of this checkout, not an `src` subdirectory:

```smalltalk
Metacello new
  baseline: 'AoCBase';
  repository: 'tonel:///Users/you/Projects/aoc-st-base';
  onConflictUseIncoming;
  load.
```

### Requirements

- Pharo 13
- A full image when using `AoCCodeCreator` (Spec) or `AoCInputDownloader` (Zinc)
- Network access only when downloading input
- `AOC_SESSION` in the process environment only when using authenticated downloads

## Typical workflow

### 1. Generate a day

```smalltalk
AoCCodeCreator open
```

The creator asks for:

- **Path** — the parent directory under which yearly projects live;
- **Year** — used in package, class, and project-directory names;
- **Day** — from 1 through 25.

For year `2025`, day `3`, and path `/Users/you/Projects`, it creates:

```text
Package:       AoC2025
Test package:  AoC2025-Tests
Class:         AoC2025Day03
Test class:    AoC2025Day03Test
Input folder:  /Users/you/Projects/adventofcode2025/day03
```

The generated tests expect:

```text
input0.txt   sample input
input1.txt   real input
```

Generated tests call `part1:` and `part2:` on the solver and use `AoCRunner` for timing.

### 2. Implement the solver

The creator adds `part1: lines` and `part2: lines` stubs, each returning `0`, in the `solving` protocol. Replace these bodies with your solutions, for example:

```smalltalk
AoC2025Day03 >> part1: lines

  ^ lines sum: [ :line | line asInteger ]
```

### 3. Assert known answers

Generated tests initially expect `0`. Replace that value with the known answer, or write a compact parameterized test:

```smalltalk
AoC2025Day03Test >> testPart1WithRealData

  self
    assertPart: 1
    file: 'input1.txt'
    expected: 123456
```

## Which utility should I use?

| Problem shape | Recommended utility |
| --- | --- |
| Read text, lines, sections, or numbers | `AoCInput` |
| Split collections, count values, or make sliding windows | `AoCParsing` |
| Download and cache puzzle input | `AoCInputDownloader` |
| Fixed rectangular map | `AoCGrid` |
| Infinite or mostly-empty map | `AoCSparseGrid` |
| Unweighted shortest path | `AoCGraphSearch` BFS |
| Weighted shortest path | `AoCGraphSearch` Dijkstra |
| Grid path with a useful heuristic | `AStarSolver` |
| Reachable region | `floodFillFrom:neighbors:` |
| Separate graph regions | `connectedComponentsOf:neighbors:` |
| Dependency ordering | `topologicalSort:dependencies:` |
| Billions of deterministic simulation steps | `AoCCycleDetector` |
| Merge, subtract, or intersect integer ranges | `AoCIntervalSet` |
| Dynamic connectivity | `AoCDisjointSet` |
| Repeated minimum-priority removal | `AoCPriorityQueue` |
| Compass movement and turns | `AoCDirection` |
| Polygon area or Pick's theorem | `AoCGeometry` |
| Combinations, permutations, subsets | `AoCCombinatorics` |
| CRT, modular arithmetic, factors, integer roots | `AoCMath` |
| Time a part and retain its answer | `AoCRunner` |
| Decode a six-row visual answer | `AoCOCR` |
| Repeatedly read a finite pattern | `CyclicReader` |

## Input and parsing

### `AoCInput`

Use `AoCInput` when solution code needs different views of the same input. It is independent of SUnit and can be created from a string or file.

```smalltalk
input := AoCInput fromFile: '/tmp/input.txt' asFileReference.

input text.                 "Raw text"
input lines.                "Trailing empty lines removed"
input nonEmptyLines.        "Blank lines removed"
input sections.             "Strings split at blank lines"
input integers.             "All signed integers in the text"
input integerLines.         "Signed integers found on each line"
input commaSeparatedIntegers.
input source.               "FileReference, or nil for fromString:"
```

Create an input directly:

```smalltalk
input := AoCInput fromString: 'x=-12, y=30'.
input integers.             "#(-12 30)"
```

Line endings are normalized when producing sections, so LF, CRLF, and CR inputs work consistently. A section separator is a truly empty line; a line containing spaces is not treated as blank.

#### Grid views

```smalltalk
characters := (AoCInput fromString: 'ab', String lf, 'cd') characterGrid.
characters at: 2 @ 1.      "$b"

numbers := (AoCInput fromString: '12', String lf, '34') integerGrid.
numbers at: 2 @ 2.         "4"
```

`characterGrid` and `integerGrid` return `AoCGrid` instances.

### `AoCParsing`

`AoCParsing` contains operations that are useful but too broadly named to add safely to Pharo's core classes.

#### Signed integers

```smalltalk
AoCParsing extractSignedIntegersFrom: 'x=-4, y=19'.
"an OrderedCollection(-4 19)"
```

#### Words and whitespace

```smalltalk
AoCParsing splitAtWhitespace: '  alpha  beta '.
"#('alpha' 'beta')"

AoCParsing wordsFrom: 'move north-12, then east'.
"#('move' 'north' 'then' 'east')"
```

`wordsFrom:` recognizes alphabetic words. It deliberately excludes digits and punctuation.

#### Sliding windows and adjacent pairs

```smalltalk
AoCParsing windowsOfSize: 3 in: #(1 2 3 4).
"#(#(1 2 3) #(2 3 4))"

AoCParsing adjacentPairsOf: #(10 20 30).
"#(#(10 20) #(20 30))"
```

A window size must be positive. A size larger than the collection returns an empty array.

#### Split on a predicate

```smalltalk
AoCParsing
  split: #(1 0 2 3 0 4)
  when: [ :each | each = 0 ].
"#(#(1) #(2 3) #(4))"
```

Leading, trailing, or repeated separators produce empty groups. This is useful when empty sections are meaningful.

#### Frequencies

```smalltalk
AoCParsing frequenciesOf: 'abaca'.
"a Dictionary($a->3 $b->1 $c->1)"
```

For many ordinary counting problems, Pharo's `Bag` is also a good choice. Use `frequenciesOf:` when you specifically want a dictionary.

### `AoCInputDownloader`

Use the downloader when you want to populate `input1.txt` without copying it from the browser.

Export the session cookie before starting Pharo:

```bash
export AOC_SESSION='your-session-cookie-value'
```

Then:

```smalltalk
downloader := AoCInputDownloader fromEnvironment.
input := downloader
  downloadYear: 2025
  day: 3
  under: FileLocator home / 'Projects'.
```

This writes to:

```text
~/Projects/adventofcode2025/day03/input1.txt
```

You can provide an exact destination instead:

```smalltalk
downloader
  downloadYear: 2025
  day: 3
  to: '/tmp/day03.txt' asFileReference.
```

Behavior and security notes:

- an existing destination is returned as an `AoCInput` without a network request;
- missing parent directories are created;
- the session is read from `AOC_SESSION`;
- the session is sent only in the HTTP `Cookie` header;
- this class never writes the session to disk or the repository;
- `userAgent:` can override the default user agent;
- Advent of Code errors and non-success responses raise an error.

## Dense and sparse grids

All grid points use `x @ y`, where:

- `x` is the column;
- `y` is the row;
- dense grid coordinates are one-based;
- `1 @ 1` is the upper-left cell;
- increasing `y` moves downward.

### `AoCGrid`

Use `AoCGrid` for a non-empty rectangular grid whose dimensions are reasonably small.

#### Construction

```smalltalk
grid := AoCGrid fromLines: #('abc' 'def').

grid width.              "3"
grid height.             "2"
grid at: 2 @ 1.          "$b"
```

Convert while parsing:

```smalltalk
grid := AoCGrid
  fromLines: #('12' '34')
  converter: [ :character | character asString asInteger ].
```

Allocate an initially nil-filled grid:

```smalltalk
grid := AoCGrid width: 10 height: 5.
grid at: 3 @ 2 put: $#.
```

Construction rejects empty input, non-positive dimensions, and rows of different widths.

#### Safe access and bounds

```smalltalk
grid includesPoint: 3 @ 2.

grid
  at: 100 @ 100
  ifAbsent: [ #outside ].
```

#### Rows, columns, and positions

```smalltalk
grid rowAt: 1.
grid columnAt: 2.
grid rowsAsStrings.
grid columnsAsStrings.
grid positions.
grid positionsMatching: [ :value | value = $# ].
```

`do:` enumerates values. Use `positions` or `positionsMatching:` when coordinates are required.

#### Neighbors and rays

```smalltalk
grid fourNeighborsOf: 2 @ 2.
grid eightNeighborsOf: 2 @ 2.
grid rayFrom: 1 @ 1 direction: 1 @ 0.
grid rayFrom: 1 @ 1 direction: AoCDirection east.
```

Neighbor methods omit points outside the grid. Rays exclude the starting point and continue until the grid boundary.

#### Wrapping

```smalltalk
grid wrappedPoint: 4 @ 3.
grid atWrapped: 4 @ 3.
```

Wrapping is toroidal in both dimensions and also works with zero or negative coordinates.

#### Transformations

```smalltalk
grid transposed.
grid rotatedLeft.
grid rotatedRight.
grid reflectedHorizontally.  "Reverse each row"
grid reflectedVertically.    "Reverse row order"
```

Each transformation returns a new `AoCGrid`.

Extract a rectangular pattern:

```smalltalk
small := grid subgridFrom: 2 @ 1 extent: 3 @ 2.
```

The origin and the complete extent must fit inside the source grid.

#### Rendering

```smalltalk
grid renderWith: [ :value | value asString ].
grid printWith: #asString.  "Alias for renderWith:"
```

Both methods return a multiline String; they do not write to Transcript.

#### Interoperability

```smalltalk
array2D := grid asCTArray2D.
```

Use this when an older solver or API expects `CTNewArray2D`.

### `AoCSparseGrid`

Use `AoCSparseGrid` for an unbounded or very large coordinate space where only a small number of cells differ from a default.

```smalltalk
grid := AoCSparseGrid default: '.'.
grid at: 1000 @ -200 put: '#'.

grid at: 0 @ 0.                   "'.'"
grid at: 1000 @ -200.             "'#'"
grid includesExplicitPoint: 0 @ 0. "false"
grid includesExplicitPoint: 1000 @ -200. "true"
```

Writing the default removes explicit storage:

```smalltalk
grid at: 1000 @ -200 put: '.'.
grid isEmpty.                     "true"
```

Useful methods:

```smalltalk
grid points.                      "Explicitly stored coordinates"
grid positionsMatching: [ :value | value = '#' ].
grid size.                        "Number of explicit cells"
grid defaultValue.
grid bounds.                      "Rectangle or nil"
grid fourNeighborsOf: 10 @ 10.   "Unbounded neighbors"
grid eightNeighborsOf: 10 @ 10.
grid renderWith: #asString.       "Renders the current bounds"
```

`at:ifAbsent:` checks explicit storage rather than returning the default. Use `at:` when you want default-value semantics.

### Legacy grid parsing in `AoCBase`

`AoCBase` supports three grid representations:

```smalltalk
base := AoCBase new.

base parseToAoCGridAsStrings: lines.   "AoCGrid"
base parseToGridAsStrings: lines.      "CTNewArray2D"
base parseToDictGridAsStrings: lines.  "Dictionary keyed by Point"
```

Integer variants and converter variants are also available:

```smalltalk
base parseToAoCGridAsIntegers: lines.
base parseToGridAsIntegers: lines.
base parseToDictGridAsIntegers: lines.

base
  parseToAoCGrid: lines
  withConverter: [ :character | ... ].
```

Use `AoCGrid` for new code, `CTNewArray2D` for compatibility, and dictionary grids for irregular input or when empty input should naturally produce an empty map.

Find the first matching cell in a `CTNewArray2D`-compatible grid:

```smalltalk
base find: '#' inGrid: grid.
```

It returns a Point or `nil`.

## Directions and geometry

### `AoCDirection`

`AoCDirection` models the four cardinal directions using screen/grid coordinates.

```smalltalk
north := AoCDirection north.  "offset 0 @ -1"
east := AoCDirection east.    "offset 1 @ 0"
south := AoCDirection south.  "offset 0 @ 1"
west := AoCDirection west.    "offset -1 @ 0"
```

Parse common direction characters:

```smalltalk
AoCDirection fromCharacter: $^.  "north"
AoCDirection fromCharacter: $R.  "east"
AoCDirection fromCharacter: $v.  "south"
AoCDirection fromCharacter: $L.  "west"
```

Accepted aliases include `N/U/^`, `S/D/v`, `E/R/>`, and `W/L/<`.

Turn and move:

```smalltalk
direction := AoCDirection north.
direction turnLeft.               "west"
direction turnRight.              "east"
direction opposite.               "south"
direction moveFrom: 5 @ 5.        "5 @ 4"
direction move: 3 from: 5 @ 5.   "5 @ 2"
direction offset.
direction name.
```

### `AoCGeometry`

#### Polygon area

Points must be in boundary order. Do not repeat the first point at the end.

```smalltalk
square := { 0 @ 0. 2 @ 0. 2 @ 2. 0 @ 2 }.

AoCGeometry twicePolygonArea: square.  "8"
AoCGeometry polygonArea: square.       "4"
AoCGeometry perimeterOf: square.       "8"
```

`polygonArea:` uses the shoelace formula and can return a Fraction for half-unit areas.

#### Lattice polygons and Pick's theorem

```smalltalk
AoCGeometry boundaryLatticePointsOf: square. "8"
AoCGeometry latticeInteriorOf: square.       "1"
```

`boundaryLatticePointsOf:` works for horizontal, vertical, and diagonal integer-coordinate edges. `latticeInteriorOf:` applies Pick's theorem and assumes a simple lattice polygon.

#### Bounds and normalization

```smalltalk
AoCGeometry boundingRectangleOf: { 5 @ 8. 9 @ 3 }.
AoCGeometry normalizedPoints: { 5 @ 8. 9 @ 3 }.
```

Normalization subtracts the bounding rectangle's origin so the smallest x and y become zero.

#### Orthogonal lines

```smalltalk
AoCGeometry orthogonalPointsFrom: 2 @ 1 to: 2 @ 4.
"2@1, 2@2, 2@3, 2@4"
```

An error is raised if both coordinates change.

## Graph and path search

### Choosing a search algorithm

- **BFS** — unweighted edges or every edge costs one.
- **Dijkstra** — non-negative weighted edges and no useful heuristic.
- **A\*** — grid-like search with a lower-bound heuristic such as Manhattan distance.
- **Flood fill** — you only need the reachable set.

### `AoCGraphSearch` breadth-first search

```smalltalk
graph := Dictionary newFrom: {
  #a -> #(b c).
  #b -> #(d).
  #c -> #(d).
  #d -> #() }.

result := AoCGraphSearch
  breadthFirstFrom: #a
  neighbors: [ :node | graph at: node ].

result distanceTo: #d.  "2"
result pathTo: #d.      "#(#a #b #d), or another equally short path"
result reached: #d.
result reachableNodes.
result distances.
result predecessors.
```

Stop once a goal is removed from the queue:

```smalltalk
result := AoCGraphSearch
  breadthFirstFrom: start
  neighbors: [ :node | ... ]
  goal: [ :node | node = destination ].
```

When goal-directed search stops early, the distance map is intentionally incomplete.

Get only distances or reachable nodes:

```smalltalk
AoCGraphSearch distancesFrom: start neighbors: neighborBlock.
AoCGraphSearch floodFillFrom: start neighbors: neighborBlock.
```

### Dijkstra

The cost block receives `from` and `to`. Costs must be non-negative.

```smalltalk
result := AoCGraphSearch
  dijkstraFrom: start
  neighbors: [ :node | graph neighborsOf: node ]
  cost: [ :from :to | graph costFrom: from to: to ].

result distanceTo: destination.
result pathTo: destination.
```

Goal-directed variant:

```smalltalk
result := AoCGraphSearch
  dijkstraFrom: start
  neighbors: neighborBlock
  cost: costBlock
  goal: [ :node | node = destination ].
```

Internally, Dijkstra uses `AoCPriorityQueue` and ignores stale entries rather than requiring decrease-key support.

### Connected components

```smalltalk
components := AoCGraphSearch
  connectedComponentsOf: allNodes
  neighbors: [ :node | graph neighborsOf: node ].
```

The result is an Array of Sets. Neighbor relationships should describe an undirected graph if you want ordinary undirected connected components.

### Topological sort

The dependency block returns each node's prerequisites:

```smalltalk
dependencies := Dictionary newFrom: {
  #parse -> #().
  #solve -> #(parse).
  #print -> #(solve) }.

order := AoCGraphSearch
  topologicalSort: #(parse solve print)
  dependencies: [ :node | dependencies at: node ].
"#(#parse #solve #print)"
```

Dependencies outside the supplied node collection are ignored. Cycles raise an error. The ordering of simultaneously-ready nodes is not guaranteed.

### `AoCSearchResult`

Search methods return `AoCSearchResult`:

```smalltalk
result start.
result distances.
result predecessors.
result reached: node.
result distanceTo: node.   "Float infinity when unreachable"
result pathTo: node.       "Empty Array when unreachable"
result reachableNodes.
```

Paths include both the start and destination.

### `AStarSolver`

`AStarSolver` works with a rectangular map that responds to `width`, `height`, and `at:` with a Point. Both `AoCGrid` and `CTNewArray2D` implement that protocol.

For new code, pass an `AoCGrid` directly:

```smalltalk
map := AoCGrid
  fromLines: #(
    '....'
    '.##.'
    '....')
  converter: #asString.

solver := AStarSolver
  withMap: map
  startPoint: 1 @ 1
  endPoint: 4 @ 3.

path := solver findShortestPath.
```

Defaults:

- four cardinal neighbors;
- unit step cost;
- Manhattan heuristic;
- both `'#'` and `$#` are walls;
- returned path includes start and end;
- no path returns an empty `OrderedCollection`;
- blocked or out-of-bounds endpoints raise an error.

Customize it when the puzzle has unusual movement:

```smalltalk
solver
  walkableBlock: [ :cellValue :point | cellValue ~= 'X' ];
  neighborsBlock: [ :point | point eightNeighbors ];
  stepCostBlock: [ :from :to | map atColumn: to x atRow: to y ];
  heuristicBlock: [ :from :to | 0 ].  "Dijkstra-like behavior"
```

Legacy `CTNewArray2D` maps continue to work:

```smalltalk
legacyMap := AoCBase new parseToGridAsStrings: lines.
solver := AStarSolver
  withMap: legacyMap
  startPoint: start
  endPoint: destination.
```

Step costs must not be negative. The heuristic should not overestimate the remaining cost if optimality is required.

### `AoCPriorityQueue`

Use this directly for best-first simulations or algorithms that repeatedly need the smallest priority.

```smalltalk
queue := AoCPriorityQueue new.
queue add: #slow priority: 10.
queue add: #fast priority: 1.

queue peek.             "#fast"
queue removeMin.        "#fast"
queue size.
queue isEmpty.
```

Entry-oriented methods return an Association whose key is the priority and value is the queued object:

```smalltalk
entry := queue removeMinEntry.
entry key.              "priority"
entry value.            "object"
```

Equal-priority ordering is unspecified. Updating priorities is normally implemented by adding a new entry and ignoring stale entries when removed.

## Simulation and collection data structures

### `AoCCycleDetector`

Use this when a deterministic simulation repeats a state and the requested iteration count is enormous.

```smalltalk
result := AoCCycleDetector
  run: 1000000000
  from: 0
  step: [ :state | state + 1 \\ 5 ]
  key: [ :state | state ].

result state.              "0"
result cycleStart.         "0"
result cycleLength.        "5"
result skippedIterations.  "Most of the billion steps"
```

If only the final state matters:

```smalltalk
final := AoCCycleDetector
  stateAfter: 1000000000
  from: initialState
  step: stepBlock
  key: keyBlock.
```

The key must completely describe all state that can affect future transitions. If two behaviorally different states share a key, fast-forwarding will produce an incorrect answer. Use a compact immutable key rather than retaining a large mutable simulation object.

If no cycle is encountered, `cycleStart` and `cycleLength` are `nil` and `skippedIterations` is zero.

### `AoCIntervalSet`

`AoCIntervalSet` stores normalized, non-overlapping inclusive intervals. It is especially useful for seed maps, sensor coverage, blocked coordinates, and range propagation.

```smalltalk
ranges := AoCIntervalSet new.
ranges addFrom: 1 to: 3.
ranges addFrom: 5 to: 8.
ranges addFrom: 4 to: 4.  "Merges adjacency"

ranges intervals.          "#(#(1 8))"
ranges includes: 6.        "true"
ranges isEmpty.            "false"
ranges totalSize.          "8"
```

`add:` accepts any interval-like collection with `first` and `last`:

```smalltalk
ranges add: (20 to: 30).
```

Remove a range, possibly splitting an interval:

```smalltalk
ranges removeFrom: 3 to: 6.
ranges intervals.          "#(#(1 2) #(7 8) #(20 30))"
```

Find internal gaps and intersections:

```smalltalk
ranges gaps.
overlap := ranges intersection: anotherIntervalSet.
```

Intervals are represented as two-element Arrays `{ lower. upper }`. Operations use `+ 1` and `- 1`, so this class is intended for discrete integer-like domains.

### `AoCDisjointSet`

This is union-find with path compression and union by rank. Use it for incremental connectivity, Kruskal-style algorithms, and tracking regions as edges appear.

```smalltalk
sets := AoCDisjointSet new.
sets union: #a with: #b.
sets union: #b with: #c.
sets add: #d.

sets connected: #a to: #c.  "true"
sets connected: #a to: #d.  "false"
sets componentSizeOf: #b.   "3"
sets components.             "Collection of Sets"
sets size.                   "Number of known elements"
```

`find:`, `union:with:`, and `connected:to:` automatically add previously unseen elements.

### `CyclicReader`

Use `CyclicReader` when instructions or patterns repeat forever.

```smalltalk
reader := CyclicReader on: 'LR'.
reader next.  "$L"
reader next.  "$R"
reader next.  "$L"
reader reset.
```

It accepts any non-empty sequenceable collection. Empty input raises an error.

## Combinatorics and mathematics

### `AoCCombinatorics`

#### Combinations

```smalltalk
AoCCombinatorics combinationsOfSize: 2 from: #(a b c).
"#(#(#a #b) #(#a #c) #(#b #c))"
```

For large result sets, avoid building the outer result collection:

```smalltalk
AoCCombinatorics
  combinationsOfSize: 3
  from: numbers
  do: [ :combination |
    combination sum = 2020 ifTrue: [ ... ] ].
```

A size of zero yields one empty combination. Negative sizes raise an error; sizes larger than the collection yield no results.

#### Permutations

```smalltalk
AoCCombinatorics permutationsOf: #(a b c).

AoCCombinatorics
  permutationsOf: items
  do: [ :permutation | ... ].
```

The block receives a fresh Array, so retaining it is safe.

#### Subsets and target-sum partitions

```smalltalk
AoCCombinatorics subsetsOf: #(1 2 3).
"8 subsets, including the empty set and full set"

AoCCombinatorics partitionsOf: #(1 2 3 4) withSum: 5.
"#(#(1 4) #(2 3))"
```

`partitionsOf:withSum:` finds subsets, not general integer partitions and not ordered groupings.

Combinatorial result counts grow exponentially or factorially. Prefer the `do:` APIs when you can stop early or process one result at a time.

### `AoCMath`

#### GCD and LCM over collections

```smalltalk
AoCMath gcdOf: #(18 24 30).  "6"
AoCMath lcmOf: #(4 6 10).    "60"
```

The empty GCD is `0`; the empty LCM is `1`.

#### Modular arithmetic

```smalltalk
AoCMath modularInverse: 3 modulo: 11.               "4"
AoCMath modularPower: 2 exponent: 10 modulus: 1000. "24"
```

Invalid moduli, negative exponents, and nonexistent inverses raise errors.

#### Chinese remainder theorem

Each congruence is `{ remainder. modulus }`:

```smalltalk
AoCMath chineseRemainder: #(#(2 3) #(3 5)).
"#(8 15), meaning x = 8 modulo 15"
```

Compatible non-coprime moduli are supported. Incompatible congruences raise an error.

#### Prime factors and integer roots

```smalltalk
AoCMath primeFactorsOf: 84.    "#(2 2 3 7)"
AoCMath integerSquareRoot: 99. "9"
```

`integerSquareRoot:` returns `floor(sqrt(n))` without converting the input to a Float, so it is safe for very large integers.

#### Sequences and distance

```smalltalk
AoCMath triangularNumber: 10. "55"

AoCMath
  manhattanDistanceBetween: #(1 2 3)
  and: #(4 0 3).              "5"
```

Coordinate collections must have the same size.

#### Integer 2x2 systems

Solve:

```text
a*x + b*y = e
c*x + d*y = f
```

with:

```smalltalk
AoCMath
  solveInteger2x2A: 2
  b: 1
  c: 1
  d: -1
  rightHandSide: #(7 2).
"#(3 1)"
```

The result is `{ x. y }`. Singular systems and systems without an integral solution return `nil`.

#### Extended GCD

```smalltalk
AoCMath extendedGcd: 30 with: 12.
"{gcd. coefficientFor30. coefficientFor12}"
```

## Running and testing solutions

### `AoCRunner` and `AoCRunResult`

Use `AoCRunner` when you want timing without embedding Transcript writes into the solver.

By convention, part `n` invokes `partn:`:

```smalltalk
result := AoCRunner
  run: solver
  part: 1
  input: inputLines.
```

Invoke a nonstandard selector:

```smalltalk
result := AoCRunner
  run: solver
  selector: #solvePartOne:
  part: 1
  input: inputLines.
```

Time an arbitrary block:

```smalltalk
result := AoCRunner runBlock: [ expensiveCalculation value ].
```

Inspect the result:

```smalltalk
result answer.
result duration.       "Duration"
result milliseconds.
result part.
result input.
result printString.    "Part 1: answer (N ms)"
```

`runBlock:` leaves `part` and `input` unset.

### `AoCBaseTest`

Subclass `AoCBaseTest` for day tests. A typical setup is:

```smalltalk
AoC2025Day03Test >> setUp

  super setUp.
  self day: '03'.
  self path: FileLocator home / 'Projects' / 'adventofcode2025'.
  inst := AoC2025Day03 new
```

Expected directory layout:

```text
<path>/day<day>/<file>
```

Useful methods:

```smalltalk
self inputForFile: 'input1.txt'.
self readInputFile: 'input1.txt' for: self day onPath: self path.
self readInputFileAsLines: 'input1.txt' for: self day onPath: self path.
self readInputFileAsSections: 'input1.txt' for: self day onPath: self path.
self sectionsFromContents: rawText.
```

Run and assert a part:

```smalltalk
runResult := self runPart: 1 file: 'input1.txt'.

self
  assertPart: 1
  file: 'input1.txt'
  expected: 123456.
```

Increase SUnit's time limit for an unusually slow test:

```smalltalk
self increaseTimeout: 30. "seconds"
```

## Code generation

### `AoCCodeCreator`

Open it with:

```smalltalk
AoCCodeCreator open
```

For each day it creates:

- a year package and year test package if needed;
- a year-qualified solver class, avoiding cross-year global-name collisions;
- a matching `AoCBaseTest` subclass;
- `part1: lines` and `part2: lines` solver stubs;
- sample and real-data tests for parts 1 and 2;
- the day input directory.

The four generated tests are:

```text
testPart1WithSample
testPart1WithRealData
testPart2WithSample
testPart2WithRealData
```

Both solver stubs are in the `solving` protocol and have minimal bodies:

```smalltalk
part1: lines

  ^ 0
```

`part2: lines` has the same body. Replace `^ 0` with your solution for each part.

The path field is the parent of yearly directories. For example, entering `/Users/you/Projects` and choosing 2025 produces `/Users/you/Projects/adventofcode2025`.

## OCR

### `AoCOCR`

Some AoC answers draw capital letters using `#` pixels. `AoCOCR` decodes the common six-row font when glyphs are separated by one or more blank columns.

```smalltalk
lines := #(
  '.##...##.'
  '#..#.#..#'
  '#..#.#..#'
  '####.#..#'
  '#..#.#..#'
  '#..#..##.').

AoCOCR decode: lines. "'AO'"
```

A multiline String is also accepted:

```smalltalk
AoCOCR decode: renderedString.
```

Built-in glyphs:

```text
A B C D E F G H I J K L O P R S U Y Z
```

Unknown glyphs decode as `?`. Register puzzle-specific glyphs with:

```smalltalk
AoCOCR
  register: $X
  pattern: #(
    '#..#'
    '#..#'
    '.##.'
    '.##.'
    '#..#'
    '#..#').
```

`AoCOCR reset` discards custom registrations and lazily restores the built-in table on the next decode.

## Core class extensions

These methods are convenience extensions installed by `AoC-Base`. Prefer the namespaced utility classes for new, broadly named operations; extensions are listed here so their behavior is explicit.

### `String`

#### `extractAllNumbers`

```smalltalk
'position=-12,7 and 99' extractAllNumbers.
"an OrderedCollection(-12 7 99)"
```

Extracts signed decimal integers in textual order.

### `Point`

```smalltalk
(1 @ 2) manhattanDistanceTo: 4 @ 6. "7"
(0 @ 0) euclideanDistanceTo: 1 @ 1. "sqrt(2), not truncated"
(3 @ 4) isWithinWidth: 10 height: 8.
(0 @ 0) pointsOnLineTo: 3 @ 2.      "Bresenham-style line, inclusive"
```

`pointsOnLineTo:` requires integer coordinates.

### `Rectangle`

```smalltalk
(2 @ 3 corner: 5 @ 7) inclusiveArea.
```

Use `inclusiveArea` when rectangle endpoints represent included integer coordinates. It computes `(width + 1) * (height + 1)`.

### `SequenceableCollection`

#### Cartesian products of a fixed length

```smalltalk
#(L R) cartesianProductOfLength: 2.
"#(#(#L #L) #(#L #R) #(#R #L) #(#R #R))"

'ab' cartesianProductOfLength: 0.
"#(#())"
```

Negative lengths raise an error. This eagerly allocates the complete product.

#### Unique index pairs

```smalltalk
#(a b c) uniquePairs.
"(a,b), (a,c), (b,c)"
```

The method returns pairs of positions, not unique values. Duplicate input values can therefore produce equal output pairs.

#### Prefix operations

```smalltalk
#(1 2 3 1) takeWhile: [ :each | each < 3 ]. "1 2"
#(1 2 3 1) dropWhile: [ :each | each < 3 ]. "3 1"
```

Both return `OrderedCollection`s.

### `OrderedCollection`

#### Find a position

```smalltalk
(OrderedCollection withAll: #(10 20 30))
  position: [ :each | each = 20 ].
"2; returns 0 when absent"
```

#### Swap two elements

```smalltalk
collection swapIndex: 2 withIndex: 5.
```

#### Swap two non-overlapping ranges

```smalltalk
collection := OrderedCollection withAll: #(1 2 3 4 5 6 7 8).
collection rotateFrom: 2 length: 3 to: 6.
"#(1 6 7 8 5 2 3 4)"
```

Despite the historical selector name, this swaps equal-length ranges rather than rotating one block through the collection. Invalid or overlapping ranges raise errors.

### `Set`

```smalltalk
key := aSet canonicalKey.
```

`canonicalKey` returns a copy suitable for use as a dictionary key without requiring elements to be sortable. Do not mutate objects contained in the key if their equality or hash depends on that mutable state.

### `CTNewArray2D`

```smalltalk
grid selectKeysForValuesMatching: [ :value | value = '#' ].
```

Returns an `OrderedCollection` of matching `x @ y` coordinates.

### `AoCBase>>memoize:`

Memoize a one-argument block:

```smalltalk
base := AoCBase new.
square := base memoize: [ :number | number squared ].
square value: 12.
```

Each call to `memoize:` owns an independent dictionary. Arguments are dictionary keys, so mutable keys should not be changed after use. The memoizer is not synchronized for concurrent access.

## Tests

The `Tests` Metacello group loads `AoC-Base-Tests`. The current suite covers grids, search, cycle detection, intervals, collections, parsing, math, OCR, runners, downloader caching, and the base test harness.

Run individual suites:

```smalltalk
AoCBaseUtilitiesTest suite run.
AoCAdvancedCollectionsTest suite run.
AoCAlgorithmsMathTest suite run.
AoCInputWorkflowTest suite run.
AoCBaseHarnessTest suite run.
AoCCodeCreatorTest suite run.
```

Run every test class in the package:

```smalltalk
classes := TestCase allSubclasses select: [ :each |
  each package name = 'AoC-Base-Tests' ].

suite := TestSuite named: 'AoC-Base-Tests'.
classes do: [ :each | suite addTest: each suite ].
suite run.
```

There are currently 42 tests.

## Important conventions and limitations

- The toolkit targets Pharo 13.
- Dense grids are one-based with `1 @ 1` at the upper left.
- `AoCSparseGrid` is unbounded; its bounds describe only explicit cells.
- `AoCGraphSearch` accepts arbitrary hashable nodes. Avoid mutating nodes while they are dictionary or set keys.
- BFS assumes unit edge cost.
- Dijkstra and A* reject negative costs.
- A* optimality depends on an admissible heuristic.
- `AStarSolver` accepts both `AoCGrid` and `CTNewArray2D`; custom maps need `width`, `height`, and `at:` with a Point.
- Cycle detection is only correct when the key captures every state component that affects future transitions.
- Interval sets represent inclusive discrete ranges.
- Combinatoric operations can allocate enormous result sets; use block APIs where available.
- Polygon helpers assume vertices are ordered around a simple polygon.
- OCR supports the common six-row font and returns `?` for unknown patterns.
- Downloader integration depends on Advent of Code's current HTTP behavior and is intentionally not exercised by live requests in the automated suite.
- Never commit `AOC_SESSION`, downloaded private input if you do not want it public, or other credentials.
