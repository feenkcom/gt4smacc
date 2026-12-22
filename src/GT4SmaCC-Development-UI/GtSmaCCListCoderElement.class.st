Class {
	#name : #GtSmaCCListCoderElement,
	#superclass : #BrVerticalPane,
	#instVars : [
		'grammarCoder'
	],
	#category : #'GT4SmaCC-Development-UI-UI'
}

{ #category : #'instance creation' }
GtSmaCCListCoderElement class >> onCoder: aGrammarCoder [
	^ self new
		coder: aGrammarCoder;
		yourself
]

{ #category : #ui }
GtSmaCCListCoderElement >> actionBar [
	^ BrToolbar new
		aptitude: BrGlamorousToolbarAptitude new;
		padding: (BlInsets
				top: 0
				left: 10
				bottom: 5
				right: 10);
		addItems: (self actions
				collect: [ :each | 
					BrButton new
						beSmallSize;
						aptitude: BrGlamorousButtonWithIconAptitude;
						label: each title;
						icon: each icon asElement;
						action: each action ])
]

{ #category : #ui }
GtSmaCCListCoderElement >> actions [
	^ {GtCoderAction new
			title: 'Accept' translated;
			icon: BrGlamorousVectorIcons accept;
			action: [ :button | self compileParser ];
			yourself}
]

{ #category : #ui }
GtSmaCCListCoderElement >> buildElement [
	self matchParent.
	self
		addChild: (self coderListElementClass new
					defaultFilter: self defaultFilter;
					group: self group;
					yourself)
			as: #list;
		addChild: self compilationBar.
	self
		addShortcut: (BlShortcutWithAction new
				combination: BlKeyCombination primaryS;
				action: [ self compileParser ])
]

{ #category : #accessing }
GtSmaCCListCoderElement >> coder [
	^ grammarCoder
]

{ #category : #'initialize-release' }
GtSmaCCListCoderElement >> coder: aGrammarCoder [
	grammarCoder := aGrammarCoder.
	grammarCoder weak
		when: GtSmaCCCoderRulesChangedAnnouncement
		send: #updateList
		to: self.
	self buildElement
]

{ #category : #ui }
GtSmaCCListCoderElement >> coderListElementClass [
	^ self subclassResponsibility
]

{ #category : #ui }
GtSmaCCListCoderElement >> compilationBar [
	| element |
	element := BlElement new.
	element layout: BlLinearLayout horizontal.
	element
		constraintsDo:
			[ :c | 
			c horizontal matchParent.
			c vertical fitContent ].
	element addChild: self actionBar as: #actionBar.
	^ element
]

{ #category : #actions }
GtSmaCCListCoderElement >> compileParser [
	| issues |
	grammarCoder isValid ifFalse: [ ^ self showErrors ].
	issues := grammarCoder compileParser.
	issues hasIssues ifTrue: [ self phlow spawnObject: issues ]
]

{ #category : #accessing }
GtSmaCCListCoderElement >> defaultFilter [
	^ self userData at: #defaultFilter ifAbsent: [  ]
]

{ #category : #accessing }
GtSmaCCListCoderElement >> defaultFilter: aFilter [
	self userData at: #defaultFilter put: aFilter.
	self
		childNamed: #list
		ifFound: [ :element | element defaultFilter: aFilter ]
		ifNone: [  ]
]

{ #category : #accessing }
GtSmaCCListCoderElement >> group [
	^ self subclassResponsibility
]

{ #category : #ui }
GtSmaCCListCoderElement >> listElement [
	| list |
	list := BrSimpleList new.
	list vFitContent.
	list stencil: [ :each :index | each asElement ].
	list items: self group coders.
	list clipChildren: false.
	^ list asScrollableElement
]

{ #category : #ui }
GtSmaCCListCoderElement >> showDefinition: aString [
	| grammar |
	grammar := GtSmaCCGrammar forDefinition: aString.
	grammarCoder grammar notNil
		ifTrue: [ grammar parserClassName: grammarCoder grammar parserClassName.
			grammar scannerClassName: grammarCoder grammar scannerClassName ].
	grammarCoder grammar: grammar.
	self updateList
]

{ #category : #private }
GtSmaCCListCoderElement >> showErrors [
]

{ #category : #ui }
GtSmaCCListCoderElement >> updateList [
	self
		childNamed: #list
		ifFound: [ :element | element updateFilters ]
		ifNone: [  ]
]
