Class {
	#name : 'AoCCycleResult',
	#superclass : 'Object',
	#instVars : [
		'state',
		'cycleStart',
		'cycleLength',
		'skippedIterations'
	],
	#category : 'AoC-Base-Algorithms',
	#package : 'AoC-Base'
}

{ #category : 'accessing' }
AoCCycleResult >> cycleLength [ ^ cycleLength ]

{ #category : 'accessing' }
AoCCycleResult >> cycleLength: anInteger [ cycleLength := anInteger ]

{ #category : 'accessing' }
AoCCycleResult >> cycleStart [ ^ cycleStart ]

{ #category : 'accessing' }
AoCCycleResult >> cycleStart: anInteger [ cycleStart := anInteger ]

{ #category : 'accessing' }
AoCCycleResult >> skippedIterations [ ^ skippedIterations ]

{ #category : 'accessing' }
AoCCycleResult >> skippedIterations: anInteger [ skippedIterations := anInteger ]

{ #category : 'accessing' }
AoCCycleResult >> state [ ^ state ]

{ #category : 'accessing' }
AoCCycleResult >> state: anObject [ state := anObject ]
