Class {
	#name : 'AoCBaseTest',
	#superclass : 'TestCase',
	#instVars : [
		'inst',
		'day',
		'path'
	],
	#category : 'AoC-Base',
	#package : 'AoC-Base'
}

{ #category : 'accessing' }
AoCBaseTest >> day [

	^ day
]

{ #category : 'accessing' }
AoCBaseTest >> day: anObject [

	day := anObject
]

{ #category : 'utilities' }
AoCBaseTest >> increaseTimeout: secs [

	self timeLimit: (Duration seconds: secs)
]

{ #category : 'accessing' }
AoCBaseTest >> path [

	^ path
]

{ #category : 'accessing' }
AoCBaseTest >> path: anObject [

	path := anObject
]

{ #category : 'private' }
AoCBaseTest >> inputFileReference: fileName for: aDay onPath: aPath [

	^ aPath asFileReference / ('day' , aDay asString) / fileName
]

{ #category : 'utilities' }
AoCBaseTest >> readInputFile: fileName for: aDay onPath: aPath [

	^ (self
		inputFileReference: fileName
		for: aDay
		onPath: aPath) contents
]

{ #category : 'utilities' }
AoCBaseTest >> readInputFileAsLines: fileName for: aDay onPath: aPath [

	| allLines |
	allLines := (self readInputFile: fileName for: aDay onPath: aPath) lines.

	[ allLines isNotEmpty and: [ allLines last isEmpty ] ] whileTrue: [
		allLines := allLines allButLast ].

	^ allLines
]

{ #category : 'utilities' }
AoCBaseTest >> readInputFileAsSections: fileName for: aDay onPath: aPath [

	^ self sectionsFromContents:
		(self readInputFile: fileName for: aDay onPath: aPath)
]

{ #category : 'utilities' }
AoCBaseTest >> sectionsFromContents: contents [

	| normalized |
	normalized := contents
		copyReplaceAll: String cr , String lf
		with: String lf.
	normalized := normalized
		copyReplaceAll: String cr
		with: String lf.

	^ normalized splitOn: String lf , String lf
]
