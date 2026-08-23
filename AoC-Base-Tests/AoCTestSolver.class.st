Class {
	#name : 'AoCTestSolver',
	#superclass : 'Object',
	#category : 'AoC-Base-Tests-Support',
	#package : 'AoC-Base-Tests'
}

{ #category : 'solving' }
AoCTestSolver >> part1: input [

	^ (input collect: #asInteger) sum
]

{ #category : 'solving' }
AoCTestSolver >> part2: input [

	^ input size
]
