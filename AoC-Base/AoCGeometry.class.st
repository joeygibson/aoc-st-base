Class {
	#name : 'AoCGeometry',
	#superclass : 'Object',
	#category : 'AoC-Base-Geometry',
	#package : 'AoC-Base'
}

{ #category : 'polygons' }
AoCGeometry class >> boundaryLatticePointsOf: points [

	| total |
	self validatePolygon: points.
	total := 0.
	self closedPairsOf: points do: [ :left :right |
		total := total +
			((right x - left x) abs gcd: (right y - left y) abs) ].
	^ total
]

{ #category : 'bounds' }
AoCGeometry class >> boundingRectangleOf: points [

	| minX minY maxX maxY |
	points isEmpty ifTrue: [ self error: 'Cannot bound an empty collection' ].
	minX := points first x.
	maxX := minX.
	minY := points first y.
	maxY := minY.
	points allButFirst do: [ :point |
		minX := minX min: point x.
		maxX := maxX max: point x.
		minY := minY min: point y.
		maxY := maxY max: point y ].
	^ minX @ minY corner: maxX @ maxY
]

{ #category : 'private' }
AoCGeometry class >> closedPairsOf: points do: aBlock [

	1 to: points size do: [ :index |
		aBlock
			value: (points at: index)
			value: (points at: index \\ points size + 1) ]
]

{ #category : 'polygons' }
AoCGeometry class >> latticeInteriorOf: points [

	^ (self polygonArea: points) -
		((self boundaryLatticePointsOf: points) / 2) + 1
]

{ #category : 'bounds' }
AoCGeometry class >> normalizedPoints: points [

	| bounds |
	bounds := self boundingRectangleOf: points.
	^ points collect: [ :point | point - bounds origin ]
]

{ #category : 'lines' }
AoCGeometry class >> orthogonalPointsFrom: start to: end [

	(start x = end x or: [ start y = end y ]) ifFalse: [
		self error: 'The endpoints do not form an orthogonal line' ].
	^ start pointsOnLineTo: end
]

{ #category : 'polygons' }
AoCGeometry class >> perimeterOf: points [

	| total |
	self validatePolygon: points.
	total := 0.
	self closedPairsOf: points do: [ :left :right |
		total := total + (left euclideanDistanceTo: right) ].
	^ total
]

{ #category : 'polygons' }
AoCGeometry class >> polygonArea: points [

	^ (self twicePolygonArea: points) abs / 2
]

{ #category : 'polygons' }
AoCGeometry class >> twicePolygonArea: points [

	| total |
	self validatePolygon: points.
	total := 0.
	self closedPairsOf: points do: [ :left :right |
		total := total + (left x * right y) - (left y * right x) ].
	^ total
]

{ #category : 'private' }
AoCGeometry class >> validatePolygon: points [

	points size < 3 ifTrue: [
		self error: 'A polygon requires at least three points' ]
]
