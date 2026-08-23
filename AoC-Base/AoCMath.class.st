Class {
	#name : 'AoCMath',
	#superclass : 'Object',
	#category : 'AoC-Base-Math',
	#package : 'AoC-Base'
}

{ #category : 'number theory' }
AoCMath class >> chineseRemainder: congruences [
	"Each congruence is { remainder. modulus }. Non-coprime compatible
	congruences are supported. Answer { remainder. combinedModulus }."

	| remainder modulus |
	congruences isEmpty ifTrue: [ ^ { 0. 1 } ].
	remainder := congruences first first.
	modulus := congruences first second.
	congruences allButFirst do: [ :congruence |
		| otherRemainder otherModulus gcd difference reducedModulus factor combined |
		otherRemainder := congruence first.
		otherModulus := congruence second.
		gcd := modulus gcd: otherModulus.
		difference := otherRemainder - remainder.
		(difference \\ gcd) = 0 ifFalse: [
			self error: 'The congruences have no common solution' ].
		reducedModulus := otherModulus // gcd.
		factor := difference // gcd *
			(self modularInverse: modulus // gcd modulo: reducedModulus).
		combined := modulus * reducedModulus.
		remainder := (remainder + (modulus * (factor \\ reducedModulus))) \\ combined.
		modulus := combined ].
	^ { remainder. modulus }
]

{ #category : 'number theory' }
AoCMath class >> extendedGcd: first with: second [

	| oldR r oldS s oldT t quotient temporary |
	oldR := first.
	r := second.
	oldS := 1.
	s := 0.
	oldT := 0.
	t := 1.
	[ r ~= 0 ] whileTrue: [
		quotient := oldR // r.
		temporary := oldR - (quotient * r). oldR := r. r := temporary.
		temporary := oldS - (quotient * s). oldS := s. s := temporary.
		temporary := oldT - (quotient * t). oldT := t. t := temporary ].
	^ { oldR. oldS. oldT }
]

{ #category : 'number theory' }
AoCMath class >> gcdOf: numbers [

	numbers isEmpty ifTrue: [ ^ 0 ].
	^ numbers inject: 0 into: [ :gcd :each | gcd gcd: each ]
]

{ #category : 'roots' }
AoCMath class >> integerSquareRoot: anInteger [

	| low high answer middle square |
	anInteger < 0 ifTrue: [ self error: 'Cannot take an integer square root of a negative number' ].
	low := 0.
	high := anInteger.
	answer := 0.
	[ low <= high ] whileTrue: [
		middle := low + high // 2.
		square := middle squared.
		square <= anInteger
			ifTrue: [ answer := middle. low := middle + 1 ]
			ifFalse: [ high := middle - 1 ] ].
	^ answer
]

{ #category : 'number theory' }
AoCMath class >> lcmOf: numbers [

	numbers isEmpty ifTrue: [ ^ 1 ].
	^ numbers inject: 1 into: [ :lcm :each | lcm lcm: each ]
]

{ #category : 'geometry' }
AoCMath class >> manhattanDistanceBetween: firstCoordinates and: secondCoordinates [

	firstCoordinates size = secondCoordinates size ifFalse: [
		self error: 'Coordinate collections must have the same size' ].
	^ (1 to: firstCoordinates size) sum: [ :index |
		((firstCoordinates at: index) - (secondCoordinates at: index)) abs ]
]

{ #category : 'number theory' }
AoCMath class >> modularInverse: anInteger modulo: modulus [

	| result gcd inverse |
	modulus <= 0 ifTrue: [ self error: 'Modulus must be positive' ].
	result := self extendedGcd: anInteger \\ modulus with: modulus.
	gcd := result first abs.
	gcd = 1 ifFalse: [ self error: 'The modular inverse does not exist' ].
	inverse := result second.
	^ inverse \\ modulus
]

{ #category : 'number theory' }
AoCMath class >> modularPower: base exponent: exponent modulus: modulus [

	| result factor power |
	exponent < 0 ifTrue: [ self error: 'Exponent must not be negative' ].
	modulus <= 0 ifTrue: [ self error: 'Modulus must be positive' ].
	result := 1 \\ modulus.
	factor := base \\ modulus.
	power := exponent.
	[ power > 0 ] whileTrue: [
		power odd ifTrue: [ result := result * factor \\ modulus ].
		factor := factor squared \\ modulus.
		power := power // 2 ].
	^ result
]

{ #category : 'number theory' }
AoCMath class >> primeFactorsOf: anInteger [

	| number divisor factors |
	number := anInteger abs.
	factors := OrderedCollection new.
	divisor := 2.
	[ divisor squared <= number ] whileTrue: [
		[ (number \\ divisor) = 0 ] whileTrue: [
			factors add: divisor.
			number := number // divisor ].
		divisor := divisor = 2 ifTrue: [ 3 ] ifFalse: [ divisor + 2 ] ].
	number > 1 ifTrue: [ factors add: number ].
	^ factors asArray
]

{ #category : 'linear algebra' }
AoCMath class >> solveInteger2x2A: a b: b c: c d: d rightHandSide: constants [
	"Solve a*x + b*y = constants first and c*x + d*y = constants second.
	Answer {x. y}, or nil for a singular or non-integral solution."

	| determinant xNumerator yNumerator |
	determinant := (a * d) - (b * c).
	determinant = 0 ifTrue: [ ^ nil ].
	xNumerator := (constants first * d) - (b * constants second).
	yNumerator := (a * constants second) - (constants first * c).
	((xNumerator \\ determinant) = 0 and: [
		(yNumerator \\ determinant) = 0 ]) ifFalse: [ ^ nil ].
	^ { xNumerator // determinant. yNumerator // determinant }
]

{ #category : 'sequences' }
AoCMath class >> triangularNumber: anInteger [

	^ anInteger * (anInteger + 1) // 2
]
