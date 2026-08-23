Class {
	#name : 'AoCRunResult',
	#superclass : 'Object',
	#instVars : [
		'answer',
		'duration',
		'part',
		'input'
	],
	#category : 'AoC-Base-Running',
	#package : 'AoC-Base'
}

{ #category : 'accessing' }
AoCRunResult >> answer [ ^ answer ]

{ #category : 'accessing' }
AoCRunResult >> answer: anObject [ answer := anObject ]

{ #category : 'accessing' }
AoCRunResult >> duration [ ^ duration ]

{ #category : 'accessing' }
AoCRunResult >> duration: aDuration [ duration := aDuration ]

{ #category : 'accessing' }
AoCRunResult >> input [ ^ input ]

{ #category : 'accessing' }
AoCRunResult >> input: anObject [ input := anObject ]

{ #category : 'accessing' }
AoCRunResult >> milliseconds [ ^ duration asMilliSeconds ]

{ #category : 'accessing' }
AoCRunResult >> part [ ^ part ]

{ #category : 'accessing' }
AoCRunResult >> part: anInteger [ part := anInteger ]

{ #category : 'printing' }
AoCRunResult >> printOn: aStream [

	aStream
		nextPutAll: 'Part ';
		print: part;
		nextPutAll: ': ';
		print: answer;
		nextPutAll: ' (';
		print: self milliseconds;
		nextPutAll: ' ms)'
]
