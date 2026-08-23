Class {
	#name : 'AoCCombinatorics',
	#superclass : 'Object',
	#category : 'AoC-Base-Algorithms',
	#package : 'AoC-Base'
}

{ #category : 'combinations' }
AoCCombinatorics class >> combinationsOfSize: size from: aCollection [

	| result |
	result := OrderedCollection new.
	self combinationsOfSize: size from: aCollection do: [ :each |
		result add: each ].
	^ result asArray
]

{ #category : 'combinations' }
AoCCombinatorics class >> combinationsOfSize: size from: aCollection do: aBlock [

	size < 0 ifTrue: [ self error: 'Combination size must not be negative' ].
	size > aCollection size ifTrue: [ ^ self ].
	self
		combinationsOfSize: size
		from: aCollection asArray
		startingAt: 1
		prefix: OrderedCollection new
		do: aBlock
]

{ #category : 'private' }
AoCCombinatorics class >> combinationsOfSize: remaining from: array startingAt: start prefix: prefix do: aBlock [

	remaining = 0 ifTrue: [ ^ aBlock value: prefix asArray ].
	start to: array size - remaining + 1 do: [ :index |
		prefix addLast: (array at: index).
		self
			combinationsOfSize: remaining - 1
			from: array
			startingAt: index + 1
			prefix: prefix
			do: aBlock.
		prefix removeLast ]
]

{ #category : 'partitions' }
AoCCombinatorics class >> partitionsOf: aCollection withSum: target [

	^ (self subsetsOf: aCollection) select: [ :subset |
		(subset isEmpty ifTrue: [ 0 ] ifFalse: [ subset sum ]) = target ]
]

{ #category : 'permutations' }
AoCCombinatorics class >> permutationsOf: aCollection [

	| result |
	result := OrderedCollection new.
	self permutationsOf: aCollection do: [ :each | result add: each ].
	^ result asArray
]

{ #category : 'permutations' }
AoCCombinatorics class >> permutationsOf: aCollection do: aBlock [

	| array |
	array := aCollection asArray copy.
	self permutationsOf: array at: 1 do: aBlock
]

{ #category : 'private' }
AoCCombinatorics class >> permutationsOf: array at: index do: aBlock [

	index > array size ifTrue: [ ^ aBlock value: array copy ].
	index to: array size do: [ :swapIndex |
		array swap: index with: swapIndex.
		self permutationsOf: array at: index + 1 do: aBlock.
		array swap: index with: swapIndex ]
]

{ #category : 'subsets' }
AoCCombinatorics class >> subsetsOf: aCollection [

	| result |
	result := OrderedCollection new.
	0 to: aCollection size do: [ :size |
		self combinationsOfSize: size from: aCollection do: [ :subset |
			result add: subset ] ].
	^ result asArray
]
