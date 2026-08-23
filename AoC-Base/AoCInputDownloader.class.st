"
Downloads puzzle input using the AOC_SESSION environment variable. Session
cookies are never written by this class. Existing files are used as a cache.
"
Class {
	#name : 'AoCInputDownloader',
	#superclass : 'Object',
	#instVars : [
		'session',
		'userAgent'
	],
	#category : 'AoC-Base-Input',
	#package : 'AoC-Base'
}

{ #category : 'instance creation' }
AoCInputDownloader class >> fromEnvironment [

	| session |
	session := Smalltalk os environment
		at: 'AOC_SESSION'
		ifAbsent: [ self error: 'Set AOC_SESSION before downloading input' ].
	^ self new session: session; yourself
]

{ #category : 'downloading' }
AoCInputDownloader >> downloadYear: year day: day to: destination [

	| target contents |
	target := destination asFileReference.
	target exists ifTrue: [ ^ AoCInput fromFile: target ].
	target parent ensureCreateDirectory.
	contents := self fetchYear: year day: day.
	target writeStreamDo: [ :stream | stream nextPutAll: contents ].
	^ AoCInput fromFile: target
]

{ #category : 'downloading' }
AoCInputDownloader >> downloadYear: year day: day under: rootDirectory [

	| dayName target |
	dayName := day asInteger printPaddedWith: $0 to: 2.
	target := rootDirectory asFileReference /
		('adventofcode' , year asString) /
		('day' , dayName) /
		'input1.txt'.
	^ self downloadYear: year day: day to: target
]

{ #category : 'private' }
AoCInputDownloader >> fetchYear: year day: day [

	| client contents |
	client := ZnClient new.
	client
		url: 'https://adventofcode.com/' , year asString , '/day/' ,
			day asString , '/input';
		headerAt: 'Cookie' put: 'session=' , session;
		headerAt: 'User-Agent' put: self userAgent.
	contents := client get.
	client isSuccess ifFalse: [
		self error: 'Input download failed: ' , client response status printString ].
	^ contents
]

{ #category : 'accessing' }
AoCInputDownloader >> session: aString [

	aString isEmpty ifTrue: [ self error: 'The AoC session cookie is empty' ].
	session := aString
]

{ #category : 'accessing' }
AoCInputDownloader >> userAgent [

	^ userAgent ifNil: [
		'aoc-st-base input downloader (github.com/joeygibson/aoc-st-base)' ]
]

{ #category : 'accessing' }
AoCInputDownloader >> userAgent: aString [

	userAgent := aString
]
