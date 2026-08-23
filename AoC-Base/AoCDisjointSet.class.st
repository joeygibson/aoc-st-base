"
Union-find with path compression and union by rank.
"
Class {
	#name : 'AoCDisjointSet',
	#superclass : 'Object',
	#instVars : [
		'parents',
		'ranks',
		'sizes'
	],
	#category : 'AoC-Base-Collections',
	#package : 'AoC-Base'
}

{ #category : 'adding' }
AoCDisjointSet >> add: anObject [

	(parents includesKey: anObject) ifFalse: [
		parents at: anObject put: anObject.
		ranks at: anObject put: 0.
		sizes at: anObject put: 1 ].
	^ anObject
]

{ #category : 'accessing' }
AoCDisjointSet >> componentSizeOf: anObject [

	^ sizes at: (self find: anObject)
]

{ #category : 'accessing' }
AoCDisjointSet >> components [

	| components |
	components := Dictionary new.
	parents keysDo: [ :element |
		(components
			at: (self find: element)
			ifAbsentPut: [ Set new ]) add: element ].
	^ components values
]

{ #category : 'testing' }
AoCDisjointSet >> connected: first to: second [

	^ (self find: first) = (self find: second)
]

{ #category : 'accessing' }
AoCDisjointSet >> find: anObject [

	| parent root cursor next |
	self add: anObject.
	parent := parents at: anObject.
	parent = anObject ifTrue: [ ^ anObject ].
	root := parent.
	[ (parents at: root) = root ] whileFalse: [
		root := parents at: root ].
	cursor := anObject.
	[ cursor = root ] whileFalse: [
		next := parents at: cursor.
		parents at: cursor put: root.
		cursor := next ].
	^ root
]

{ #category : 'initialization' }
AoCDisjointSet >> initialize [

	super initialize.
	parents := Dictionary new.
	ranks := Dictionary new.
	sizes := Dictionary new
]

{ #category : 'accessing' }
AoCDisjointSet >> size [

	^ parents size
]

{ #category : 'adding' }
AoCDisjointSet >> union: first with: second [

	| firstRoot secondRoot firstRank secondRank |
	firstRoot := self find: first.
	secondRoot := self find: second.
	firstRoot = secondRoot ifTrue: [ ^ firstRoot ].
	firstRank := ranks at: firstRoot.
	secondRank := ranks at: secondRoot.
	firstRank < secondRank ifTrue: [
		| temporary |
		temporary := firstRoot.
		firstRoot := secondRoot.
		secondRoot := temporary ].
	parents at: secondRoot put: firstRoot.
	sizes
		at: firstRoot
		put: (sizes at: firstRoot) + (sizes at: secondRoot).
	sizes removeKey: secondRoot.
	firstRank = secondRank ifTrue: [
		ranks at: firstRoot put: firstRank + 1 ].
	^ firstRoot
]
