"
AoCGrid is a dense, one-based rectangular grid backed by CTNewArray2D.
Coordinates are Points whose x is the column and y is the row.
"
Class {
	#name : 'AoCGrid',
	#superclass : 'Object',
	#instVars : [
		'storage'
	],
	#category : 'AoC-Base-Grids',
	#package : 'AoC-Base'
}

{ #category : 'instance creation' }
AoCGrid class >> fromLines: lines [

	^ self fromLines: lines converter: [ :each | each ]
]

{ #category : 'instance creation' }
AoCGrid class >> fromLines: lines converter: aBlock [

	| grid width |
	lines isEmpty ifTrue: [ self error: 'Grid input must not be empty' ].
	width := lines first size.
	(lines allSatisfy: [ :line | line size = width ]) ifFalse: [
		self error: 'Grid rows must all have the same width' ].

	grid := self width: width height: lines size.
	lines doWithIndex: [ :line :row |
		line doWithIndex: [ :value :column |
			grid at: column @ row put: (aBlock value: value) ] ].
	^ grid
]

{ #category : 'instance creation' }
AoCGrid class >> width: width height: height [

	^ self new initializeWidth: width height: height
]

{ #category : 'accessing' }
AoCGrid >> at: aPoint [

	^ storage atColumn: aPoint x atRow: aPoint y
]

{ #category : 'accessing' }
AoCGrid >> at: aPoint ifAbsent: aBlock [

	(self includesPoint: aPoint) ifFalse: [ ^ aBlock value ].
	^ self at: aPoint
]

{ #category : 'accessing' }
AoCGrid >> at: aPoint put: anObject [

	^ storage atColumn: aPoint x atRow: aPoint y put: anObject
]

{ #category : 'accessing' }
AoCGrid >> atWrapped: aPoint [

	^ self at: (self wrappedPoint: aPoint)
]

{ #category : 'converting' }
AoCGrid >> asCTArray2D [

	^ storage
]

{ #category : 'geometry' }
AoCGrid >> columnAt: column [

	^ (1 to: self height) collect: [ :row | self at: column @ row ]
]

{ #category : 'converting' }
AoCGrid >> columnsAsStrings [

	^ (1 to: self width) collect: [ :column |
		String streamContents: [ :stream |
			(self columnAt: column) do: [ :value |
				stream nextPutAll: value asString ] ] ]
]

{ #category : 'enumerating' }
AoCGrid >> do: aBlock [

	storage do: aBlock
]

{ #category : 'geometry' }
AoCGrid >> eightNeighborsOf: aPoint [

	^ ({ -1 @ -1. 0 @ -1. 1 @ -1. -1 @ 0.
		1 @ 0. -1 @ 1. 0 @ 1. 1 @ 1 }
		collect: [ :offset | aPoint + offset ])
		select: [ :point | self includesPoint: point ]
]

{ #category : 'geometry' }
AoCGrid >> fourNeighborsOf: aPoint [

	^ aPoint fourNeighbors select: [ :point | self includesPoint: point ]
]

{ #category : 'accessing' }
AoCGrid >> height [

	^ storage height
]

{ #category : 'testing' }
AoCGrid >> includesPoint: aPoint [

	^ aPoint isWithinWidth: self width height: self height
]

{ #category : 'initialization' }
AoCGrid >> initializeWidth: width height: height [

	super initialize.
	(width strictlyPositive and: [ height strictlyPositive ]) ifFalse: [
		self error: 'Grid dimensions must be positive' ].
	storage := CTNewArray2D width: width height: height.
	^ self
]

{ #category : 'enumerating' }
AoCGrid >> positions [

	^ self positionsMatching: [ :value | true ]
]

{ #category : 'enumerating' }
AoCGrid >> positionsMatching: aBlock [

	| positions |
	positions := OrderedCollection new.
	storage withIndexesDo: [ :column :row :value |
		(aBlock value: value) ifTrue: [ positions add: column @ row ] ].
	^ positions
]

{ #category : 'geometry' }
AoCGrid >> rayFrom: start direction: aDirection [

	| points current offset |
	offset := (aDirection respondsTo: #offset)
		ifTrue: [ aDirection offset ]
		ifFalse: [ aDirection ].
	points := OrderedCollection new.
	current := start + offset.
	[ self includesPoint: current ] whileTrue: [
		points add: current.
		current := current + offset ].
	^ points
]

{ #category : 'printing' }
AoCGrid >> printWith: aBlock [

	^ self renderWith: aBlock
]

{ #category : 'printing' }
AoCGrid >> renderWith: aBlock [

	^ String streamContents: [ :stream |
		1 to: self height do: [ :row |
			1 to: self width do: [ :column |
				stream nextPutAll:
					(aBlock value: (self at: column @ row)) asString ].
			row < self height ifTrue: [ stream lf ] ] ]
]

{ #category : 'transforming' }
AoCGrid >> reflectedHorizontally [

	| result |
	result := self class width: self width height: self height.
	1 to: self height do: [ :row |
		1 to: self width do: [ :column |
			result
				at: self width - column + 1 @ row
				put: (self at: column @ row) ] ].
	^ result
]

{ #category : 'transforming' }
AoCGrid >> reflectedVertically [

	| result |
	result := self class width: self width height: self height.
	1 to: self height do: [ :row |
		1 to: self width do: [ :column |
			result
				at: column @ (self height - row + 1)
				put: (self at: column @ row) ] ].
	^ result
]

{ #category : 'geometry' }
AoCGrid >> rowAt: row [

	^ (1 to: self width) collect: [ :column | self at: column @ row ]
]

{ #category : 'converting' }
AoCGrid >> rowsAsStrings [

	^ (1 to: self height) collect: [ :row |
		String streamContents: [ :stream |
			(self rowAt: row) do: [ :value |
				stream nextPutAll: value asString ] ] ]
]

{ #category : 'transforming' }
AoCGrid >> rotatedLeft [

	| result |
	result := self class width: self height height: self width.
	1 to: self height do: [ :row |
		1 to: self width do: [ :column |
			result
				at: row @ (self width - column + 1)
				put: (self at: column @ row) ] ].
	^ result
]

{ #category : 'transforming' }
AoCGrid >> rotatedRight [

	| result |
	result := self class width: self height height: self width.
	1 to: self height do: [ :row |
		1 to: self width do: [ :column |
			result
				at: self height - row + 1 @ column
				put: (self at: column @ row) ] ].
	^ result
]

{ #category : 'copying' }
AoCGrid >> subgridFrom: origin extent: extent [

	| result |
	(origin isWithinWidth: self width height: self height) ifFalse: [
		self error: 'Subgrid origin is outside the grid' ].
	result := self class width: extent x height: extent y.
	1 to: extent y do: [ :row |
		1 to: extent x do: [ :column |
			| source |
			source := origin + (column - 1 @ (row - 1)).
			(self includesPoint: source) ifFalse: [
				self error: 'Subgrid extends outside the grid' ].
			result at: column @ row put: (self at: source) ] ].
	^ result
]

{ #category : 'transforming' }
AoCGrid >> transposed [

	| result |
	result := self class width: self height height: self width.
	1 to: self height do: [ :row |
		1 to: self width do: [ :column |
			result at: row @ column put: (self at: column @ row) ] ].
	^ result
]

{ #category : 'accessing' }
AoCGrid >> width [

	^ storage width
]

{ #category : 'geometry' }
AoCGrid >> wrappedPoint: aPoint [

	^ (aPoint x - 1 \\ self width + 1) @
		(aPoint y - 1 \\ self height + 1)
]
