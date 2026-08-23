"
Decodes the compact six-row capital font commonly produced by Advent of Code.
Glyphs are separated by one or more blank columns. Additional glyphs can be
registered at runtime.
"
Class {
	#name : 'AoCOCR',
	#superclass : 'Object',
	#classVars : [
		'Glyphs'
	],
	#category : 'AoC-Base-Output',
	#package : 'AoC-Base'
}

{ #category : 'decoding' }
AoCOCR class >> decode: textOrLines [

	| lines width result column start |
	lines := textOrLines isString
		ifTrue: [ textOrLines lines ]
		ifFalse: [ textOrLines ].
	lines isEmpty ifTrue: [ ^ '' ].
	width := lines first size.
	(lines allSatisfy: [ :line | line size = width ]) ifFalse: [
		self error: 'OCR rows must all have the same width' ].
	result := String streamContents: [ :stream |
		column := 1.
		[ column <= width ] whileTrue: [
			[ column <= width and: [ self isBlankColumn: column in: lines ] ]
				whileTrue: [ column := column + 1 ].
			column <= width ifTrue: [
				start := column.
				[ column <= width and: [
					(self isBlankColumn: column in: lines) not ] ]
					whileTrue: [ column := column + 1 ].
				stream nextPut: (self decodeLines: lines from: start to: column - 1) ] ] ].
	^ result
]

{ #category : 'private' }
AoCOCR class >> decodeLines: lines from: start to: end [

	| key |
	key := self keyFor: (lines collect: [ :line |
		line copyFrom: start to: end ]).
	^ self glyphs at: key ifAbsent: [ $? ]
]

{ #category : 'accessing' }
AoCOCR class >> glyphs [

	Glyphs ifNil: [ self initializeGlyphs ].
	^ Glyphs
]

{ #category : 'initialization' }
AoCOCR class >> initializeGlyphs [

	Glyphs := Dictionary new.
	self register: $A pattern: #('.##.' '#..#' '#..#' '####' '#..#' '#..#').
	self register: $B pattern: #('###.' '#..#' '###.' '#..#' '#..#' '###.').
	self register: $C pattern: #('.##.' '#..#' '#...' '#...' '#..#' '.##.').
	self register: $D pattern: #('###.' '#..#' '#..#' '#..#' '#..#' '###.').
	self register: $E pattern: #('####' '#...' '###.' '#...' '#...' '####').
	self register: $F pattern: #('####' '#...' '###.' '#...' '#...' '#...').
	self register: $G pattern: #('.##.' '#..#' '#...' '#.##' '#..#' '.###').
	self register: $H pattern: #('#..#' '#..#' '####' '#..#' '#..#' '#..#').
	self register: $I pattern: #('###' '.#.' '.#.' '.#.' '.#.' '###').
	self register: $J pattern: #('..##' '...#' '...#' '...#' '#..#' '.##.').
	self register: $K pattern: #('#..#' '#.#.' '##..' '#.#.' '#.#.' '#..#').
	self register: $L pattern: #('#...' '#...' '#...' '#...' '#...' '####').
	self register: $O pattern: #('.##.' '#..#' '#..#' '#..#' '#..#' '.##.').
	self register: $P pattern: #('###.' '#..#' '#..#' '###.' '#...' '#...').
	self register: $R pattern: #('###.' '#..#' '#..#' '###.' '#.#.' '#..#').
	self register: $S pattern: #('.###' '#...' '#...' '.##.' '...#' '###.').
	self register: $U pattern: #('#..#' '#..#' '#..#' '#..#' '#..#' '.##.').
	self register: $Y pattern: #('#...#' '#...#' '.#.#.' '..#..' '..#..' '..#..').
	self register: $Z pattern: #('####' '...#' '..#.' '.#..' '#...' '####')
]

{ #category : 'private' }
AoCOCR class >> isBlankColumn: column in: lines [

	^ lines allSatisfy: [ :line | (line at: column) ~= $# ]
]

{ #category : 'private' }
AoCOCR class >> keyFor: lines [

	^ String streamContents: [ :stream |
		lines doWithIndex: [ :line :index |
			line do: [ :character |
				stream nextPut: (character = $# ifTrue: [ $# ] ifFalse: [ $. ]) ].
			index < lines size ifTrue: [ stream nextPut: $/ ] ] ]
]

{ #category : 'registration' }
AoCOCR class >> register: aCharacter pattern: lines [

	self glyphs at: (self keyFor: lines) put: aCharacter
]

{ #category : 'initialization' }
AoCOCR class >> reset [

	Glyphs := nil
]
