Extension { #name : 'Set' }

{ #category : '*AoC-Base' }
Set >> canonicalKey [
	"Return a stable dictionary key without requiring the elements to be sortable.
	The copy also prevents later additions to the receiver from changing the key."

	^ self copy
]
