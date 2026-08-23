Class {
	#name : 'AoCInputWorkflowTest',
	#superclass : 'TestCase',
	#category : 'AoC-Base-Tests',
	#package : 'AoC-Base-Tests'
}

{ #category : 'tests - downloader' }
AoCInputWorkflowTest >> testDownloaderUsesExistingFileAsCache [

	| directory file downloader input |
	directory := FileLocator temp / ('aoc-input-test-' , UUID new asString).
	[
		directory ensureCreateDirectory.
		file := directory / 'input.txt'.
		file writeStreamDo: [ :stream | stream nextPutAll: 'cached' ].
		downloader := AoCInputDownloader new.
		input := downloader downloadYear: 2025 day: 1 to: file.
		self assert: input text equals: 'cached'
	] ensure: [ directory ensureDeleteAll ]
]

{ #category : 'tests - input' }
AoCInputWorkflowTest >> testInputViews [

	| input |
	input := AoCInput fromString:
		'1,2,-3' , String cr , String lf , String cr , String lf , '45'.
	self assert: input integers equals: #(1 2 -3 45).
	self assert: input sections asArray equals: #('1,2,-3' '45').
	self assert: input nonEmptyLines asArray equals: #('1,2,-3' '45').
	self assert: (AoCInput fromString: '1,2,-3') commaSeparatedIntegers equals: #(1 2 -3)
]

{ #category : 'tests - input' }
AoCInputWorkflowTest >> testInputGrids [

	| characterGrid integerGrid |
	characterGrid := (AoCInput fromString: 'ab' , String lf , 'cd') characterGrid.
	integerGrid := (AoCInput fromString: '12' , String lf , '34') integerGrid.
	self assert: characterGrid rowsAsStrings asArray equals: #('ab' 'cd').
	self assert: (integerGrid at: 2 @ 2) equals: 4
]

{ #category : 'tests - ocr' }
AoCInputWorkflowTest >> testOcr [

	| lines |
	lines := #(
		'.##...##.'
		'#..#.#..#'
		'#..#.#..#'
		'####.#..#'
		'#..#.#..#'
		'#..#..##.').
	self assert: (AoCOCR decode: lines) equals: 'AO'
]

{ #category : 'tests - parsing' }
AoCInputWorkflowTest >> testParsingHelpers [

	self assert: (AoCParsing splitAtWhitespace: '  alpha  beta ') equals: #('alpha' 'beta').
	self assert: (AoCParsing wordsFrom: 'one, two-3') equals: #('one' 'two').
	self assert: (AoCParsing adjacentPairsOf: #(1 2 3)) equals: #(#(1 2) #(2 3)).
	self
		assert: (AoCParsing split: #(1 0 2 3 0 4) when: [ :each | each = 0 ])
		equals: #(#(1) #(2 3) #(4)).
	self
		assert: (AoCParsing frequenciesOf: 'abaca')
		equals: (Dictionary newFrom: { $a -> 3. $b -> 1. $c -> 1 })
]

{ #category : 'tests - runner' }
AoCInputWorkflowTest >> testRunner [

	| result |
	result := AoCRunner runBlock: [ 40 + 2 ].
	self assert: result answer equals: 42.
	self assert: result duration isNotNil.
	self assert: result milliseconds >= 0
]
