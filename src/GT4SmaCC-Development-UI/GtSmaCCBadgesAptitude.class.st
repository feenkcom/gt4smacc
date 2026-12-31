Class {
	#name : #GtSmaCCBadgesAptitude,
	#superclass : #BrAptitude,
	#instVars : [
		'definitionList',
		'badgeList'
	],
	#category : #'GT4SmaCC-Development-UI-Looks'
}

{ #category : #initialization }
GtSmaCCBadgesAptitude >> badgeToggles [
	| toggles |
	toggles := OrderedCollection new.
	widget coder badgeTypes
		do: [ :each | 
			(widget coder grammarItem perform: each last)
				ifTrue: [ toggles
						add: (BrButton new
								layout: BlLinearLayout horizontal alignCenter;
								constraintsDo: [ :c | 
									c horizontal fitContent.
									c vertical exact: 16.
									c padding: (BlInsets all: 6) ];
								margin: (BlInsets
										top: 0
										left: 2
										bottom: 0
										right: 2);
								label: each first asRopedText glamorousRegularFont glamorousRegularSmallSize;
								aptitude: BrGlamorousButtonLabelAptitude;
								when: BlClickEvent
									do: [ :anEvent | definitionList toggleBadgeFilter: each last ];
								yourself) ] ].
	^ toggles
]

{ #category : #accessing }
GtSmaCCBadgesAptitude >> definitionList: anObject [
	definitionList := anObject
]

{ #category : #private }
GtSmaCCBadgesAptitude >> errorBadgeFor: error [
	^ BrButton new
		layout: BlLinearLayout horizontal alignCenter;
		constraintsDo: [ :c | 
			c horizontal fitContent.
			c vertical exact: 17.
			c padding: (BlInsets left: 5 right: 5) ];
		margin: (BlInsets left: 3 right: 4);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		background: BrGlamorousColors paleErrorBackgroundColor;
		label: 'Error' asRopedText glamorousRegularFont glamorousRegularSmallSize bold;
		aptitude: (BrGlamorousButtonLabelAptitude new
				foreground: self theme status errorTextForeground);
		addAptitude: (BrGlamorousWithExplicitTooltipAptitude text: error key);
		action: [ :button | self revealErrorAt: error value first ];
		yourself
]

{ #category : #initialization }
GtSmaCCBadgesAptitude >> initialize [
	super initialize.
	badgeList := BlElement new.
	badgeList layout: BlLinearLayout horizontal.
	badgeList margin: (BlInsets all: 0).
	badgeList
		constraintsDo: [ :c | 
			c horizontal fitContent.
			c vertical fitContent.
			c frame horizontal alignRight.
			c frame vertical alignTop ].
	self
		addChangeAddChildAs: #(badges)
		with: [ badgeList
				removeChildren;
				addChildren: self badgeToggles.
			self updateErrorBadge.
			badgeList ]
]

{ #category : #private }
GtSmaCCBadgesAptitude >> onAttachedTo: anElement [
	super onAttachedTo: anElement.
	widget coder grammarItem weak
		when: GtSmaCCGrammarItemChanged
		send: #refreshErrorBadge
		to: self
]

{ #category : #private }
GtSmaCCBadgesAptitude >> onUninstalledIn: anElement [
	anElement coder grammarItem unsubscribe: self.
	super onUninstalledIn: anElement
]

{ #category : #private }
GtSmaCCBadgesAptitude >> refreshErrorBadge [
	self
		widgetDo: [ :element | 
			element
				enqueueTask: [ widget == element ifTrue: [ self updateErrorBadge ] ] asBlTask ]
]

{ #category : #private }
GtSmaCCBadgesAptitude >> revealErrorAt: position [
	| element |
	element := widget.
	element expand.
	element
		enqueueTask: [ element
				childNamed: #editor
				ifFound: [ :editor | 
					editor requestFocus.
					editor editor moveCursorTo: (position - 1 min: editor text size) ]
				ifNone: [  ] ] asBlTask
]

{ #category : #private }
GtSmaCCBadgesAptitude >> updateErrorBadge [
	| item |
	badgeList
		childNamed: #syntaxError
		ifFound: [ :old | old removeFromParent ]
		ifNone: [  ].
	item := widget coder grammarItem.
	(item syntaxErrorIn: item source)
		ifNotNil: [ :error | badgeList addChild: (self errorBadgeFor: error) as: #syntaxError ]
]
