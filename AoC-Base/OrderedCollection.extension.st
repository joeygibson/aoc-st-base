Extension { #name : 'OrderedCollection' }

{ #category : '*AoC-Base' }
OrderedCollection >> position: aBlock [

	| index |
	index := 0.

	self doWithIndex: [ :item :i |
			(aBlock value: item) ifTrue: [
					index := i.
					^ index ] ].

	^ 0
]

{ #category : '*AoC-Base' }
OrderedCollection >> rotateFrom: sourceIndex length: length to: destIndex [
	"Swap two non-overlapping ranges of equal length.

	Example:
	| collection |
	collection := OrderedCollection withAll: #(1 2 3 4 5 6 7 8).
	collection rotateFrom: 2 length: 3 to: 6.
	collection -> OrderedCollection(1 6 7 8 5 2 3 4)"

	| sourceElements destElements sourceEnd destEnd rangesOverlap |
	(sourceIndex < 1 or: [ destIndex < 1 or: [ length < 1 ] ]) ifTrue: [
		^ self error: 'Invalid index or length' ].

	sourceEnd := sourceIndex + length - 1.
	destEnd := destIndex + length - 1.
	(sourceEnd > self size or: [ destEnd > self size ]) ifTrue: [
		^ self error: 'Index out of bounds' ].

	sourceIndex = destIndex ifTrue: [ ^ self ].
	rangesOverlap := sourceIndex <= destEnd and: [ destIndex <= sourceEnd ].
	rangesOverlap ifTrue: [
		^ self error: 'Source and destination ranges must not overlap' ].

	sourceElements := self copyFrom: sourceIndex to: sourceEnd.
	destElements := self copyFrom: destIndex to: destEnd.

	1 to: length do: [ :index |
		self at: sourceIndex + index - 1 put: (destElements at: index).
		self at: destIndex + index - 1 put: (sourceElements at: index) ].

	^ self
]

{ #category : '*AoC-Base' }
OrderedCollection >> swapIndex: srcIndex withIndex: dstIndex [

	| tmp |
	tmp := self at: dstIndex.
	self at: dstIndex put: (self at: srcIndex).
	self at: srcIndex put: tmp.

	^ self
]
