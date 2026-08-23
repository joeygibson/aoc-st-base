Class {
	#name : 'AoCSearchResult',
	#superclass : 'Object',
	#instVars : [
		'start',
		'distances',
		'predecessors'
	],
	#category : 'AoC-Base-Algorithms',
	#package : 'AoC-Base'
}

{ #category : 'instance creation' }
AoCSearchResult class >> start: startNode distances: distanceDictionary predecessors: predecessorDictionary [

	^ self new
		start: startNode;
		distances: distanceDictionary;
		predecessors: predecessorDictionary;
		yourself
]

{ #category : 'accessing' }
AoCSearchResult >> distanceTo: aNode [

	^ distances at: aNode ifAbsent: [ Float infinity ]
]

{ #category : 'accessing' }
AoCSearchResult >> distances [

	^ distances
]

{ #category : 'accessing' }
AoCSearchResult >> distances: aDictionary [

	distances := aDictionary
]

{ #category : 'accessing' }
AoCSearchResult >> pathTo: aNode [

	| path cursor |
	(self reached: aNode) ifFalse: [ ^ #() ].
	path := OrderedCollection new.
	cursor := aNode.
	[ cursor isNotNil ] whileTrue: [
		path addFirst: cursor.
		cursor := predecessors at: cursor ifAbsent: [ nil ] ].
	^ path asArray
]

{ #category : 'accessing' }
AoCSearchResult >> predecessors [

	^ predecessors
]

{ #category : 'accessing' }
AoCSearchResult >> predecessors: aDictionary [

	predecessors := aDictionary
]

{ #category : 'testing' }
AoCSearchResult >> reached: aNode [

	^ distances includesKey: aNode
]

{ #category : 'accessing' }
AoCSearchResult >> reachableNodes [

	^ distances keys
]

{ #category : 'accessing' }
AoCSearchResult >> start [

	^ start
]

{ #category : 'accessing' }
AoCSearchResult >> start: aNode [

	start := aNode
]
