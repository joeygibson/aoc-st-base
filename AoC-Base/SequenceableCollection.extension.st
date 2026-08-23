Extension { #name : 'SequenceableCollection' }

{ #category : '*AoC-Base' }
SequenceableCollection >> cartesianProductOfLength: length [

	| product tails |
	length < 0 ifTrue: [
		^ self error: 'Cartesian product length must not be negative' ].
	length = 0 ifTrue: [ ^ { #() } ].

	tails := self cartesianProductOfLength: length - 1.
	product := OrderedCollection new: self size * tails size.
	self do: [ :element |
		tails do: [ :tail | product add: { element } , tail ] ].

	^ product asArray
]

{ #category : '*AoC-Base' }
SequenceableCollection >> uniquePairs [

	| pairs |
	pairs := OrderedCollection new.
	1 to: self size do: [ :i |
			i + 1 to: self size do: [ :j |
					pairs add: {
							(self at: i).
							(self at: j) } ] ].
	^ pairs
]

{ #category : '*AoC-Base' }
SequenceableCollection >> dropWhile: aBlock [

	| result dropping |
	result := OrderedCollection new.
	dropping := true.
	self do: [ :each |
		(dropping and: [ aBlock value: each ]) ifFalse: [
			dropping := false.
			result add: each ] ].

	^ result
]

{ #category : '*AoC-Base' }
SequenceableCollection >> takeWhile: aBlock [

	| result |
	result := OrderedCollection new.
	self do: [ :each |
		(aBlock value: each)
			ifTrue: [ result add: each ]
			ifFalse: [ ^ result ] ].

	^ result
]
