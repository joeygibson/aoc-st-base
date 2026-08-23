Class {
	#name : 'BaselineOfAoCBase',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfAoCBase',
	#package : 'BaselineOfAoCBase'
}

{ #category : 'baselines' }
BaselineOfAoCBase >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			baseline: 'ContainersArray2D'
			with: [
				spec
					loads: #('Containers-Array2D');
					repository: 'github://pharo-containers/Containers-Array2D:dde29393c6a83af8c422b29e0531251ed06690f7/src' ].

		spec
			package: 'AoC-Base'
			with: [ spec requires: #('ContainersArray2D') ];
			package: 'AoC-Base-Tests'
			with: [ spec requires: #('AoC-Base') ].

		spec
			group: 'default' with: #('AoC-Base');
			group: 'Tests' with: #('AoC-Base-Tests') ]
]
