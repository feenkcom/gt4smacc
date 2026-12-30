Extension { #name : #SmaCCDebugMatchResult }

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtExpandMatchPath: path wanted: wanted under: parent [
	parent
		childrenNodesDo: [ :child | 
			| row expand |
			row := child value.
			expand := row last
					ifNil: [ path includes: row third ]
					ifNotNil: [ :children | 
						children
							anySatisfy: [ :each | (path includes: each third) or: [ wanted includes: each second ] ] ].
			expand
				ifTrue: [ child expand.
					self
						gtExpandMatchPath: path
						wanted: wanted
						under: child ] ]
]

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtMatchElement [
	| pattern argument updating connect |
	pattern := self
			gtMatchPane: 'Pattern'
			roots: {self}
			node: #patternNode.
	argument := self
			gtMatchPane: 'Argument'
			roots: self matchedNodes
			node: #node.
	updating := false.
	connect := [ :source :target | 
		| handler |
		source
			removeEventHandlersSuchThat: [ :each | 
				(each isKindOf: GtPhlowListToSelectHandler)
					ifTrue: [ handler := each.
						true ]
					ifFalse: [ false ] ].
		source
			when: BrSelectionDoubleClicked
			do: [ :event | handler handleEvent: event ].
		source
			when: BrSelectionChanged
			do: [ :event | 
				updating
					ifFalse: [ updating := true.
						[ handler handleEvent: event.
						self gtMatchSelectionFrom: source to: target ]
							ensure: [ updating := false ] ] ] ].
	connect value: (pattern childNamed: #tree) value: (argument childNamed: #tree).
	connect value: (argument childNamed: #tree) value: (pattern childNamed: #tree).
	^ BrHorizontalPane new
		matchParent;
		addChild: pattern as: #pattern;
		addChild: argument as: #argument;
		yourself
]

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtMatchFor: aView [
	<gtView>
	^ aView explicit
		title: 'Match';
		priority: 1;
		question: 'Where did the pattern fail to match the argument?';
		stencil: [ self gtMatchElement ]
]

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtMatchPane: title roots: roots node: nodeBlock [
	| tree |
	tree := GtPhlowView empty columnedTree
			items: [ roots
					collect: [ :item | 
						self
							gtMatchRow: {'self'.
									#node.
									nodeBlock value: item}
							item: item ] ];
			children: [ :row | 
				row last
					ifNil: [ (patternNode gtChildrenOf: row first)
							collect: [ :each | self gtMatchRowsFor: each parent: row ] ] ];
			column: 'Node'
				text: [ :each :index :column :theme | 
					self
						gtMatchRowText: each value first first
						row: each value
						theme: theme ];
			column: 'Type'
				text: [ :each :index :column :theme | 
					self
						gtMatchRowText: (self gtMatchTypeFor: each value first)
						row: each value
						theme: theme ];
			expandSuchThat: [ :treeNode :row | 
				row last
					ifNil: [ row third matched == false and: [ row third children notEmpty ] ]
					ifNotNil: [ :children | children anySatisfy: [ :child | child third matched == false ] ] ];
			send: [ :row | row first last ];
			asElement.
	tree children first id: #tree.
	^ BrVerticalPane new
		matchParent;
		addChild: (BrLabel new
				aptitude: BrGlamorousLabelAptitude new bold;
				text: title;
				margin: (BlInsets left: 10));
		addChild: tree;
		yourself
]

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtMatchRow: descriptor item: item [
	| result |
	result := (item isKindOf: SmaCCDebugMatchResult)
			ifTrue: [ item ]
			ifFalse: [ item matchResult ].
	^ {descriptor.
		item.
		result.
		nil}
]

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtMatchRowText: string row: row theme: theme [
	| text status |
	text := string asString asRopedText.
	status := row third ifNotNil: [ :result | result matched ].
	row last
		ifNotNil: [ :children | 
			| states |
			states := children collect: [ :each | each third matched ].
			status := (states includes: false)
					ifTrue: [ false ]
					ifFalse: [ (states includes: true) ifTrue: [ true ] ] ].
	status
		ifNil: [ text foreground: theme button disabledTextColor ]
		ifNotNil: [ status ifFalse: [ text foreground: theme status errorTextForeground ] ].
	^ text
]

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtMatchRowsFor: descriptor parent: row [
	| item child |
	item := row second.
	(#(nodes tokens) includes: descriptor second)
		ifTrue: [ ^ {descriptor.
				nil.
				nil.
				(patternNode gtChildrenOf: descriptor)
					collect: [ :each | self gtMatchRowsFor: each parent: row ]} ].
	child := (item isKindOf: SmaCCDebugMatchResult)
			ifTrue: [ item patternChildFor: descriptor last ]
			ifFalse: [ item matchResult nodeChildFor: descriptor last ].
	^ self gtMatchRow: descriptor item: child
]

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtMatchSelectionFrom: source to: target [
	| wanted path indices |
	wanted := IdentitySet new.
	path := IdentitySet new.
	source selectedItems
		do: [ :row | 
			row third
				ifNotNil: [ :match | 
					| result |
					result := match.
					row second == match
						ifTrue: [ wanted addAll: result matchedNodes ]
						ifFalse: [ result patternNode ifNotNil: [ wanted add: result ] ].
					[ result parent notNil ]
						whileTrue: [ result := result parent.
							path add: result ] ] ].
	wanted ifEmpty: [ ^ target deselectAll ].
	self
		gtExpandMatchPath: path
		wanted: wanted
		under: target viewModel root.
	indices := OrderedCollection new.
	target viewModel root
		allChildrenNodesDepthFirstDo: [ :node | (wanted includes: node value second) ifTrue: [ indices add: node indexInTree ] ].
	indices sort.
	indices ifEmpty: [ ^ target deselectAll ].
	indices size = 1
		ifTrue: [ target selectOne: indices first ]
		ifFalse: [ target selectSeveral: indices ].
	target
		scrollToIndex: indices first
		snap: (indices size > 1
				ifTrue: [ BlInfiniteSnapStrategy start ]
				ifFalse: [ BlInfiniteSnapStrategy any ])
		smooth: false
]

{ #category : #'*GT4SmaCC-Inspector' }
SmaCCDebugMatchResult >> gtMatchTypeFor: descriptor [
	descriptor second = #node ifTrue: [ ^ descriptor last class name ].
	descriptor second = #token
		ifTrue: [ ^ 'token: "' , descriptor last source asString , '"' ].
	^ ''
]
