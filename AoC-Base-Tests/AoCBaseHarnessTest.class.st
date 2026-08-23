Class {
	#name : 'AoCBaseHarnessTest',
	#superclass : 'AoCBaseTest',
	#instVars : [
		'temporaryDirectory'
	],
	#category : 'AoC-Base-Tests',
	#package : 'AoC-Base-Tests'
}

{ #category : 'running' }
AoCBaseHarnessTest >> setUp [

	| dayDirectory |
	super setUp.
	temporaryDirectory := FileLocator temp /
		('aoc-harness-test-' , UUID new asString).
	dayDirectory := temporaryDirectory / 'day01'.
	dayDirectory ensureCreateDirectory.
	(dayDirectory / 'input0.txt') writeStreamDo: [ :stream |
		stream nextPutAll: '1'; lf; nextPutAll: '2'; lf ].
	self day: '01'.
	self path: temporaryDirectory.
	inst := AoCTestSolver new
]

{ #category : 'running' }
AoCBaseHarnessTest >> tearDown [

	temporaryDirectory ifNotNil: [ :directory | directory ensureDeleteAll ].
	super tearDown
]

{ #category : 'tests' }
AoCBaseHarnessTest >> testParameterizedPartAssertion [

	self assertPart: 1 file: 'input0.txt' expected: 3
]
