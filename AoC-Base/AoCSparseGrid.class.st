"
AoCSparseGrid stores only values that differ from its default value.
Its bounds track the currently stored points.
"
Class {
	#name : 'AoCSparseGrid',
	#superclass : 'Object',
	#instVars : [
		'cells',
		'defaultValue',
		'bounds'
	],
	#category : 'AoC-Base-Grids',
	#package : 'AoC-Base'
}

{ #category : 'instance creation' }
AoCSparseGrid class >> default: anObject [

	^ self new initializeDefault: anObject
]

{ #category : 'accessing' }
AoCSparseGrid >> at: aPoint [

	^ cells at: aPoint ifAbsent: [ defaultValue ]
]

{ #category : 'accessing' }
AoCSparseGrid >> at: aPoint ifAbsent: aBlock [

	^ cells at: aPoint ifAbsent: aBlock
]

{ #category : 'accessing' }
AoCSparseGrid >> at: aPoint put: anObject [

	anObject = defaultValue
		ifTrue: [ cells removeKey: aPoint ifAbsent: [ ]. self recomputeBounds ]
		ifFalse: [ cells at: aPoint put: anObject. self includeInBounds: aPoint ].
	^ anObject
]

{ #category : 'accessing' }
AoCSparseGrid >> bounds [

	^ bounds
]

{ #category : 'accessing' }
AoCSparseGrid >> defaultValue [

	^ defaultValue
]

{ #category : 'geometry' }
AoCSparseGrid >> eightNeighborsOf: aPoint [

	^ { -1 @ -1. 0 @ -1. 1 @ -1. -1 @ 0.
		1 @ 0. -1 @ 1. 0 @ 1. 1 @ 1 }
		collect: [ :offset | aPoint + offset ]
]

{ #category : 'geometry' }
AoCSparseGrid >> fourNeighborsOf: aPoint [

	^ aPoint fourNeighbors
]

{ #category : 'private' }
AoCSparseGrid >> includeInBounds: aPoint [

	bounds := bounds
		ifNil: [ aPoint corner: aPoint ]
		ifNotNil: [ :current |
			(current origin min: aPoint) corner: (current corner max: aPoint) ]
]

{ #category : 'testing' }
AoCSparseGrid >> includesExplicitPoint: aPoint [

	^ cells includesKey: aPoint
]

{ #category : 'initialization' }
AoCSparseGrid >> initializeDefault: anObject [

	super initialize.
	cells := Dictionary new.
	defaultValue := anObject.
	bounds := nil.
	^ self
]

{ #category : 'testing' }
AoCSparseGrid >> isEmpty [

	^ cells isEmpty
]

{ #category : 'enumerating' }
AoCSparseGrid >> points [

	^ cells keys
]

{ #category : 'enumerating' }
AoCSparseGrid >> positionsMatching: aBlock [

	^ cells keys select: [ :point | aBlock value: (cells at: point) ]
]

{ #category : 'printing' }
AoCSparseGrid >> renderWith: aBlock [

	bounds ifNil: [ ^ '' ].
	^ String streamContents: [ :stream |
		bounds top to: bounds bottom do: [ :row |
			bounds left to: bounds right do: [ :column |
				stream nextPutAll:
					(aBlock value: (self at: column @ row)) asString ].
			row < bounds bottom ifTrue: [ stream lf ] ] ]
]

{ #category : 'private' }
AoCSparseGrid >> recomputeBounds [

	bounds := nil.
	cells keysDo: [ :point | self includeInBounds: point ]
]

{ #category : 'accessing' }
AoCSparseGrid >> size [

	^ cells size
]
