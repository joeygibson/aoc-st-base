"
AStarSolver finds a shortest path through a rectangular grid.
Neighbor generation, walkability, step cost, and the heuristic are configurable.
"
Class {
	#name : 'AStarSolver',
	#superclass : 'Object',
	#instVars : [
		'map',
		'startPoint',
		'endPoint',
		'walkableBlock',
		'neighborsBlock',
		'stepCostBlock',
		'heuristicBlock'
	],
	#category : 'AoC-Base',
	#package : 'AoC-Base'
}

{ #category : 'instance creation' }
AStarSolver class >> withMap: aMap startPoint: start endPoint: end [

	^ self new
		map: aMap;
		startPoint: start;
		endPoint: end;
		yourself
]

{ #category : 'accessing' }
AStarSolver >> endPoint [

	^ endPoint
]

{ #category : 'accessing' }
AStarSolver >> endPoint: anObject [

	endPoint := anObject
]

{ #category : 'executing' }
AStarSolver >> findShortestPath [

	| openSet closedSet cameFrom gScore fScore neighbors current
	  tentativeGScore stepCost |
	self validateEndpoints.

	openSet := OrderedCollection with: startPoint.
	closedSet := Set new.
	cameFrom := Dictionary new.
	gScore := Dictionary new.
	fScore := Dictionary new.

	gScore at: startPoint put: 0.
	fScore at: startPoint put: (self heuristicFrom: startPoint to: endPoint).

	[ openSet isNotEmpty ] whileTrue: [
		current := openSet detectMin: [ :node |
			fScore at: node ifAbsent: [ Float infinity ] ].

		current = endPoint ifTrue: [
			^ self reconstructPath: cameFrom from: current ].

		openSet remove: current.
		closedSet add: current.

		neighbors := self neighborsOf: current.
		neighbors do: [ :neighbor |
			stepCost := stepCostBlock value: current value: neighbor.
			stepCost < 0 ifTrue: [
				self error: 'A* step costs must not be negative' ].
			tentativeGScore := (gScore at: current) + stepCost.

			tentativeGScore <
				(gScore at: neighbor ifAbsent: [ Float infinity ]) ifTrue: [
				cameFrom at: neighbor put: current.
				gScore at: neighbor put: tentativeGScore.
				fScore
					at: neighbor
					put: tentativeGScore +
						(self heuristicFrom: neighbor to: endPoint).
				closedSet remove: neighbor ifAbsent: [ ].
				(openSet includes: neighbor) ifFalse: [
					openSet add: neighbor ] ] ] ].

	^ OrderedCollection new
]

{ #category : 'private' }
AStarSolver >> heuristicFrom: aPoint to: anotherPoint [

	^ heuristicBlock value: aPoint value: anotherPoint
]

{ #category : 'initialization' }
AStarSolver >> initialize [

	super initialize.
	walkableBlock := [ :value :point |
		value ~= '#' and: [ value ~= $# ] ].
	neighborsBlock := [ :point | point fourNeighbors ].
	stepCostBlock := [ :from :to | 1 ].
	heuristicBlock := [ :from :to | from manhattanDistanceTo: to ]
]

{ #category : 'testing' }
AStarSolver >> isWalkable: aPoint [

	(aPoint isWithinWidth: map width height: map height) ifFalse: [
		^ false ].

	^ walkableBlock
		value: (map atColumn: aPoint x atRow: aPoint y)
		value: aPoint
]

{ #category : 'accessing' }
AStarSolver >> map [

	^ map
]

{ #category : 'accessing' }
AStarSolver >> map: anObject [

	map := anObject
]

{ #category : 'executing' }
AStarSolver >> neighborsOf: aPoint [

	^ (neighborsBlock value: aPoint) select: [ :neighbor |
		self isWalkable: neighbor ]
]

{ #category : 'configuring' }
AStarSolver >> neighborsBlock: aBlock [

	neighborsBlock := aBlock
]

{ #category : 'executing' }
AStarSolver >> reconstructPath: cameFrom from: current [

	| path cursor |
	path := OrderedCollection new.
	cursor := current.

	[ cursor isNotNil ] whileTrue: [
		path addFirst: cursor.
		cursor := cameFrom at: cursor ifAbsent: [ nil ] ].

	^ path
]

{ #category : 'accessing' }
AStarSolver >> startPoint [

	^ startPoint
]

{ #category : 'accessing' }
AStarSolver >> startPoint: anObject [

	startPoint := anObject
]

{ #category : 'configuring' }
AStarSolver >> stepCostBlock: aBlock [

	stepCostBlock := aBlock
]

{ #category : 'private' }
AStarSolver >> validateEndpoints [

	map ifNil: [ self error: 'A* requires a map' ].
	startPoint ifNil: [ self error: 'A* requires a start point' ].
	endPoint ifNil: [ self error: 'A* requires an end point' ].
	(self isWalkable: startPoint) ifFalse: [
		self error: 'The start point is not walkable' ].
	(self isWalkable: endPoint) ifFalse: [
		self error: 'The end point is not walkable' ]
]

{ #category : 'configuring' }
AStarSolver >> walkableBlock: aBlock [

	walkableBlock := aBlock
]

{ #category : 'configuring' }
AStarSolver >> heuristicBlock: aBlock [

	heuristicBlock := aBlock
]
