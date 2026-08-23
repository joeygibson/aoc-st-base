Class {
	#name : 'AoCCycleDetector',
	#superclass : 'Object',
	#category : 'AoC-Base-Algorithms',
	#package : 'AoC-Base'
}

{ #category : 'running' }
AoCCycleDetector class >> run: iterationCount from: initialState step: stepBlock key: keyBlock [

	| seen state iteration fastForwarded cycleStart cycleLength skipped key
	  previous skipCount result |
	iterationCount < 0 ifTrue: [
		self error: 'Iteration count must not be negative' ].
	seen := Dictionary new.
	state := initialState.
	iteration := 0.
	fastForwarded := false.
	cycleStart := cycleLength := nil.
	skipped := 0.

	[ iteration < iterationCount ] whileTrue: [
		key := keyBlock value: state.
		previous := seen at: key ifAbsent: [ nil ].
		(previous notNil and: [ fastForwarded not ])
			ifTrue: [
				cycleStart := previous.
				cycleLength := iteration - previous.
				skipCount := (iterationCount - iteration) // cycleLength.
				skipped := skipCount * cycleLength.
				iteration := iteration + skipped.
				fastForwarded := true ]
			ifFalse: [ seen at: key put: iteration ].
		iteration < iterationCount ifTrue: [
			state := stepBlock value: state.
			iteration := iteration + 1 ] ].

	result := AoCCycleResult new.
	result
		state: state;
		cycleStart: cycleStart;
		cycleLength: cycleLength;
		skippedIterations: skipped.
	^ result
]

{ #category : 'running' }
AoCCycleDetector class >> stateAfter: iterationCount from: initialState step: stepBlock key: keyBlock [

	^ (self
		run: iterationCount
		from: initialState
		step: stepBlock
		key: keyBlock) state
]
