Class {
	#name : 'AoCParsing',
	#superclass : 'Object',
	#category : 'AoC-Base-Parsing',
	#package : 'AoC-Base'
}

{ #category : 'collections' }
AoCParsing class >> adjacentPairsOf: aSequence [

	^ self windowsOfSize: 2 in: aSequence
]

{ #category : 'strings' }
AoCParsing class >> extractSignedIntegersFrom: aString [

	^ aString extractAllNumbers
]

{ #category : 'collections' }
AoCParsing class >> frequenciesOf: aCollection [

	| frequencies |
	frequencies := Dictionary new.
	aCollection do: [ :each |
		frequencies
			at: each
			put: (frequencies at: each ifAbsent: [ 0 ]) + 1 ].
	^ frequencies
]

{ #category : 'collections' }
AoCParsing class >> split: aCollection when: separatorBlock [

	| groups current |
	groups := OrderedCollection new.
	current := OrderedCollection new.
	aCollection do: [ :each |
		(separatorBlock value: each)
			ifTrue: [ groups add: current asArray. current := OrderedCollection new ]
			ifFalse: [ current add: each ] ].
	groups add: current asArray.
	^ groups asArray
]

{ #category : 'strings' }
AoCParsing class >> splitAtWhitespace: aString [

	^ aString substrings
]

{ #category : 'collections' }
AoCParsing class >> windowsOfSize: windowSize in: aSequence [

	windowSize strictlyPositive ifFalse: [
		self error: 'Window size must be positive' ].
	windowSize > aSequence size ifTrue: [ ^ #() ].
	^ (1 to: aSequence size - windowSize + 1) collect: [ :start |
		(aSequence copyFrom: start to: start + windowSize - 1) asArray ]
]

{ #category : 'strings' }
AoCParsing class >> wordsFrom: aString [

	^ ('[[:alpha:]]+' asRegex matchesIn: aString) asArray
]
