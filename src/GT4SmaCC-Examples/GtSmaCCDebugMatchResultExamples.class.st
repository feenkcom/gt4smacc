Class {
	#name : #GtSmaCCDebugMatchResultExamples,
	#superclass : #Object,
	#category : #'GT4SmaCC-Examples'
}

{ #category : #examples }
GtSmaCCDebugMatchResultExamples >> matchFailure [
	<gtExample>
	<return: #SmaCCDebugMatchResult>
	| result pane |
	result := SmaCCDebugMatchResult exampleFailure.
	result ifNil: [ ^ nil ].
	pane := (result gtMatchFor: GtPhlowView empty) asElement.
	#(pattern argument)
		do: [ :side | 
			| root |
			root := ((pane childNamed: side) childNamed: #tree) viewModel root
					childrenNodes first.
			self assert: root isExpanded.
			self assert: root childrenNodes first isExpanded.
			self assert: root childrenNodes first childrenNodes first isExpanded not.
			self assert: root childrenNodes second isExpanded not.
			self assert: root childrenNodes third isExpanded not ].
	^ result
]

{ #category : #examples }
GtSmaCCDebugMatchResultExamples >> matchSelection [
	<gtExample>
	<return: #BrHorizontalPane>
	| result pane pattern argument revealed |
	result := self matchSuccess.
	result ifNil: [ ^ nil ].
	pane := (result gtMatchFor: GtPhlowView empty) asElement.
	pattern := (pane childNamed: #pattern) childNamed: #tree.
	argument := (pane childNamed: #argument) childNamed: #tree.
	argument
		when: BrAlignedScrollToItemWish
		do: [ :event | revealed := event index ].
	pattern viewModel root childrenNodes first expand.
	self
		assert: pattern viewModel root childrenNodes first childrenNodes fourth value first
				first
		equals: #arguments.
	pattern viewModel root childrenNodes first childrenNodes fourth expand.
	pattern selectOne: 8.
	self assert: argument viewModel root childrenNodes first isExpanded.
	self assert: argument selectedIndices asArray equals: #(8 9).
	self assert: revealed equals: 8.
	argument selectOne: 9.
	self assert: pattern selectedIndices asArray equals: #(8).
	self assert: argument selectedIndices asArray equals: #(9).
	argument selectOne: 3.
	self assert: pattern selectedIndices isEmpty.
	pattern selectOne: 8.
	^ pane
]

{ #category : #examples }
GtSmaCCDebugMatchResultExamples >> matchSuccess [
	<gtExample>
	<return: #SmaCCDebugMatchResult>
	| result pane |
	result := SmaCCDebugMatchResult exampleSuccess.
	result ifNil: [ ^ nil ].
	pane := (result gtMatchFor: GtPhlowView empty) asElement.
	#(pattern argument)
		do: [ :side | 
			| root |
			root := ((pane childNamed: side) childNamed: #tree) viewModel root
					childrenNodes first.
			self assert: root isExpanded not.
			root expand.
			self assert: root childrenNodes notEmpty.
			self assert: (root childrenNodes noneSatisfy: #isExpanded) ].
	^ result
]
