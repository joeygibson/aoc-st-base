"
AoCInput provides common views of an Advent of Code input without coupling them
to SUnit.
"
Class {
	#name : 'AoCInput',
	#superclass : 'Object',
	#instVars : [
		'contents',
		'source'
	],
	#category : 'AoC-Base-Parsing',
	#package : 'AoC-Base'
}

{ #category : 'instance creation' }
AoCInput class >> fromFile: aFileReference [

	^ self new
		contents: aFileReference asFileReference contents;
		source: aFileReference asFileReference;
		yourself
]

{ #category : 'instance creation' }
AoCInput class >> fromString: aString [

	^ self new contents: aString; yourself
]

{ #category : 'grids' }
AoCInput >> characterGrid [

	^ AoCGrid fromLines: self lines
]

{ #category : 'accessing' }
AoCInput >> commaSeparatedIntegers [

	^ ((contents trimBoth findTokens: ',') collect: #asInteger) asArray
]

{ #category : 'accessing' }
AoCInput >> contents [

	^ contents
]

{ #category : 'accessing' }
AoCInput >> contents: aString [

	contents := aString
]

{ #category : 'grids' }
AoCInput >> integerGrid [

	^ AoCGrid
		fromLines: self lines
		converter: [ :character | character asString asInteger ]
]

{ #category : 'accessing' }
AoCInput >> integerLines [

	^ self lines collect: [ :line | line extractAllNumbers asArray ]
]

{ #category : 'accessing' }
AoCInput >> integers [

	^ contents extractAllNumbers asArray
]

{ #category : 'accessing' }
AoCInput >> lines [

	| result |
	result := contents lines.
	[ result isNotEmpty and: [ result last isEmpty ] ] whileTrue: [
		result := result allButLast ].
	^ result
]

{ #category : 'accessing' }
AoCInput >> nonEmptyLines [

	^ self lines reject: #isEmpty
]

{ #category : 'accessing' }
AoCInput >> sections [

	| normalized |
	normalized := contents
		copyReplaceAll: String cr , String lf
		with: String lf.
	normalized := normalized copyReplaceAll: String cr with: String lf.
	^ normalized splitOn: String lf , String lf
]

{ #category : 'accessing' }
AoCInput >> source [

	^ source
]

{ #category : 'accessing' }
AoCInput >> source: aFileReference [

	source := aFileReference
]

{ #category : 'accessing' }
AoCInput >> text [

	^ contents
]
