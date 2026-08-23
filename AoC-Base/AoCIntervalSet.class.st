"
A normalized set of inclusive numeric intervals. Each exposed interval is a
two-element Array containing its lower and upper bounds.
"
Class {
	#name : 'AoCIntervalSet',
	#superclass : 'Object',
	#instVars : [
		'intervals'
	],
	#category : 'AoC-Base-Collections',
	#package : 'AoC-Base'
}

{ #category : 'adding' }
AoCIntervalSet >> add: anInterval [

	^ self addFrom: anInterval first to: anInterval last
]

{ #category : 'adding' }
AoCIntervalSet >> addFrom: start to: end [

	| lower upper merged result inserted |
	start <= end
		ifTrue: [ lower := start. upper := end ]
		ifFalse: [ lower := end. upper := start ].
	merged := { lower. upper }.
	result := OrderedCollection new.
	inserted := false.
	intervals do: [ :existing |
		existing second + 1 < merged first
			ifTrue: [ result add: existing ]
			ifFalse: [
				merged second + 1 < existing first
					ifTrue: [
						inserted ifFalse: [ result add: merged. inserted := true ].
						result add: existing ]
					ifFalse: [
						merged := {
							merged first min: existing first.
							merged second max: existing second } ] ] ].
	inserted ifFalse: [ result add: merged ].
	intervals := result.
	^ self
]

{ #category : 'accessing' }
AoCIntervalSet >> gaps [

	| result |
	result := OrderedCollection new.
	1 to: intervals size - 1 do: [ :index |
		| left right |
		left := intervals at: index.
		right := intervals at: index + 1.
		result add: { left second + 1. right first - 1 } ].
	^ result asArray
]

{ #category : 'testing' }
AoCIntervalSet >> includes: aNumber [

	^ intervals anySatisfy: [ :interval |
		aNumber between: interval first and: interval second ]
]

{ #category : 'initialization' }
AoCIntervalSet >> initialize [

	super initialize.
	intervals := OrderedCollection new
]

{ #category : 'set operations' }
AoCIntervalSet >> intersection: anotherIntervalSet [

	| result |
	result := self class new.
	intervals do: [ :left |
		anotherIntervalSet intervals do: [ :right |
			| lower upper |
			lower := left first max: right first.
			upper := left second min: right second.
			lower <= upper ifTrue: [ result addFrom: lower to: upper ] ] ].
	^ result
]

{ #category : 'accessing' }
AoCIntervalSet >> intervals [

	^ intervals collect: #copy
]

{ #category : 'testing' }
AoCIntervalSet >> isEmpty [

	^ intervals isEmpty
]

{ #category : 'removing' }
AoCIntervalSet >> removeFrom: start to: end [

	| lower upper result |
	lower := start min: end.
	upper := start max: end.
	result := OrderedCollection new.
	intervals do: [ :existing |
		(existing second < lower or: [ existing first > upper ])
			ifTrue: [ result add: existing ]
			ifFalse: [
				existing first < lower ifTrue: [
					result add: { existing first. lower - 1 } ].
				existing second > upper ifTrue: [
					result add: { upper + 1. existing second } ] ] ].
	intervals := result.
	^ self
]

{ #category : 'accessing' }
AoCIntervalSet >> totalSize [

	^ intervals sum: [ :interval | interval second - interval first + 1 ]
]
