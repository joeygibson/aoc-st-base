"
Stateless graph-search algorithms. Neighbor blocks receive a node. Cost blocks
receive the current node and a neighbor.
"
Class {
	#name : 'AoCGraphSearch',
	#superclass : 'Object',
	#category : 'AoC-Base-Algorithms',
	#package : 'AoC-Base'
}

{ #category : 'breadth first' }
AoCGraphSearch class >> breadthFirstFrom: start neighbors: neighborsBlock [

	^ self breadthFirstFrom: start neighbors: neighborsBlock goal: nil
]

{ #category : 'breadth first' }
AoCGraphSearch class >> breadthFirstFrom: start neighbors: neighborsBlock goal: goalBlock [

	| queue distances predecessors current |
	queue := OrderedCollection with: start.
	distances := Dictionary newFrom: { start -> 0 }.
	predecessors := Dictionary new.

	[ queue isNotEmpty ] whileTrue: [
		current := queue removeFirst.
		(goalBlock notNil and: [ goalBlock value: current ]) ifTrue: [
			^ AoCSearchResult
				start: start
				distances: distances
				predecessors: predecessors ].
		(neighborsBlock value: current) do: [ :neighbor |
			(distances includesKey: neighbor) ifFalse: [
				distances at: neighbor put: (distances at: current) + 1.
				predecessors at: neighbor put: current.
				queue addLast: neighbor ] ] ].

	^ AoCSearchResult
		start: start
		distances: distances
		predecessors: predecessors
]

{ #category : 'components' }
AoCGraphSearch class >> connectedComponentsOf: nodes neighbors: neighborsBlock [

	| remaining components start result component |
	remaining := nodes asSet.
	components := OrderedCollection new.
	[ remaining isNotEmpty ] whileTrue: [
		start := remaining anyOne.
		result := self breadthFirstFrom: start neighbors: [ :node |
			(neighborsBlock value: node) select: [ :each |
				remaining includes: each ] ].
		component := result reachableNodes asSet.
		components add: component.
		remaining removeAll: component ].
	^ components asArray
]

{ #category : 'dijkstra' }
AoCGraphSearch class >> dijkstraFrom: start neighbors: neighborsBlock cost: costBlock [

	^ self
		dijkstraFrom: start
		neighbors: neighborsBlock
		cost: costBlock
		goal: nil
]

{ #category : 'dijkstra' }
AoCGraphSearch class >> dijkstraFrom: start neighbors: neighborsBlock cost: costBlock goal: goalBlock [

	| queue distances predecessors entry current currentDistance |
	queue := AoCPriorityQueue new.
	queue add: start priority: 0.
	distances := Dictionary newFrom: { start -> 0 }.
	predecessors := Dictionary new.

	[ queue isNotEmpty ] whileTrue: [
		entry := queue removeMinEntry.
		currentDistance := entry key.
		current := entry value.
		currentDistance <= (distances at: current) ifTrue: [
			(goalBlock notNil and: [ goalBlock value: current ]) ifTrue: [
				^ AoCSearchResult
					start: start
					distances: distances
					predecessors: predecessors ].
			(neighborsBlock value: current) do: [ :neighbor |
				| edgeCost candidate |
				edgeCost := costBlock value: current value: neighbor.
				edgeCost < 0 ifTrue: [
					self error: 'Dijkstra edge costs must not be negative' ].
				candidate := currentDistance + edgeCost.
				candidate <
					(distances at: neighbor ifAbsent: [ Float infinity ]) ifTrue: [
					distances at: neighbor put: candidate.
					predecessors at: neighbor put: current.
					queue add: neighbor priority: candidate ] ] ] ].

	^ AoCSearchResult
		start: start
		distances: distances
		predecessors: predecessors
]

{ #category : 'breadth first' }
AoCGraphSearch class >> distancesFrom: start neighbors: neighborsBlock [

	^ (self breadthFirstFrom: start neighbors: neighborsBlock) distances
]

{ #category : 'breadth first' }
AoCGraphSearch class >> floodFillFrom: start neighbors: neighborsBlock [

	^ (self breadthFirstFrom: start neighbors: neighborsBlock)
		reachableNodes asSet
]

{ #category : 'ordering' }
AoCGraphSearch class >> topologicalSort: nodes dependencies: dependencyBlock [
	"dependencyBlock returns the prerequisites of each node."

	| nodeSet indegrees dependents ready result dependencies |
	nodeSet := nodes asSet.
	indegrees := Dictionary new.
	dependents := Dictionary new.
	nodeSet do: [ :node |
		dependents at: node put: OrderedCollection new ].
	nodeSet do: [ :node |
		dependencies := (dependencyBlock value: node) select: [ :each |
			nodeSet includes: each ].
		indegrees at: node put: dependencies size.
		dependencies do: [ :dependency |
			(dependents at: dependency) add: node ] ].

	ready := OrderedCollection new.
	indegrees keysAndValuesDo: [ :node :count |
		count = 0 ifTrue: [ ready add: node ] ].
	result := OrderedCollection new.
	[ ready isNotEmpty ] whileTrue: [
		| node |
		node := ready removeFirst.
		result add: node.
		(dependents at: node) do: [ :dependent |
			indegrees at: dependent put: (indegrees at: dependent) - 1.
			(indegrees at: dependent) = 0 ifTrue: [ ready add: dependent ] ] ].

	result size = nodeSet size ifFalse: [
		self error: 'The graph contains a cycle' ].
	^ result asArray
]
