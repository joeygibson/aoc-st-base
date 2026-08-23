Class {
	#name : 'AoCDirection',
	#superclass : 'Object',
	#instVars : [
		'name',
		'offset'
	],
	#category : 'AoC-Base-Geometry',
	#package : 'AoC-Base'
}

{ #category : 'instance creation' }
AoCDirection class >> east [ ^ self named: #east offset: 1 @ 0 ]

{ #category : 'instance creation' }
AoCDirection class >> fromOffset: aPoint [

	aPoint = (0 @ -1) ifTrue: [ ^ self north ].
	aPoint = (0 @ 1) ifTrue: [ ^ self south ].
	aPoint = (1 @ 0) ifTrue: [ ^ self east ].
	aPoint = (-1 @ 0) ifTrue: [ ^ self west ].
	self error: 'A cardinal direction requires a unit cardinal offset'
]

{ #category : 'instance creation' }
AoCDirection class >> fromCharacter: aCharacter [

	(#($^ $N $U) includes: aCharacter) ifTrue: [ ^ self north ].
	(#($v $V $S $D) includes: aCharacter) ifTrue: [ ^ self south ].
	(#($> $E $R) includes: aCharacter) ifTrue: [ ^ self east ].
	(#($< $W $L) includes: aCharacter) ifTrue: [ ^ self west ].
	self error: 'Unknown direction character: ' , aCharacter asString
]

{ #category : 'instance creation' }
AoCDirection class >> named: aSymbol offset: aPoint [

	^ self new name: aSymbol; offset: aPoint; yourself
]

{ #category : 'instance creation' }
AoCDirection class >> north [ ^ self named: #north offset: 0 @ -1 ]

{ #category : 'instance creation' }
AoCDirection class >> south [ ^ self named: #south offset: 0 @ 1 ]

{ #category : 'instance creation' }
AoCDirection class >> west [ ^ self named: #west offset: -1 @ 0 ]

{ #category : 'comparing' }
AoCDirection >> = anObject [

	^ anObject class = self class and: [ anObject offset = offset ]
]

{ #category : 'comparing' }
AoCDirection >> hash [

	^ offset hash
]

{ #category : 'moving' }
AoCDirection >> move: aDistance from: aPoint [

	^ aPoint + (offset * aDistance)
]

{ #category : 'moving' }
AoCDirection >> moveFrom: aPoint [

	^ self move: 1 from: aPoint
]

{ #category : 'accessing' }
AoCDirection >> name [ ^ name ]

{ #category : 'accessing' }
AoCDirection >> name: aSymbol [ name := aSymbol ]

{ #category : 'accessing' }
AoCDirection >> offset [ ^ offset ]

{ #category : 'accessing' }
AoCDirection >> offset: aPoint [ offset := aPoint ]

{ #category : 'turning' }
AoCDirection >> opposite [

	^ self class fromOffset: offset negated
]

{ #category : 'printing' }
AoCDirection >> printOn: aStream [

	aStream nextPutAll: 'AoCDirection '; nextPutAll: name asString
]

{ #category : 'turning' }
AoCDirection >> turnLeft [

	^ self class fromOffset: offset y @ offset x negated
]

{ #category : 'turning' }
AoCDirection >> turnRight [

	^ self class fromOffset: offset y negated @ offset x
]
