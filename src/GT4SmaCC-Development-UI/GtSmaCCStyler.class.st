Class {
	#name : #GtSmaCCStyler,
	#superclass : #BlTextStyler,
	#instVars : [
		'startingState',
		'coder'
	],
	#category : #'GT4SmaCC-Development-UI-Styler'
}

{ #category : #formatting }
GtSmaCCStyler class >> formatAST: aText [
	aText foreground: Color green muchDarker
]

{ #category : #formatting }
GtSmaCCStyler class >> formatComment: aText [
	aText foreground: Color lightGray
]

{ #category : #formatting }
GtSmaCCStyler class >> formatDirective: aText [
	aText foreground: Color veryDarkGray
]

{ #category : #formatting }
GtSmaCCStyler class >> formatDirectiveKeyword: aText [
	aText bold
]

{ #category : #formatting }
GtSmaCCStyler class >> formatKeyword: aText [
	aText foreground: Color magenta
]

{ #category : #formatting }
GtSmaCCStyler class >> formatMissing: aText [
	aText foreground: Color red
]

{ #category : #formatting }
GtSmaCCStyler class >> formatProduction: aText [
	aText foreground: Color purple
]

{ #category : #formatting }
GtSmaCCStyler class >> formatProductionDefinition: aText [
	aText bold.
	self formatProduction: aText
]

{ #category : #formatting }
GtSmaCCStyler class >> formatRepeat: aText [
	aText
		foreground: Color black;
		bold
]

{ #category : #formatting }
GtSmaCCStyler class >> formatToken: aText [
	aText foreground: Color blue
]

{ #category : #formatting }
GtSmaCCStyler class >> formatTokenDefinition: aText [
	aText bold.
	self formatToken: aText
]

{ #category : #formatting }
GtSmaCCStyler class >> formatVariableName: aText [
	aText foreground: Color green muchDarker lighter
]

{ #category : #accessing }
GtSmaCCStyler >> coder [
	^ coder
]

{ #category : #accessing }
GtSmaCCStyler >> coder: smaccCoder [
	coder := smaccCoder
]

{ #category : #accessing }
GtSmaCCStyler >> grammarCoder [
	^ coder owner
]

{ #category : #testing }
GtSmaCCStyler >> hasExpandableRuleNamed: aString [
	^ (self grammarCoder ruleNamed: aString) notNil
]

{ #category : #'initialize-release' }
GtSmaCCStyler >> initialize [
	super initialize.
	startingState := 1.
]

{ #category : #private }
GtSmaCCStyler >> privateStyle: aText [
	[ | ast |
	text := aText.
	ast := SmaCCDefinitionParser
			parseWithErrors: aText asString
			startingAt: startingState.
	coder highlighter
		ifNotNil: [ :highlighter | highlighter style: aText ast: ast ].
	self syntaxStylingVisitor styleNode: ast using: self ]
		on: Error
		do: [ :ex | ex return ].
	self styleSyntaxErrorIn: aText.
	^ aText
]

{ #category : #accessing }
GtSmaCCStyler >> scannerClass [
	^ self grammarCoder scannerClass
]

{ #category : #accessing }
GtSmaCCStyler >> startingState [
	^ startingState
]

{ #category : #accessing }
GtSmaCCStyler >> startingState: anInteger [
	startingState := anInteger
]

{ #category : #private }
GtSmaCCStyler >> style: aText ast: anAST [
	text := aText.
	[ [ coder highlighter
		ifNotNil: [ :highlighter | highlighter style: aText ast: anAST ].
	self syntaxStylingVisitor styleNode: anAST using: self ]
		on: Error
		do: [ :ex | ex return ] ] ensure: [ text := nil ]
]

{ #category : #private }
GtSmaCCStyler >> styleSyntaxErrorIn: aText [
	| source |
	(coder isNil or: [ aText isEmpty ]) ifTrue: [ ^ self ].
	source := aText asString.
	(coder grammarItem syntaxErrorIn: source)
		ifNotNil: [ :error | 
			| start stop |
			start := error value first.
			stop := error value last min: source size.
			start > stop
				ifTrue: [ [ stop > 1 and: [ (source at: stop) isSeparator ] ]
						whileTrue: [ stop := stop - 1 ].
					start := stop.
					[ start > 1 and: [ (source at: start - 1) isSeparator not ] ]
						whileTrue: [ start := start - 1 ] ].
			(start between: 1 and: stop)
				ifTrue: [ (aText from: start to: stop)
						attributes: {BlTextUnderlineAttribute new
									wavy;
									color: BrGlamorousColors errorBorderColor;
									yourself} ] ]
]

{ #category : #private }
GtSmaCCStyler >> syntaxStylingVisitor [
	^ GtSmaCCCoderStylingVisitor new
]

{ #category : #accessing }
GtSmaCCStyler >> text [
	^ text
]
