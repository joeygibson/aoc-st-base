"
A minimum priority queue backed by a binary heap. Entries are Associations whose
keys are priorities and whose values are queued objects.
"
Class {
	#name : 'AoCPriorityQueue',
	#superclass : 'Object',
	#instVars : [
		'heap'
	],
	#category : 'AoC-Base-Collections',
	#package : 'AoC-Base'
}

{ #category : 'adding' }
AoCPriorityQueue >> add: anObject priority: priority [

	heap add: priority -> anObject.
	self siftUpFrom: heap size.
	^ anObject
]

{ #category : 'initialization' }
AoCPriorityQueue >> initialize [

	super initialize.
	heap := OrderedCollection new
]

{ #category : 'testing' }
AoCPriorityQueue >> isEmpty [

	^ heap isEmpty
]

{ #category : 'testing' }
AoCPriorityQueue >> isNotEmpty [

	^ heap isNotEmpty
]

{ #category : 'accessing' }
AoCPriorityQueue >> peek [

	^ self peekEntry value
]

{ #category : 'accessing' }
AoCPriorityQueue >> peekEntry [

	heap isEmpty ifTrue: [ self error: 'The priority queue is empty' ].
	^ heap first
]

{ #category : 'removing' }
AoCPriorityQueue >> removeMin [

	^ self removeMinEntry value
]

{ #category : 'removing' }
AoCPriorityQueue >> removeMinEntry [

	| minimum last |
	heap isEmpty ifTrue: [ self error: 'The priority queue is empty' ].
	minimum := heap first.
	last := heap removeLast.
	heap isNotEmpty ifTrue: [
		heap at: 1 put: last.
		self siftDownFrom: 1 ].
	^ minimum
]

{ #category : 'private' }
AoCPriorityQueue >> siftDownFrom: startIndex [

	| index left right smallest |
	index := startIndex.
	[ left := index * 2. left <= heap size ] whileTrue: [
		right := left + 1.
		smallest := left.
		(right <= heap size and: [
			(heap at: right) key < (heap at: left) key ]) ifTrue: [
			smallest := right ].
		(heap at: index) key <= (heap at: smallest) key ifTrue: [ ^ self ].
		heap swapIndex: index withIndex: smallest.
		index := smallest ]
]

{ #category : 'private' }
AoCPriorityQueue >> siftUpFrom: startIndex [

	| index parent |
	index := startIndex.
	[ index > 1 ] whileTrue: [
		parent := index // 2.
		(heap at: parent) key <= (heap at: index) key ifTrue: [ ^ self ].
		heap swapIndex: parent withIndex: index.
		index := parent ]
]

{ #category : 'accessing' }
AoCPriorityQueue >> size [

	^ heap size
]
