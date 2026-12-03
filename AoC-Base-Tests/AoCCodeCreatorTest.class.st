Class {
	#name : 'AoCCodeCreatorTest',
	#superclass : 'TestCase',
	#category : 'AoC-Base-Tests',
	#package : 'AoC-Base-Tests'
}

{ #category : 'tests' }
AoCCodeCreatorTest >> testCreatesPartStubsAndTests [

	| creator className solverClass testClass existingPackages packageNames |
	creator := AoCCodeCreator new.
	(creator instVarNamed: 'yearPresenter') number: 2050.
	(creator instVarNamed: 'dayPresenter') number: 3.
	className := 'AoCCreatorTest' , (UUID new asString copyWithout: $-).
	packageNames := { creator packageNameForYear. creator testPackageNameForYear }.
	existingPackages := PackageOrganizer default packageNames copy.

	[
		creator createPackagesIfNecessary.
		creator createClasses: className.
		solverClass := Smalltalk globals at: className asSymbol.
		testClass := Smalltalk globals at: (className , 'Test') asSymbol.

		#(part1: part2:) do: [ :selector |
			self assert: (solverClass includesSelector: selector).
			self assert: ((solverClass >> selector) sourceCode
				beginsWith: selector asString , ' lines').
			self assert: (solverClass new perform: selector with: #('sample')) equals: 0 ].
		#(testPart1WithSample testPart1WithRealData
			testPart2WithSample testPart2WithRealData) do: [ :selector |
			self assert: (testClass includesSelector: selector) ]
	] ensure: [
		{ className , 'Test'. className } do: [ :name |
			Smalltalk globals at: name asSymbol ifPresent: [ :class | class removeFromSystem ] ].
		packageNames do: [ :name |
			(existingPackages includes: name) ifFalse: [
				PackageOrganizer default removePackage: name ] ] ]
]
