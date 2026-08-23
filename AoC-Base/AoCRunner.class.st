Class {
	#name : 'AoCRunner',
	#superclass : 'Object',
	#category : 'AoC-Base-Running',
	#package : 'AoC-Base'
}

{ #category : 'running' }
AoCRunner class >> run: solver part: part input: input [

	^ self
		run: solver
		selector: ('part' , part asString , ':') asSymbol
		part: part
		input: input
]

{ #category : 'running' }
AoCRunner class >> run: solver selector: selector part: part input: input [

	| answer duration result |
	duration := [ answer := solver perform: selector with: input ] timeToRun.
	result := AoCRunResult new.
	result
		answer: answer;
		duration: duration;
		part: part;
		input: input.
	^ result
]

{ #category : 'running' }
AoCRunner class >> runBlock: aBlock [

	| answer duration result |
	duration := [ answer := aBlock value ] timeToRun.
	result := AoCRunResult new.
	result
		answer: answer;
		duration: duration;
		part: nil.
	^ result
]
