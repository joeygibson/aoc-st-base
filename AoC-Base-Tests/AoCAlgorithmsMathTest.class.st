Class {
	#name : 'AoCAlgorithmsMathTest',
	#superclass : 'TestCase',
	#category : 'AoC-Base-Tests',
	#package : 'AoC-Base-Tests'
}

{ #category : 'tests - graph search' }
AoCAlgorithmsMathTest >> testBreadthFirstSearch [

	| graph result |
	graph := Dictionary newFrom: {
		#a -> #(b c).
		#b -> #(d).
		#c -> #(d).
		#d -> #() }.
	result := AoCGraphSearch
		breadthFirstFrom: #a
		neighbors: [ :node | graph at: node ].
	self assert: (result distanceTo: #d) equals: 2.
	self assert: (result pathTo: #d) first equals: #a.
	self assert: (result pathTo: #d) last equals: #d
]

{ #category : 'tests - cycles' }
AoCAlgorithmsMathTest >> testCycleDetectionFastForwards [

	| result |
	result := AoCCycleDetector
		run: 1000000000
		from: 0
		step: [ :state | state + 1 \\ 5 ]
		key: [ :state | state ].
	self assert: result state equals: 0.
	self assert: result cycleLength equals: 5.
	self assert: result skippedIterations > 0
]

{ #category : 'tests - directions' }
AoCAlgorithmsMathTest >> testDirections [

	| north |
	north := AoCDirection fromCharacter: $^.
	self assert: north turnRight equals: AoCDirection east.
	self assert: north turnLeft equals: AoCDirection west.
	self assert: (north move: 3 from: 5 @ 5) equals: 5 @ 2.
	self assert: north opposite equals: AoCDirection south
]

{ #category : 'tests - graph search' }
AoCAlgorithmsMathTest >> testDijkstraSearch [

	| edges result |
	edges := Dictionary newFrom: {
		#a -> { #b -> 5. #c -> 1 }.
		#b -> #().
		#c -> { #b -> 2 } }.
	result := AoCGraphSearch
		dijkstraFrom: #a
		neighbors: [ :node | (edges at: node) collect: #key ]
		cost: [ :from :to |
			((edges at: from) detect: [ :edge | edge key = to ]) value ].
	self assert: (result distanceTo: #b) equals: 3.
	self assert: (result pathTo: #b) equals: #(a c b)
]

{ #category : 'tests - geometry' }
AoCAlgorithmsMathTest >> testGeometry [

	| square |
	square := { 0 @ 0. 2 @ 0. 2 @ 2. 0 @ 2 }.
	self assert: (AoCGeometry polygonArea: square) equals: 4.
	self assert: (AoCGeometry boundaryLatticePointsOf: square) equals: 8.
	self assert: (AoCGeometry latticeInteriorOf: square) equals: 1.
	self assert: (AoCGeometry boundingRectangleOf: square) equals: (0 @ 0 corner: 2 @ 2)
]

{ #category : 'tests - math' }
AoCAlgorithmsMathTest >> testIntegerMath [

	self assert: (AoCMath gcdOf: #(18 24 30)) equals: 6.
	self assert: (AoCMath lcmOf: #(4 6 10)) equals: 60.
	self assert: (AoCMath integerSquareRoot: 99) equals: 9.
	self assert: (AoCMath primeFactorsOf: 84) equals: #(2 2 3 7).
	self assert: (AoCMath triangularNumber: 10) equals: 55.
	self
		assert: (AoCMath manhattanDistanceBetween: #(1 2 3) and: #(4 0 3))
		equals: 5
]

{ #category : 'tests - math' }
AoCAlgorithmsMathTest >> testModularMathAndLinearEquations [

	self assert: (AoCMath modularInverse: 3 modulo: 11) equals: 4.
	self assert: (AoCMath modularPower: 2 exponent: 10 modulus: 1000) equals: 24.
	self
		assert: (AoCMath chineseRemainder: #(#(2 3) #(3 5)))
		equals: #(8 15).
	self
		assert: (AoCMath
			solveInteger2x2A: 2
			b: 1
			c: 1
			d: -1
			rightHandSide: #(7 2))
		equals: #(3 1)
]

{ #category : 'tests - graph search' }
AoCAlgorithmsMathTest >> testTopologicalSortAndComponents [

	| dependencies order components graph |
	dependencies := Dictionary newFrom: {
		#a -> #(). #b -> #(a). #c -> #(a). #d -> #(b c) }.
	order := AoCGraphSearch topologicalSort: #(a b c d) dependencies: [ :node |
		dependencies at: node ].
	self assert: order first equals: #a.
	self assert: order last equals: #d.
	graph := Dictionary newFrom: {
		1 -> #(2). 2 -> #(1). 3 -> #(4). 4 -> #(3) }.
	components := AoCGraphSearch connectedComponentsOf: #(1 2 3 4) neighbors: [ :node |
		graph at: node ].
	self assert: components size equals: 2
]
