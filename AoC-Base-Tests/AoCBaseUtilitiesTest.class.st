Class {
	#name : 'AoCBaseUtilitiesTest',
	#superclass : 'TestCase',
	#instVars : [
		'base'
	],
	#category : 'AoC-Base-Tests',
	#package : 'AoC-Base-Tests'
}

{ #category : 'running' }
AoCBaseUtilitiesTest >> setUp [

	super setUp.
	base := AoCBase new
]

{ #category : 'tests - path finding' }
AoCBaseUtilitiesTest >> testAStarFindsPath [

	| grid path |
	grid := base parseToGridAsStrings: #('...' '.#.' '...').
	path := (AStarSolver
		withMap: grid
		startPoint: 1 @ 1
		endPoint: 3 @ 3) findShortestPath.

	self assert: path first equals: 1 @ 1.
	self assert: path last equals: 3 @ 3.
	self assert: path size equals: 5
]

{ #category : 'tests - path finding' }
AoCBaseUtilitiesTest >> testAStarAcceptsAoCGrid [

	| grid path |
	grid := AoCGrid fromLines: #('...' '.#.' '...') converter: #asString.
	path := (AStarSolver
		withMap: grid
		startPoint: 1 @ 1
		endPoint: 3 @ 3) findShortestPath.

	self assert: path first equals: 1 @ 1.
	self assert: path last equals: 3 @ 3.
	self assert: path size equals: 5
]

{ #category : 'tests - path finding' }
AoCBaseUtilitiesTest >> testAStarRejectsBlockedEndpoints [

	| grid solver |
	grid := base parseToGridAsStrings: #('#.').
	solver := AStarSolver
		withMap: grid
		startPoint: 1 @ 1
		endPoint: 2 @ 1.

	self should: [ solver findShortestPath ] raise: Error
]

{ #category : 'tests - path finding' }
AoCBaseUtilitiesTest >> testAStarSupportsCustomWalkability [

	| grid solver path |
	grid := base parseToGridAsStrings: #('X.').
	solver := AStarSolver
		withMap: grid
		startPoint: 1 @ 1
		endPoint: 2 @ 1.
	solver walkableBlock: [ :value :point | true ].
	path := solver findShortestPath.

	self assert: path asArray equals: { 1 @ 1. 2 @ 1 }
]

{ #category : 'tests - collections' }
AoCBaseUtilitiesTest >> testCanonicalSetKeyDoesNotRequireSortableElements [

	| original key |
	original := Set with: 1 with: 'one'.
	key := original canonicalKey.

	self assert: key equals: original.
	self deny: key identicalTo: original.
	original add: 2.
	self deny: (key includes: 2)
]

{ #category : 'tests - collections' }
AoCBaseUtilitiesTest >> testCartesianProductHandlesZeroAndStrings [

	self
		assert: ('ab' cartesianProductOfLength: 0)
		equals: { #() }.
	self
		assert: ('ab' cartesianProductOfLength: 1)
		equals: { { $a }. { $b } }.
	self
		assert: ('ab' cartesianProductOfLength: 2)
		equals: {
			{ $a. $a }.
			{ $a. $b }.
			{ $b. $a }.
			{ $b. $b } }
]

{ #category : 'tests - collections' }
AoCBaseUtilitiesTest >> testCartesianProductRejectsNegativeLength [

	self
		should: [ #(a b) cartesianProductOfLength: -1 ]
		raise: Error
]

{ #category : 'tests - streams' }
AoCBaseUtilitiesTest >> testCyclicReaderRejectsEmptyCollection [

	self should: [ CyclicReader on: '' ] raise: Error
]

{ #category : 'tests - streams' }
AoCBaseUtilitiesTest >> testCyclicReaderRepeatsAndResets [

	| reader |
	reader := CyclicReader on: 'ab'.
	self assert: reader next equals: $a.
	self assert: reader next equals: $b.
	self assert: reader next equals: $a.
	reader reset.
	self assert: reader next equals: $a
]

{ #category : 'tests - collections' }
AoCBaseUtilitiesTest >> testDropAndTakeWhile [

	self
		assert: (#(1 2 3 1) takeWhile: [ :each | each < 3 ]) asArray
		equals: #(1 2).
	self
		assert: (#(1 2 3 1) dropWhile: [ :each | each < 3 ]) asArray
		equals: #(3 1)
]

{ #category : 'tests - points' }
AoCBaseUtilitiesTest >> testEuclideanDistanceIsNotTruncated [

	| distance |
	distance := 0 @ 0 euclideanDistanceTo: 1 @ 1.

	self assert: (distance closeTo: 2 sqrt)
]

{ #category : 'tests - grids' }
AoCBaseUtilitiesTest >> testFindReturnsFirstMatch [

	| grid |
	grid := base parseToGridAsStrings: #('XX').

	self assert: (base find: 'X' inGrid: grid) equals: 1 @ 1
]

{ #category : 'tests - memoization' }
AoCBaseUtilitiesTest >> testMemoizedBlocksHaveIndependentCaches [

	| increment double |
	increment := base memoize: [ :number | number + 1 ].
	double := base memoize: [ :number | number * 2 ].

	self assert: (double value: 2) equals: 4.
	self assert: (increment value: 2) equals: 3
]

{ #category : 'tests - grids' }
AoCBaseUtilitiesTest >> testParseEmptyGrids [

	| dictionaryGrid |
	dictionaryGrid := base parseToDictGridAsStrings: #().

	self assert: dictionaryGrid isEmpty.
	self
		should: [ base parseToGridAsStrings: #() ]
		raise: Error
]

{ #category : 'tests - grids' }
AoCBaseUtilitiesTest >> testParseGridRejectsRowsWithDifferentWidths [

	self
		should: [ base parseToGridAsStrings: #('ab' 'c') ]
		raise: Error
]

{ #category : 'tests - points' }
AoCBaseUtilitiesTest >> testPointsOnLineRequiresIntegerCoordinates [

	self
		should: [ 0.5 @ 0 pointsOnLineTo: 2 @ 0 ]
		raise: Error
]

{ #category : 'tests - collections' }
AoCBaseUtilitiesTest >> testRotateRejectsOverlappingRanges [

	| collection |
	collection := OrderedCollection withAll: #(1 2 3 4 5).

	self
		should: [ collection rotateFrom: 2 length: 3 to: 3 ]
		raise: Error
]

{ #category : 'tests - collections' }
AoCBaseUtilitiesTest >> testRotateSwapsNonOverlappingRanges [

	| collection |
	collection := OrderedCollection withAll: #(1 2 3 4 5 6 7 8).
	collection rotateFrom: 2 length: 3 to: 6.

	self assert: collection asArray equals: #(1 6 7 8 5 2 3 4)
]

{ #category : 'tests - input' }
AoCBaseUtilitiesTest >> testSectionsHandleCrLf [

	| contents sections |
	contents := 'first' , String cr , String lf , String cr ,
		String lf , 'second'.
	sections := AoCBaseTest new sectionsFromContents: contents.

	self assert: sections asArray equals: #('first' 'second')
]
