Class {
	#name : #GtSmaCCCoderByScripterExamples,
	#superclass : #Object,
	#category : #'GT4SmaCC-Examples-Coder'
}

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> addMissingProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self addMissingRule: 'Missing'.
	self assert: (scripter model ruleNamed: 'Missing') isProductionRule.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> addMissingRule: name [
	| scripter |
	scripter := self liveGrammarFor: 'Start : ' , name , ';'.
	self assert: (scripter model ruleNamed: name) isNil.
	scripter click
		// GtSmaCCCoderElement;
		play.
	scripter click
		label: 'Define ' , name;
		// GtSmaCCCoderElement;
		// #editor;
		// BrButton;
		play.
	scripter assert
		// GtSmaCCCoderListElement;
		value: [ :list | (list group coders collect: #name) asBag ]
			equals: [ {'Start'.
					name} asBag ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> addMissingToken [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self addMissingRule: '<missing>'.
	self assert: (scripter model ruleNamed: '<missing>') isTokenRule.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> assertActiveBranch: active inactive: inactive in: scripter [
	scripter assert
		label: 'Match only ' , active;
		// GtSmaCCTokenSimulatorElement;
		value: [ :sim | 
				| text positions |
				text := sim displayedGroup coders first sourceEditor text.
				positions := self
						underlinedPositionsIn: text
						color: BrGlamorousColors successBackgroundColor.
				{active.
					inactive}
					collect: [ :branch | positions includes: (text asString findString: branch) ] ]
			equals: [ #(true false) ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> assertParseRows: labels in: scripter [
	scripter assert
		label: 'Check the visible parse tree';
		// GtSmaCCParserSimulatorElement;
		value: [ :sim | 
				| model |
				model := sim parseTreeElement viewModel.
				(1 to: model itemCount)
					collect: [ :index | (sim labelFor: (model itemAt: index) value) asString ] ]
			equals: [ labels ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> assertStartRule: source valid: valid in: scripter [
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		value: [ :editor | editor text asString ] equals: [ source ];
		play.
	self assert: (scripter model ruleNamed: 'Start') source equals: source.
	self assert: (scripter model ruleNamed: 'Start') isValid equals: valid
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> assertUnusedReferenced: referenced in: scripter [
	self
		assert: (scripter model ruleNamed: 'Unused') isReferenced
		equals: referenced.
	scripter assert
		label: 'Only unreferenced productions can be deleted';
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Unused' ] ];
		// #deleteButton;
		value: [ :button | button visibility ]
			equals: [ referenced ifTrue: [ BlVisibility hidden ] ifFalse: [ BlVisibility visible ] ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> cancelTokenRename [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: '<word>' in: scripter.
	(scripter keyPress: BlKeyboardKey arrowRight) play.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryR;
		play.
	scripter type
		text: 'key';
		play.
	scripter assert
		// GtRenameEditor;
		value: [ :editor | editor text asString ] equals: [ 'keyword' ];
		play.
	(scripter keyPress: BlKeyboardKey escape) play.
	scripter assert
		label: 'Escape closes the inline rename editor';
		// GtRenameEditor;
		notExists;
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		value: [ :editor | editor text asString ] equals: [ '<word> : [a-z]+;' ];
		play.
	self assert: (scripter model ruleNamed: '<keyword>') isNil.
	#('Start' 'Unused')
		do: [ :name | self assert: (scripter model ruleNamed: name) source equals: name , ' : <word>;' ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> collapsedInvalidProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self invalidProduction.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		combination: BlKeyCombination primaryReturn;
		play.
	scripter assert
		// #syntaxError;
		satisfies: [ :button | button width > 0 and: [ button parent parent isCollapsed ] ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> correctProductionError [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self revealProductionError.
	scripter type
		text: ';';
		play.
	self
		assertStartRule: 'Start : <word>;'
		valid: true
		in: scripter.
	scripter assert
		// #syntaxError;
		notExists;
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		satisfies: [ :editor | 
			(self
				underlinedPositionsIn: editor text
				color: BrGlamorousColors errorBorderColor) isEmpty ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> editProductionAndSimulate [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: 'Start' in: scripter.
	self replaceExpandedRuleWith: 'Start : <word> ":" <word>;' in: scripter.
	self simulateExpandedRuleIn: scripter.
	scripter click
		// #testInput;
		play.
	scripter type
		text: 'key:value';
		play.
	self assertParseRows: #('Start' 'key' ':' 'value') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> editProductionReferences [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: 'Start' in: scripter.
	self assertUnusedReferenced: false in: scripter.
	self replaceExpandedRuleWith: 'Start : Unused;' in: scripter.
	self assertUnusedReferenced: true in: scripter.
	self replaceExpandedRuleWith: 'Start : <word>;' in: scripter.
	self assertUnusedReferenced: false in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> editTokenAndSimulate [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: '<word>' in: scripter.
	self replaceExpandedRuleWith: '<word> : [0-9]+;' in: scripter.
	self
		assert: (scripter model ruleNamed: '<word>') source
		equals: '<word> : [0-9]+;'.
	self simulateExpandedRuleIn: scripter.
	scripter click
		// #testInput;
		play.
	scripter type
		text: '42';
		play.
	scripter assert
		// GtSmaCCTokenSimulatorElement;
		satisfies: [ :sim | 
			| text |
			text := sim displayedGroup coders first sourceEditor text.
			(self
				underlinedPositionsIn: text
				color: BrGlamorousColors successBackgroundColor)
				includes: (text asString findString: '[0-9]') ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> expandRule: name in: scripter [
	scripter click
		label: 'Expand ' , name;
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = name ] ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterRules [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	scripter click
		// #filter;
		// #editor;
		play.
	scripter type
		text: 'unused';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtSmaCCCoderListElement;
		value: [ :list | (list group coders collect: #name) asArray ]
			equals: [ #('Unused') ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> incompleteParse [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self openPairSimulator.
	scripter type
		text: 'ab:';
		play.
	self assertParseRows: #('Incomplete' 'ab' ':') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> invalidProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: 'Start' in: scripter.
	scripter editor
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		moveToEnd;
		play.
	(scripter keyPress: BlKeyboardKey backspace) play.
	self
		assertStartRule: 'Start : <word>'
		valid: false
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> liveGrammar [
	<gtExample>
	<return: #BlScripter>
	^ self
		liveGrammarFor: '<word> : [a-z]+;
Start : <word>;
Unused : <word>;'
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> liveGrammarFor: source [
	| scripter |
	scripter := BlScripter new.
	scripter extent: 1200 @ 750.
	scripter set
		model: [ GtSmaCCGrammar forDefinition: source ];
		play.
	scripter set
		element: [ :grammar | 
			GtPagerSettings usedPager
				createWrappedOn: (BrFrame new
						matchParent;
						addChild: (grammar gtLiveFor: GtPhlowView empty) asElement;
						yourself) ];
		onModel;
		play.
	scripter assert
		// GtSmaCCGrammarCoderElement;
		exists;
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> moveParserInputCursor [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self openPairSimulator.
	scripter type
		text: 'ab:x';
		play.
	#('x' ':' 'ab')
		withIndexDo: [ :expected :index | 
			index > 1 ifTrue: [ (scripter keyPress: BlKeyboardKey arrowLeft) play ].
			scripter assert
				label: 'Select the token at the cursor';
				// GtSmaCCParserSimulatorElement;
				value: [ :sim | sim parseTreeElement selectedItems collect: [ :each | sim labelFor: each ] ]
					equals: [ {expected} ];
				play ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> openPairSimulator [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<word> : [a-z]+;
Start : <word> ":" <word>;'.
	self openSimulatorFor: 'Start' in: scripter.
	scripter click
		// GtSmaCCParserSimulatorElement;
		// #testInput;
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> openParserSimulator [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self openSimulatorFor: 'Start' in: scripter.
	scripter assert
		// GtSmaCCParserSimulatorElement;
		value: [ :sim | sim testEditor text asString ] equals: [ '' ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> openSimulatorFor: name in: scripter [
	self expandRule: name in: scripter.
	self simulateExpandedRuleIn: scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> openTokenSimulator [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self openSimulatorFor: '<word>' in: scripter.
	scripter assert
		// GtSmaCCTokenSimulatorElement;
		value: [ :sim | sim testEditor text asString ] equals: [ '' ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> parserSelectionPositionsIn: text [
	^ ((1 to: text size)
		select: [ :i | 
			(text attributesAt: i)
				anySatisfy: [ :a | (a isKindOf: BlTextHighlightAttribute) and: [ a id = 'smacc-parser-selection' ] ] ])
		asArray
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> recoverParserError [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self incompleteParse.
	scripter type
		text: ':';
		play.
	self assertParseRows: #('Error' 'ab' ':' ':') in: scripter.
	(scripter keyPress: BlKeyboardKey backspace) play.
	self assertParseRows: #('Incomplete' 'ab' ':') in: scripter.
	scripter type
		text: 'xyz';
		play.
	self assertParseRows: #('Start' 'ab' ':' 'xyz') in: scripter.
	scripter assert
		label: 'Clear the error after fixing the input';
		// #testInput;
		value: [ :input | 
				self
					underlinedPositionsIn: input editor text
					color: BrGlamorousColors errorBorderColor ]
			equals: [ #() ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> recoverTokenError [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self runTokenSimulator.
	scripter type
		text: '1d';
		play.
	scripter assert
		label: 'Mark the invalid suffix';
		// #testInput;
		value: [ :input | 
				self
					underlinedPositionsIn: input editor text
					color: BrGlamorousColors errorBorderColor ]
			equals: [ #(4 5) ];
		play.
	(scripter keyPress: BlKeyboardKey arrowLeft) play.
	(scripter keyPress: BlKeyboardKey backspace) play.
	scripter assert
		// #testInput;
		value: [ :input | input editor text asString ] equals: [ 'abcd' ];
		play.
	scripter assert
		label: 'Clear the error after correction';
		// #testInput;
		value: [ :input | 
				self
					underlinedPositionsIn: input editor text
					color: BrGlamorousColors errorBorderColor ]
			equals: [ #() ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> removeProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	scripter click
		label: 'Remove the unused production';
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Unused' ] ];
		// #deleteButton;
		play.
	scripter assert
		// GtSmaCCCoderListElement;
		value: [ :list | (list group coders collect: #name) asArray ]
			equals: [ #('<word>' 'Start') ];
		play.
	self assert: (scripter model ruleNamed: 'Unused') isNil.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> renameToken [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: '<word>' in: scripter.
	(scripter keyPress: BlKeyboardKey arrowRight) play.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryR;
		play.
	scripter type
		text: 'key';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	self assert: (scripter model ruleNamed: '<word>') isNil.
	self assert: (scripter model ruleNamed: '<keyword>') isReferenced.
	#('Start' 'Unused')
		do: [ :name | 
			self
				assert: (scripter model ruleNamed: name) source
				equals: name , ' : <keyword>;' ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> replaceExpandedRuleWith: source in: scripter [
	scripter editor
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		selectAll;
		play.
	scripter type
		text: source;
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		value: [ :e | e text asString ] equals: [ source ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> revealProductionError [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self collapsedInvalidProduction.
	scripter click
		// #syntaxError;
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		satisfies: [ :editor | editor hasFocus and: [ editor editor cursors first position = editor text size ] ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> runParserSimulator [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self openParserSimulator.
	scripter click
		// #testInput;
		play.
	scripter type
		text: 'abc';
		play.
	scripter assert
		label: 'Parse a word under Start';
		// GtSmaCCParserSimulatorElement;
		value: [ :sim | 
				| root |
				root := sim parseTreeElement viewModel root childrenNodes first.
				{sim labelFor: root value.
					sim labelFor: root childrenNodes first value} ]
			equals: [ #('Start' 'abc') ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> runTokenSimulator [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self openTokenSimulator.
	scripter click
		// #testInput;
		play.
	scripter type
		text: 'abc';
		play.
	scripter assert
		// GtSmaCCTokenSimulatorElement;
		value: [ :sim | sim testEditor text asString ] equals: [ 'abc' ];
		play.
	scripter assert
		label: 'Underline the matching character class';
		// GtSmaCCTokenSimulatorElement;
		satisfies: [ :sim | 
			| text |
			text := sim displayedGroup coders first sourceEditor text.
			(text attributesAt: (text asString findString: '[a-z]'))
				anySatisfy: [ :a | a isKindOf: BlTextUnderlineAttribute ] ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> selectParseTreeNode [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self openPairSimulator.
	scripter type
		text: 'ab:xyz';
		play.
	self assertParseRows: #('Start' 'ab' ':' 'xyz') in: scripter.
	{'ab' -> #(1 2).
		'Start' -> #(1 2 3 4 5 6).
		'xyz' -> #(4 5 6)}
		do: [ :pair | 
			scripter click
				label: 'Select ' , pair key;
				// #parseTree;
				// [ :e | (e isKindOf: BrLabel) and: [ e text asString = pair key ] ];
				play.
			scripter assert
				label: 'Highlight only the selected source range';
				// #testInput;
				value: [ :input | self parserSelectionPositionsIn: input editor text ]
					equals: [ pair value ];
				play ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> selectParserError [
	<gtExample>
	<return: #BlScripter>
	| scripter check |
	scripter := self incompleteParse.
	scripter type
		text: ':';
		play.
	self assertParseRows: #('Error' 'ab' ':' ':') in: scripter.
	check := [ :positions | 
		scripter assert
			label: 'Keep the error underline on the second colon';
			// #testInput;
			value: [ :input | 
					self
						underlinedPositionsIn: input editor text
						color: BrGlamorousColors errorBorderColor ]
				equals: [ #(4) ];
			play.
		scripter assert
			label: 'Highlight the current token independently';
			// #testInput;
			value: [ :input | self parserSelectionPositionsIn: input editor text ]
				equals: [ positions ];
			play ].
	check value: #(4).
	(scripter keyPress: BlKeyboardKey arrowLeft) play.
	check value: #(3).
	(scripter keyPress: BlKeyboardKey arrowRight) play.
	check value: #(4).
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> simulateExpandedRuleIn: scripter [
	scripter click
		label: 'Simulate expanded definition';
		// [ :e | (e isKindOf: BrButton) and: [ e label asString = 'Simulate' ] ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> switchTokenAlternatives [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<choice> : [a-z] | [0-9];
Start : <choice>;'.
	self openSimulatorFor: '<choice>' in: scripter.
	scripter click
		// #testInput;
		play.
	scripter type
		text: 'a';
		play.
	self
		assertActiveBranch: '[a-z]'
		inactive: '[0-9]'
		in: scripter.
	(scripter keyPress: BlKeyboardKey backspace) play.
	scripter type
		text: '7';
		play.
	self
		assertActiveBranch: '[0-9]'
		inactive: '[a-z]'
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> underlinedPositionsIn: text color: color [
	^ ((1 to: text size)
		select: [ :i | 
			(text attributesAt: i)
				anySatisfy: [ :attribute | (attribute isKindOf: BlTextUnderlineAttribute) and: [ attribute color = color ] ] ])
		asArray
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> undoRedoProductionEdit [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self invalidProduction.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryZ;
		play.
	self
		assertStartRule: 'Start : <word>;'
		valid: true
		in: scripter.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryShiftZ;
		play.
	self
		assertStartRule: 'Start : <word>'
		valid: false
		in: scripter.
	scripter type
		text: ';';
		play.
	self
		assertStartRule: 'Start : <word>;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> unexpectedProductionToken [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: 'Start' in: scripter.
	self replaceExpandedRuleWith: 'Start : <word> ) ;' in: scripter.
	scripter click
		// #syntaxError;
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		value: [ :editor | editor editor cursors first position ] equals: [ 15 ];
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		value: [ :editor | 
				self
					underlinedPositionsIn: editor text
					color: BrGlamorousColors errorBorderColor ]
			equals: [ #(16) ];
		play.
	^ scripter
]
