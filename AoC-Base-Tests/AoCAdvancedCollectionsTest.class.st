Class {
	#name : 'AoCAdvancedCollectionsTest',
	#superclass : 'TestCase',
	#category : 'AoC-Base-Tests',
	#package : 'AoC-Base-Tests'
}

{ #category : 'tests - grids' }
AoCAdvancedCollectionsTest >> testDenseGridAccessAndNeighbors [

	| grid |
	grid := AoCGrid fromLines: #('abc' 'def').
	self assert: (grid at: 2 @ 1) equals: $b.
	self assert: (grid fourNeighborsOf: 1 @ 1) asSet equals: (Set with: 2 @ 1 with: 1 @ 2).
	self assert: (grid rayFrom: 1 @ 1 direction: 1 @ 0) asArray equals: { 2 @ 1. 3 @ 1 }.
	self assert: (grid positionsMatching: [ :each | each = $e ]) asArray equals: { 2 @ 2 }.
	self assert: (grid atWrapped: 4 @ 3) equals: $a.
	self assert: (grid subgridFrom: 2 @ 1 extent: 2 @ 2) rowsAsStrings asArray equals: #('bc' 'ef')
]

{ #category : 'tests - grids' }
AoCAdvancedCollectionsTest >> testDenseGridTransformations [

	| grid |
	grid := AoCGrid fromLines: #('abc' 'def').
	self assert: grid rotatedRight rowsAsStrings asArray equals: #('da' 'eb' 'fc').
	self assert: grid rotatedLeft rowsAsStrings asArray equals: #('cf' 'be' 'ad').
	self assert: grid transposed rowsAsStrings asArray equals: #('ad' 'be' 'cf').
	self assert: grid reflectedHorizontally rowsAsStrings asArray equals: #('cba' 'fed').
	self assert: grid reflectedVertically rowsAsStrings asArray equals: #('def' 'abc')
]

{ #category : 'tests - disjoint sets' }
AoCAdvancedCollectionsTest >> testDisjointSet [

	| sets |
	sets := AoCDisjointSet new.
	sets union: #a with: #b.
	sets union: #b with: #c.
	sets add: #d.
	self assert: (sets connected: #a to: #c).
	self deny: (sets connected: #a to: #d).
	self assert: (sets componentSizeOf: #b) equals: 3.
	self assert: sets components size equals: 2
]

{ #category : 'tests - intervals' }
AoCAdvancedCollectionsTest >> testIntervalSetMergesRemovesAndIntersects [

	| intervals other intersection |
	intervals := AoCIntervalSet new.
	intervals addFrom: 1 to: 3; addFrom: 5 to: 8; addFrom: 4 to: 4.
	self assert: intervals intervals asArray equals: { { 1. 8 } }.
	intervals removeFrom: 3 to: 6.
	self assert: intervals intervals asArray equals: { { 1. 2 }. { 7. 8 } }.
	self assert: intervals totalSize equals: 4.
	self assert: intervals gaps equals: { { 3. 6 } }.
	other := AoCIntervalSet new addFrom: 2 to: 7.
	intersection := intervals intersection: other.
	self assert: intersection intervals asArray equals: { { 2. 2 }. { 7. 7 } }
]

{ #category : 'tests - combinatorics' }
AoCAdvancedCollectionsTest >> testCombinatorics [

	self
		assert: (AoCCombinatorics combinationsOfSize: 2 from: #(1 2 3))
		equals: #(#(1 2) #(1 3) #(2 3)).
	self assert: (AoCCombinatorics permutationsOf: #(1 2 3)) size equals: 6.
	self assert: (AoCCombinatorics subsetsOf: #(1 2 3)) size equals: 8.
	self
		assert: (AoCCombinatorics partitionsOf: #(1 2 3 4) withSum: 5) asSet
		equals: (Set with: #(1 4) with: #(2 3))
]

{ #category : 'tests - queues' }
AoCAdvancedCollectionsTest >> testPriorityQueue [

	| queue |
	queue := AoCPriorityQueue new.
	queue add: #third priority: 3.
	queue add: #first priority: 1.
	queue add: #second priority: 2.
	self assert: queue removeMin equals: #first.
	self assert: queue removeMin equals: #second.
	self assert: queue removeMin equals: #third.
	self assert: queue isEmpty
]

{ #category : 'tests - grids' }
AoCAdvancedCollectionsTest >> testSparseGrid [

	| grid |
	grid := AoCSparseGrid default: $..
	grid at: 2 @ 1 put: $#.
	grid at: 1 @ 2 put: $#.
	self assert: grid size equals: 2.
	self assert: (grid at: 1 @ 1) equals: $..
	self assert: (grid renderWith: #asString) equals: '.#' , String lf , '#.'.
	grid at: 2 @ 1 put: $..
	self deny: (grid includesExplicitPoint: 2 @ 1).
	self assert: grid bounds equals: (1 @ 2 corner: 1 @ 2)
]
