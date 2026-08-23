Class {
	#name : 'AoCBase',
	#superclass : 'Object',
	#category : 'AoC-Base',
	#package : 'AoC-Base'
}

{ #category : 'searching' }
AoCBase >> find: thing inGrid: grid [

	grid withIndexesDo: [ :column :row :value |
		value = thing ifTrue: [ ^ column @ row ] ].

	^ nil
]

{ #category : 'utilities' }
AoCBase >> memoize: aBlock [

	| memo |
	memo := Dictionary new.

	^ [ :argument |
		memo at: argument ifAbsentPut: [ aBlock value: argument ] ]
]

{ #category : 'parsing' }
AoCBase >> parseToAoCGrid: lines withConverter: aBlock [

	^ AoCGrid fromLines: lines converter: aBlock
]

{ #category : 'parsing' }
AoCBase >> parseToAoCGridAsIntegers: lines [

	^ self
		parseToAoCGrid: lines
		withConverter: [ :value | value asString asInteger ]
]

{ #category : 'parsing' }
AoCBase >> parseToAoCGridAsStrings: lines [

	^ self parseToAoCGrid: lines withConverter: #asString
]

{ #category : 'parsing' }
AoCBase >> parseToDictGrid: lines withConverter: aBlock [

	| map |
	map := Dictionary new.

	lines doWithIndex: [ :row :r |
		row doWithIndex: [ :col :c | map at: c @ r put: (aBlock value: col) ] ].

	^ map
]

{ #category : 'parsing' }
AoCBase >> parseToDictGridAsIntegers: lines [

	^ self
		  parseToDictGrid: lines
		  withConverter: [ :v | v asString asInteger ]
]

{ #category : 'parsing' }
AoCBase >> parseToDictGridAsStrings: lines [

	^ self parseToDictGrid: lines withConverter: #asString
]

{ #category : 'parsing' }
AoCBase >> parseToGrid: lines withConverter: aBlock [

	| map height width |
	height := lines size.
	height = 0 ifTrue: [ self error: 'Grid input must not be empty' ].

	width := lines first size.
	(lines allSatisfy: [ :line | line size = width ]) ifFalse: [
		self error: 'Grid rows must all have the same width' ].

	map := CTNewArray2D width: width height: height.

	lines doWithIndex: [ :row :r |
			row doWithIndex: [ :col :c |
				map atColumn: c atRow: r put: (aBlock value: col) ] ].

	^ map
]

{ #category : 'parsing' }
AoCBase >> parseToGridAsIntegers: lines [

	^ self
		  parseToGrid: lines
		  withConverter: [ :v | v asString asInteger ]
]

{ #category : 'parsing' }
AoCBase >> parseToGridAsStrings: lines [

	^ self parseToGrid: lines withConverter: #asString.
]
