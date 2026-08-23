"
A class that wraps a non-empty sequenceable collection so you can read from it forever.
"
Class {
	#name : 'CyclicReader',
	#superclass : 'Object',
	#instVars : [
		'collection',
		'index'
	],
	#category : 'AoC-Base',
	#package : 'AoC-Base'
}

{ #category : 'instance creation' }
CyclicReader class >> on: aCollection [

	^ self new initializeOn: aCollection
]

{ #category : 'initialization' }
CyclicReader >> initializeOn: aCollection [

	super initialize.
	aCollection isEmpty ifTrue: [
		self error: 'A cyclic reader requires a non-empty collection' ].

	collection := aCollection.
	index := 1.

	^ self
]

{ #category : 'accessing' }
CyclicReader >> next [

	| element |
	element := collection at: index.
	index := index \\ collection size + 1.

	^ element
]

{ #category : 'initialization' }
CyclicReader >> reset [

	index := 1
]
