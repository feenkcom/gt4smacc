Class {
	#name : #GtSmaCCCoderByScripterExamples,
	#superclass : #Object,
	#category : #'GT4SmaCC-Examples-Coder'
}

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> acceptEmptyInput [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self parserSimulatorFor: 'Start : "a" | ;'.
	scripter type
		text: 'a';
		play.
	self assertParseRows: #('Start' 'a') in: scripter.
	(scripter keyPress: BlKeyboardKey backspace) play.
	scripter assert
		// #testInput;
		value: [ :input | input editor text asString ] equals: [ '' ];
		play.
	self assertParseRows: #('Start') in: scripter.
	scripter type
		text: 'a';
		play.
	self assertParseRows: #('Start' 'a') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> acceptGrammarIn: scripter [
	scripter click
		label: 'Compile the grammar';
		// GtSmaCCGrammarCoderElement;
		// #actionBar;
		// [ :e | (e isKindOf: BrButton) and: [ e label asString = 'Accept' ] ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> addDirective: label in: scripter [
	scripter click
		// #addDefinition;
		play.
	scripter click
		onSpaceRoot;
		// [ :e | (e isKindOf: BrLabel) and: [ e text asString = label ] ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> addFilter: name in: scripter [
	scripter click
		// GtFiltersAddId;
		play.
	scripter click
		onSpaceRoot;
		// [ :e | (e isKindOf: BrLabel) and: [ e text asString = name ] ];
		play
]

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
GtSmaCCCoderByScripterExamples >> addStartDirective [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithAddMenu.
	self addDirective: '%start' in: scripter.
	scripter assert
		// GtSmaCCCoderListElement;
		value: [ :list | list group coders first source ] equals: [ '%start Start;' ];
		play.
	self assert: (scripter model hasDirectiveNamed: 'start').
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
GtSmaCCCoderByScripterExamples >> assertCompletions: names in: scripter [
	scripter assert
		label: 'Check the completion popup';
		onSpaceRoot;
		// #'completion-list';
		value: [ :list | 
				((1 to: list items size)
					collect: [ :index | (list items at: index) displayText asString ]) asSet ]
			equals: [ names asSet ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> assertEditedIdentifierIn: scripter [
	scripter assert
		label: 'Identifier remains expanded with the edited text';
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = '<identifier>' ] ];
		// #editor;
		value: [ :editor | editor text asString ]
			equals: [ self editedIdentifierSource ];
		play.
	self
		assert: (scripter model ruleNamed: '<identifier>') source
		equals: self editedIdentifierSource
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> assertFlags: expected in: scripter [
	| grammar reparsed |
	grammar := scripter model.
	self
		assert: {grammar isGLR.
				grammar isUnicode.
				grammar isCaseInsensitive}
		equals: expected.
	reparsed := GtSmaCCGrammar forDefinition: grammar source.
	self
		assert: {reparsed isGLR.
				reparsed isUnicode.
				reparsed isCaseInsensitive}
		equals: expected.
	#(glr unicode caseInsensitive)
		with: expected
		do: [ :id :active | 
			scripter assert
				// id;
				value: [ :button | button isActivated ] equals: [ active ];
				play ]
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> assertListedRules: names in: scripter [
	scripter assert
		// GtSmaCCCoderListElement;
		value: [ :list | (list group coders collect: #name) asArray ]
			equals: [ names ];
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
GtSmaCCCoderByScripterExamples >> assertReferenceResults: expected in: scripter [
	scripter assert
		label: 'Check the definitions in the references pane';
		// GtSmaCCFilteredCoderElement;
		// GtSmaCCCoderListElement;
		value: [ :list | (list group coders collect: #name) asArray ]
			equals: [ expected ];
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
GtSmaCCCoderByScripterExamples >> browseASTNodeReferences [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithReduceExpressions.
	self
		browseReferencesTo: 'Item'
		inRule: 'Entry'
		using: scripter.
	self assertReferenceResults: #('Entry' 'Alias') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> browseProductionReferences [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self
		browseReferencesTo: 'Name'
		inRule: 'Name'
		using: scripter.
	self assertReferenceResults: #('Start' 'Other') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> browseReferencesTo: selection inRule: rule using: scripter [
	self expandRule: rule in: scripter.
	self selectSource: selection in: scripter.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryN;
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> browseTokenReferences [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: '<word>' in: scripter.
	(scripter keyPress: BlKeyboardKey arrowRight) play.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryN;
		play.
	scripter assert
		// GtSmaCCFilteredCoderElement;
		// GtSmaCCCoderListElement;
		value: [ :list | (list group coders collect: #name) asArray ]
			equals: [ #('Start' 'Unused') ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> browseVariableReferences [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithReduceExpressions.
	self
		browseReferencesTo: 'value'
		inRule: 'Entry'
		using: scripter.
	self assertReferenceResults: #('Entry' 'Other') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> cancelCompletion [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self suggestProduction.
	(scripter keyPress: BlKeyboardKey escape) play.
	scripter assert
		onSpaceRoot;
		// #'completion-list';
		notExists;
		play.
	self
		assertStartRule: 'Start : Na ":" Name;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> cancelExtractProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self expandRule: 'Start' in: scripter.
	self cancelExtractionIn: scripter proposedName: 'Prefix'.
	self assert: scripter model isModified not.
	self
		assertStartRule: 'Start : Name ":" Name;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> cancelExtractionAfterEdit [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self expandRule: 'Start' in: scripter.
	self replaceExpandedRuleWith: 'Start : Name ":" Name Name;' in: scripter.
	self cancelExtractionIn: scripter proposedName: nil.
	self assert: scripter model isModified.
	self
		assertStartRule: 'Start : Name ":" Name Name;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> cancelExtractionIn: scripter proposedName: name [
	| originalSource originalRules |
	originalSource := scripter model source copy.
	originalRules := scripter model rules copy.

	self selectSource: 'Name ":"' in: scripter.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryE;
		play.
	scripter assert
		// GtRenameEditor;
		exists;
		play.
	name
		ifNotNil: [ scripter type
				text: name;
				play ].
	(scripter keyPress: BlKeyboardKey escape) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self assert: scripter model source equals: originalSource.
	self assert: scripter model rules equals: originalRules.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Start' ] ];
		value: [ :element | 
				element coder source
					copyFrom: element coder selectedSourceInterval first
					to: element coder selectedSourceInterval last ]
			equals: [ 'Name ":"' ];
		play.
	self assertListedRules: #('<word>' 'Start' 'Name' 'Other') in: scripter.
	scripter assert
		// #syntaxError;
		notExists;
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> cancelInvalidExtraction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self invalidExtractionName.
	(scripter keyPress: BlKeyboardKey escape) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self assertListedRules: #('<word>' 'Start' 'Name' 'Other') in: scripter.
	self
		assertStartRule: 'Start : Name ":" Name;'
		valid: true
		in: scripter.
	self assert: scripter model isModified not.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> cancelProductionRename [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self
		refactor: 'Name'
		at: 'Name'
		shortcut: BlKeyCombination primaryR
		in: scripter.
	scripter type
		text: 'Part';
		play.
	(scripter keyPress: BlKeyboardKey escape) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self assertListedRules: #('<word>' 'Start' 'Name' 'Other') in: scripter.
	self
		assert: (scripter model ruleNamed: 'Start') source
		equals: 'Start : Name ":" Name;'.
	self assert: (scripter model ruleNamed: 'Other') source equals: 'Other : Name;'.
	self assert: (scripter model ruleNamed: 'Name') source equals: 'Name : <word>;'.
	^ scripter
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
GtSmaCCCoderByScripterExamples >> chooseCompletion [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self suggestMultipleProductions.
	scripter click
		onSpaceRoot;
		// #'completion-list';
		// [ :e | (e isKindOf: BrLabel) and: [ e text asString = 'NameList' ] ];
		play.
	self
		assertStartRule: 'Start : NameList;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> clearStartDirective [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self editStartDirective.
	scripter editor
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		selectAll;
		play.
	(scripter keyPress: BlKeyboardKey backspace) play.
	self assert: (scripter model hasDirectiveNamed: 'start') not.
	self assert: scripter model source equals: 'Start : "a"; Other : "b";'.
	self
		assert: (scripter model startingProductions collect: #name) asArray
		equals: #('Start').
	self assert: (scripter model ruleNamed: 'Other') isReferenced not.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> clearTokenSimulatorInput [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self runTokenSimulator.
	3 timesRepeat: [ (scripter keyPress: BlKeyboardKey backspace) play ].
	scripter assert
		// #testInput;
		value: [ :input | input editor text asString ] equals: [ '' ];
		play.
	scripter assert
		// GtSmaCCTokenSimulatorElement;
		satisfies: [ :sim | 
			(self
				underlinedPositionsIn: sim displayedGroup coders first sourceEditor text
				color: BrGlamorousColors successBackgroundColor) isEmpty ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> collapseTokenReference [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self expandTokenReference.
	scripter click
		// #'smacc--token-expander';
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Start' ] ];
		// GtSmaCCCoderElement;
		notExists;
		play.
	self assertListedRules: #('<word>' 'Start' 'Unused') in: scripter.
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
GtSmaCCCoderByScripterExamples >> combineAndRemoveFilters [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self filterProductions.
	scripter click
		// #filter;
		// #editor;
		play.
	scripter type
		text: 'a';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	self assertListedRules: #('Start') in: scripter.
	self removeFilterAt: 2 in: scripter.
	self assertListedRules: #('<word>' 'Start') in: scripter.
	self removeFilterAt: 1 in: scripter.
	self assertListedRules: #('<word>' 'Start' 'Unused') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> compileAfterCorrection [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammarFor: 'Start : "ok" {42};'.
	self expandRule: 'Start' in: scripter.
	scripter editor
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		moveToEnd;
		play.
	(scripter keyPress: BlKeyboardKey backspace) play.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assert: grammar parserClass isNil.
			scripter click
				// #syntaxError;
				play.
			scripter type
				text: ';';
				play.
			scripter assert
				// #syntaxError;
				notExists;
				play.
			scripter shortcut
				// GtSmaCCGrammarCoderElement;
				combination: BlKeyCombination primaryS;
				play.
			self assert: (grammar parserClass parse: 'ok') equals: 42 ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> compileCaseInsensitiveParser [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammarFor: 'Start : "hello" {42};'.
	scripter assert
		// #caseInsensitive;
		value: [ :toggle | toggle label asString ] equals: [ 'Case insensitive' ];
		play.
	scripter click
		// #caseInsensitive;
		play.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assert: (grammar parserClass parse: 'HeLLo') equals: 42 ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> compileGLRParser [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: 'Start : Left "|" "<" {1} | Right "|" ">" {2};
Left : "a";
Right : "a";'.
	scripter click
		// #glr;
		play.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assert: (grammar parserClass inheritsFrom: SmaCCGLRParser).
			self assert: (grammar parserClass parse: 'a|<') equals: 1.
			self assert: (grammar parserClass parse: 'a|>') equals: 2 ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> compileInvalidProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self invalidProduction.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assertListedRules: #('Start') in: scripter.
			scripter assert
				// #syntaxError;
				exists;
				play.
			self assert: grammar parserClass isNil.
			self assert: grammar scannerClass isNil ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> compileNumberParser [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<number> : [0-9]+;
Start : <number> {''1'' value asNumber};'.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assert: grammar parserClass notNil.
			self assert: grammar parserClass scannerClass == grammar scannerClass.
			self assert: (grammar parserClass parse: '042') equals: 42 ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> compileUnicodeParser [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<letter> : <isLetter>+;
Start : <letter> {''1'' value};'.
	scripter click
		// #unicode;
		play.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assert: (grammar parserClass parse: 'λπ') equals: 'λπ' ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> compileWithUnusedProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assert: grammar parserClass notNil.
			scripter assert
				// GtSmaCCFilteredCoderElement;
				// GtSmaCCCoderListElement;
				value: [ :list | (list group coders collect: #name) asArray ]
					equals: [ #('Unused') ];
				play ].
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> completeAfterDeletion [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<word> : [a-z]+;
Start : <word>;
Unused : <word>;
Unique : <word>;'.
	scripter wait
		// GtSmaCCGrammarCoderElement;
		forElementCondition: [ :e | e coder productionCompletionStrategy hasCompletionEntryFor: 'Unu' ]
			timeout: 3 seconds;
		play.
	scripter click
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Unused' ] ];
		// #deleteButton;
		play.
	self assertListedRules: #('<word>' 'Start' 'Unique') in: scripter.
	self expandRule: 'Start' in: scripter.
	self
		requestCompletion: 'Un'
		replacing: '<word>'
		in: scripter.
	self assertCompletions: #('Unique') in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self
		assertStartRule: 'Start : Unique;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> completeAfterExtraction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self extractProduction.
	self waitForCompletionPrefix: 'Pref' in: scripter.
	self
		requestCompletion: 'Pre'
		replacing: 'Prefix'
		in: scripter.
	self assertCompletions: #('Prefix') in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self
		assertStartRule: 'Start : Prefix Name;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> completeAfterRename [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self renameProduction.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		combination: BlKeyCombination primaryReturn;
		play.
	self expandRule: 'Start' in: scripter.
	self
		requestCompletion: 'Na'
		replacing: 'NamePart'
		in: scripter.
	self assertCompletions: #('NamePart') in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self
		assertStartRule: 'Start : NamePart ":" NamePart;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> completeProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self suggestProduction.
	(scripter keyPress: BlKeyboardKey tab) play.
	scripter assert
		onSpaceRoot;
		// #'completion-list';
		notExists;
		play.
	self
		assertStartRule: 'Start : Name ":" Name;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> completeTokenInProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: 'Start' in: scripter.
	self
		requestCompletion: '<wo'
		replacing: '<word>'
		in: scripter.
	self assertCompletions: #('<word>') in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self
		assertStartRule: 'Start : <word>;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> completeTokenInRegex [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<digit> : [0-9];
<number> : <digit>+;
Start : <number>;'.
	self expandRule: '<number>' in: scripter.
	self
		requestCompletion: '<di'
		replacing: '<digit>'
		in: scripter.
	self assertCompletions: #('<digit>') in: scripter.
	(scripter keyPress: BlKeyboardKey tab) play.
	self
		assert: (scripter model ruleNamed: '<number>') source
		equals: '<number> : <digit>+;'.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> correctInvalidProductionRename [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self
		refactor: 'Name'
		at: 'Name'
		shortcut: BlKeyCombination primaryR
		in: scripter.
	scripter
		doStep: [ :step | 
			step
				label: 'Paste an invalid production name';
				// GtRenameEditor;
				action: [ :editor | 
					editor editor selecter
						all;
						select.
					editor editor paster
						string: 'Prod uction';
						atCursor;
						paste ] ].
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		satisfies: [ :editor | 
			editor hasFocus
				and: [ editor border paint color = editor theme status errorBorderColor ] ];
		play.
	self assert: scripter model isModified not.
	scripter
		doStep: [ :step | 
			step
				// GtRenameEditor;
				action: [ :editor | 
					editor editor selecter
						all;
						select ] ].
	scripter type
		text: '_Part2';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self assert: (scripter model ruleNamed: 'Name') isNil.
	self assert: (scripter model ruleNamed: '_Part2') isReferenced.
	self
		assert: (scripter model ruleNamed: 'Start') source
		equals: 'Start : _Part2 ":" _Part2;'.
	self
		assert: (scripter model ruleNamed: 'Other') source
		equals: 'Other : _Part2;'.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> correctPastedExtractionName [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self startProductionExtraction.
	scripter
		doStep: [ :step | 
			step
				label: 'Paste a name with a space';
				// GtRenameEditor;
				action: [ :editor | 
					editor editor paster
						string: 'Prod uction';
						atCursor;
						paste ] ].
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		satisfies: [ :editor | 
			editor hasFocus
				and: [ editor border paint color = editor theme status errorBorderColor ] ];
		play.
	scripter
		doStep: [ :step | 
			step
				label: 'Select the invalid name';
				// GtRenameEditor;
				action: [ :editor | 
					editor editor selecter
						all;
						select ] ].
	scripter type
		text: '_Rule2';
		play.
	scripter assert
		// GtRenameEditor;
		satisfies: [ :editor | editor border paint color ~= editor theme status errorBorderColor ];
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	self
		assertStartRule: 'Start : _Rule2 Name;'
		valid: true
		in: scripter.
	self assert: (scripter model ruleNamed: '_Rule2') isReferenced.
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
GtSmaCCCoderByScripterExamples >> correctStartDirective [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self invalidStartDirective.
	scripter click
		// #syntaxError;
		play.
	scripter type
		text: ';';
		play.
	scripter assert
		// #syntaxError;
		notExists;
		play.
	self assert: scripter model isValid.
	self
		assert: (scripter model startingProductions collect: #name) asArray
		equals: #('Start' 'Other').
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> correctTokenDefinition [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self invalidTokenDefinition.
	scripter click
		// #syntaxError;
		play.
	scripter type
		text: ';';
		play.
	scripter assert
		// #syntaxError;
		notExists;
		play.
	self assert: (scripter model ruleNamed: '<word>') isValid.
	self assert: scripter model isModified not.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> editInlineJavaScriptReference [
	<gtExample>
	<return: #BlScripter>
	| scripter source |
	scripter := self inspectFilteredJavaScriptReference.
	scripter ifNil: [ ^ nil ].
	source := 'default <identifier> : <identifier_start> <identifier_part>?;'.
	scripter click
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Identifier' ] ];
		// GtSmaCCCoderElement;
		// #editor;
		play.
	scripter editor
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Identifier' ] ];
		// GtSmaCCCoderElement;
		// #editor;
		selectAll;
		play.
	scripter type
		text: source;
		play.
	self assert: (scripter model ruleNamed: '<identifier>') source equals: source.
	scripter click
		// #'smacc--token-expander';
		play.
	self removeFilterAt: 2 in: scripter.
	self scrollToRule: '<identifier>' in: scripter.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = '<identifier>' ] ];
		// #editor;
		value: [ :editor | editor text asString ] equals: [ source ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> editJavaScriptIdentifier [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveJavaScriptGrammar.
	scripter ifNil: [ ^ nil ].
	self scrollToRule: '<identifier>' in: scripter.
	self expandRule: '<identifier>' in: scripter.
	self replaceExpandedRuleWith: self editedIdentifierSource in: scripter.
	self assertEditedIdentifierIn: scripter.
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
GtSmaCCCoderByScripterExamples >> editStartDirective [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self addStartDirective.
	scripter click
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder isDirective ] ];
		play.
	self replaceExpandedRuleWith: '%start Other;' in: scripter.
	self
		assert: (scripter model startingProductions collect: #name) asArray
		equals: #('Start' 'Other').
	self assert: (scripter model ruleNamed: 'Other') isReferenced.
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
GtSmaCCCoderByScripterExamples >> editedIdentifierSource [
	^ 'default <identifier> : <identifier_start> <identifier_part>+;'
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> emptyExtractionName [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self expandRule: 'Start' in: scripter.
	self selectSource: 'Name ":"' in: scripter.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryE;
		play.
	scripter assert
		// GtRenameEditor;
		value: [ :editor | editor text asString ] equals: [ '' ];
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self assert: scripter model isModified not.
	self
		assertStartRule: 'Start : Name ":" Name;'
		valid: true
		in: scripter.
	self assertListedRules: #('<word>' 'Start' 'Name' 'Other') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> enableGrammarFlags [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self assertFlags: #(false false false) in: scripter.
	scripter click
		// #glr;
		play.
	self assertFlags: #(true false false) in: scripter.
	scripter click
		// #unicode;
		play.
	self assertFlags: #(true true false) in: scripter.
	scripter click
		// #caseInsensitive;
		play.
	self assertFlags: #(true true true) in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> excludeDuplicateStartDirective [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self addStartDirective.
	scripter click
		// #addDefinition;
		play.
	scripter assert
		onSpaceRoot;
		// [ :e | (e isKindOf: BrLabel) and: [ e text asString = '%prefix' ] ];
		exists;
		play.
	scripter assert
		onSpaceRoot;
		// [ :e | (e isKindOf: BrLabel) and: [ e text asString = '%start' ] ];
		notExists;
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> expandProductionReference [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<word> : [a-z]+;
Start : Name;
Name : <word>;'.
	self expandRule: 'Start' in: scripter.
	scripter click
		// #'smacc--token-expander';
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Start' ] ];
		// GtSmaCCCoderElement;
		value: [ :nested | 
				{nested isExpanded.
					nested coder source} ]
			equals: [ #(true 'Name : <word>;') ];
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
GtSmaCCCoderByScripterExamples >> expandTokenReference [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: 'Start' in: scripter.
	scripter click
		// #'smacc--token-expander';
		play.
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Start' ] ];
		// GtSmaCCCoderElement;
		value: [ :nested | 
				{nested isExpanded.
					nested coder source} ]
			equals: [ #(true '<word> : [a-z]+;') ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> extractProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self startProductionExtraction.
	scripter type
		text: 'Prefix';
		play.
	scripter assert
		// GtRenameEditor;
		value: [ :editor | editor text asString ] equals: [ 'Prefix' ];
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self
		assertListedRules: #('<word>' 'Start' 'Prefix' 'Name' 'Other')
		in: scripter.
	self assert: (scripter model ruleNamed: 'Prefix') isReferenced.
	self
		assert: (scripter model ruleNamed: 'Prefix') source substrings
		equals: #('Prefix' ':' 'Name' '":"' ';').
	self
		assertStartRule: 'Start : Prefix Name;'
		valid: true
		in: scripter.
	self assert: ((scripter model ruleNamed: 'Prefix') source beginsWith: 'Prefix').
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterASTExpressions [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithReduceExpressions.
	self addFilter: 'Reduce expression' in: scripter.
	self assertListedRules: #('Entry' 'Alias' 'Other') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterCodeExpressions [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self filterASTExpressions.
	self selectRuleFilter: 'Code' in: scripter.
	self assertListedRules: #('Count') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterDefaultExpressions [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self filterASTExpressions.
	self selectRuleFilter: 'Default' in: scripter.
	self assertListedRules: #('Start') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterDefinitionNames [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithReduceExpressions.
	self addFilter: 'Name' in: scripter.
	scripter click
		// (GtFilterNameId indexed: 2);
		// #editor;
		play.
	scripter type
		text: 'wOrD';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	self assertListedRules: #('<word>') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterDirectives [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammarFor: '%left "+"; Start : "a";'.
	self addFilter: 'Rule' in: scripter.
	self selectRuleFilter: 'Directive' in: scripter.
	scripter assert
		// GtSmaCCCoderListElement;
		value: [ :list | (list group coders collect: #source) asArray ]
			equals: [ #('%left "+";') ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterExtractionName [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self startProductionExtraction.
	scripter type
		text: 'Prod uct-ion_2!';
		play.
	scripter assert
		// GtRenameEditor;
		value: [ :editor | editor text asString ] equals: [ 'Production_2' ];
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self
		assertListedRules: #('<word>' 'Start' 'Production_2' 'Name' 'Other')
		in: scripter.
	self assert: (scripter model ruleNamed: 'Production_2') isReferenced.
	self
		assert: (scripter model ruleNamed: 'Production_2') source substrings
		equals: #('Production_2' ':' 'Name' '":"' ';').
	self
		assertStartRule: 'Start : Production_2 Name;'
		valid: true
		in: scripter.
	self
		assert: ((scripter model ruleNamed: 'Production_2') source beginsWith: 'Production_2').
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterInvalidRules [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self invalidProduction.
	self addFilter: 'Errors' in: scripter.
	self assertListedRules: #('Start') in: scripter.
	scripter assert
		// #syntaxError;
		exists;
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterOutJavaScriptEdit [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self editJavaScriptIdentifier.
	scripter ifNil: [ ^ nil ].
	self addFilter: 'Rule' in: scripter.
	scripter assert
		// GtSmaCCCoderListElement;
		satisfies: [ :list | 
			list group coders notEmpty
				and: [ list group coders allSatisfy: #isProductionRule ] ];
		play.
	self removeFilterAt: 2 in: scripter.
	self scrollToRule: '<identifier>' in: scripter.
	self assertEditedIdentifierIn: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterProductions [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self addFilter: 'Rule' in: scripter.
	self assertListedRules: #('Start' 'Unused') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterReferenceResults [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self browseProductionReferences.
	scripter click
		// GtSmaCCFilteredCoderElement;
		// #filter;
		// #editor;
		play.
	scripter type
		text: 'Other';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	self assertReferenceResults: #('Other') in: scripter.
	scripter assert
		// GtSmaCCGrammarCoderElement;
		// GtSmaCCCoderListElement;
		value: [ :list | (list group coders collect: #name) asArray ]
			equals: [ #('<word>' 'Start' 'Name' 'Other') ];
		play.
	^ scripter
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
GtSmaCCCoderByScripterExamples >> filterScannerMethods [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithReduceExpressions.
	self addFilter: 'Scanner methods' in: scripter.
	self assertListedRules: #('<whitespace>') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> filterTokenRename [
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
		text: 'ke y-!';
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
GtSmaCCCoderByScripterExamples >> filterTokens [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self filterProductions.
	self selectRuleFilter: 'Token' in: scripter.
	self assertListedRules: #('<word>') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> grammarWithAddMenu [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := BlScripter new.
	scripter set
		model: [ GtSmaCCGrammar forDefinition: 'Start : "a"; Other : "b";' ];
		play.
	scripter set
		element: [ :grammar | 
			| view coderElement context |
			context := Dictionary new
					at: #coder put: (GtSmaCCGrammarCoder onGrammar: grammar);
					yourself.
			view := SmaCCDefinitionParser
					gtGrammarFor: GtPhlowView empty
					context: context.
			coderElement := view asElement.
			BrVerticalPane new
				matchParent;
				addChild: (view actions first asElement: #yourself withHostElement: coderElement)
					as: #addDefinition;
				addChild: coderElement;
				yourself ];
		onModel;
		play.
	self assertListedRules: #('Start' 'Other') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> grammarWithReduceExpressions [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<whitespace> : \s+;
<word> : [a-z]+;
Start : Entry;
Entry : <word> ''value'' {{Item}};
Alias : <word> ''label'' {{Item}};
Other : <word> ''value'' {{OtherItem}};
Count : <word> {1};'.
	self assert: scripter model isValid.
	self
		assertListedRules: #('<whitespace>' '<word>' 'Start' 'Entry' 'Alias' 'Other' 'Count')
		in: scripter.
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
GtSmaCCCoderByScripterExamples >> inlineAllReferences [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self
		refactor: 'Name'
		at: 'Name'
		shortcut: BlKeyCombination primaryI
		in: scripter.
	self
		assert: (scripter model ruleNamed: 'Start') source
		equals: 'Start : <word> ":" <word>;'.
	self
		assert: (scripter model ruleNamed: 'Other') source
		equals: 'Other : <word>;'.
	self assert: (scripter model ruleNamed: 'Name') isReferenced not.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> inlineAlternatives [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: 'Start : "(" Choice ")";
Choice : "a" | "b";'.
	self
		refactor: 'Start'
		at: 'Choice'
		shortcut: BlKeyCombination primaryI
		in: scripter.
	self
		assertStartRule: 'Start : "(" ( "a" | "b" ) ")";'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> inlineMixedNamedReferences [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: 'Start : Pair Pair ''pair'' Pair;
Pair : "a" "b";'.
	self
		refactor: 'Pair'
		at: 'Pair'
		shortcut: BlKeyCombination primaryI
		in: scripter.
	self
		assert: (scripter model ruleNamed: 'Start') source
		equals: 'Start : "a" "b" Pair ''pair'' "a" "b";'.
	self assert: (scripter model ruleNamed: 'Pair') isReferenced.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> inlineNamedSymbol [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<word> : [a-z]+;
Start : Name ''value'';
Name : <word>;'.
	self
		refactor: 'Start'
		at: 'Name'
		shortcut: BlKeyCombination primaryI
		in: scripter.
	self
		assertStartRule: 'Start : <word> ''value'';'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> inlineOneReference [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self
		refactor: 'Start'
		at: 'Name'
		shortcut: BlKeyCombination primaryI
		in: scripter.
	self
		assertStartRule: 'Start : <word> ":" Name;'
		valid: true
		in: scripter.
	self assert: (scripter model ruleNamed: 'Other') source equals: 'Other : Name;'.
	self assert: (scripter model ruleNamed: 'Name') isReferenced.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> inlineOptionalSequence [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: 'Start : "a" Suffix;
Suffix : | ":" "b";'.
	self
		refactor: 'Start'
		at: 'Suffix'
		shortcut: BlKeyCombination primaryI
		in: scripter.
	self
		assertStartRule: 'Start : "a" ( ":" "b" )?;'
		valid: true
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> inlineRecursiveProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: 'Start : List ":" List;
List : "a" | "a" List;
Other : List;'.
	self
		refactor: 'List'
		at: 'List'
		shortcut: BlKeyCombination primaryI
		in: scripter.
	self
		assert: (scripter model ruleNamed: 'List') source
		equals: 'List : "a" | "a" List;'.
	self
		assert: (scripter model ruleNamed: 'Start') source
		equals: 'Start : ( "a" | "a" List ) ":" ( "a" | "a" List );'.
	self
		assert: (scripter model ruleNamed: 'Other') source
		equals: 'Other : ( "a" | "a" List );'.
	self assert: scripter model isValid.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> inspectFilteredJavaScriptReference [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self editJavaScriptIdentifier.
	scripter ifNil: [ ^ nil ].
	self addFilter: 'Rule' in: scripter.
	self scrollToRule: 'Identifier' in: scripter.
	self expandRule: 'Identifier' in: scripter.
	scripter click
		// #'smacc--token-expander';
		play.
	scripter assert
		label: 'The filtered-out token opens inline with the edited source';
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = 'Identifier' ] ];
		// GtSmaCCCoderElement;
		// #editor;
		value: [ :editor | editor text asString ]
			equals: [ self editedIdentifierSource ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> invalidExtractionName [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self startProductionExtraction.
	scripter type
		text: '9Rule';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		satisfies: [ :editor | editor hasFocus and: [ editor text asString = '9Rule' ] ];
		play.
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
GtSmaCCCoderByScripterExamples >> invalidStartDirective [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self editStartDirective.
	scripter editor
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		moveToEnd;
		play.
	(scripter keyPress: BlKeyboardKey backspace) play.
	scripter assert
		// #syntaxError;
		exists;
		play.
	self assert: scripter model isValid not.
	self
		assert: (scripter model startingProductions collect: #name) asArray
		equals: #('Start').
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> invalidTokenDefinition [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammar.
	self expandRule: '<word>' in: scripter.
	scripter editor
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		moveToEnd;
		play.
	(scripter keyPress: BlKeyboardKey backspace) play.
	scripter assert
		// #syntaxError;
		exists;
		play.
	self assert: (scripter model ruleNamed: '<word>') isValid not.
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
GtSmaCCCoderByScripterExamples >> liveJavaScriptGrammar [
	<gtExample>
	<return: #BlScripter>
	| grammar scripter |
	grammar := GtSmaCCCoderExamples new jsGrammar.
	grammar ifNil: [ ^ nil ].
	scripter := self liveGrammarFor: grammar source.
	scripter assert
		// GtSmaCCCoderListElement;
		satisfies: [ :list | 
			list group coders size > 100
				and: [ list group coders anySatisfy: [ :coder | coder name = '<identifier>' ] ] ];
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
GtSmaCCCoderByScripterExamples >> navigateLeftRecursion [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self simulateLeftRecursion.
	2 timesRepeat: [ (scripter keyPress: BlKeyboardKey arrowLeft) play ].
	self assertParseRows: #('Start' 'Start' 'Start' 'a' 'a' 'a') in: scripter.
	scripter assert
		// #parseTree;
		value: [ :tree | tree selectedItems first sourceInterval ]
			equals: [ 1 to: 1 ];
		play.
	scripter assert
		// #testInput;
		value: [ :input | self parserSelectionPositionsIn: input editor text ]
			equals: [ #(1) ];
		play.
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
GtSmaCCCoderByScripterExamples >> parserSimulatorFor: source [
	| scripter |
	scripter := self liveGrammarFor: source.
	self openSimulatorFor: 'Start' in: scripter.
	scripter click
		// GtSmaCCParserSimulatorElement;
		// #testInput;
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> productionReferences [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<word> : [a-z]+;
Start : Name ":" Name;
Name : <word>;
Other : Name;'.
	self assertListedRules: #('<word>' 'Start' 'Name' 'Other') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> recompileEditedProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammarFor: 'Start : "ok" {1};'.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assert: (grammar parserClass parse: 'ok') equals: 1.
			self expandRule: 'Start' in: scripter.
			self replaceExpandedRuleWith: 'Start : "ok" {2};' in: scripter.
			scripter shortcut
				// GtSmaCCGrammarCoderElement;
				combination: BlKeyCombination primaryS;
				play.
			self assert: (grammar parserClass parse: 'ok') equals: 2 ].
	^ scripter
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
GtSmaCCCoderByScripterExamples >> refactor: rule at: symbol shortcut: shortcut in: scripter [
	self expandRule: rule in: scripter.
	scripter
		doStep: [ :step | 
			step
				label: 'Position cursor on ' , symbol;
				// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
				// #editor;
				action: [ :editor | 
					| start |
					start := editor text asString findString: symbol.
					self assert: start > 0.
					editor editor moveCursorTo: start + symbol size - 1 ] ].
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: shortcut;
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> refuseInlineWithAction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: 'Start : Value;
Value : "a" {1};'.
	self
		refactor: 'Start'
		at: 'Value'
		shortcut: BlKeyCombination primaryI
		in: scripter.
	self
		assertStartRule: 'Start : Value;'
		valid: true
		in: scripter.
	self assert: scripter model isModified not.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> rejectInvalidTokenRename [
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
		text: '9';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		satisfies: [ :editor | editor hasFocus and: [ editor text asString = '9word' ] ];
		play.
	(scripter keyPress: BlKeyboardKey escape) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self assert: scripter model isModified not.
	self assert: (scripter model ruleNamed: '<word>') isReferenced.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> removeFilterAt: index in: scripter [
	scripter mouseMoveOver
		// (GtFilterNameId indexed: index);
		play.
	scripter click
		// (GtFilterNameId indexed: index);
		// #'filter--remove-item';
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> removeGrammarFlags [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self liveGrammarFor: '%glr; %unicode; %ignorecase; Start : "a";'.
	self assertFlags: #(true true true) in: scripter.
	scripter click
		// #caseInsensitive;
		play.
	self assertFlags: #(true true false) in: scripter.
	scripter click
		// #unicode;
		play.
	self assertFlags: #(true false false) in: scripter.
	scripter click
		// #glr;
		play.
	self assertFlags: #(false false false) in: scripter.
	self assert: scripter model source trimBoth equals: 'Start : "a";'.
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
GtSmaCCCoderByScripterExamples >> renameProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self
		refactor: 'Name'
		at: 'Name'
		shortcut: BlKeyCombination primaryR
		in: scripter.
	scripter type
		text: 'Part';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self assert: (scripter model ruleNamed: 'Name') isNil.
	self assert: (scripter model ruleNamed: 'NamePart') isReferenced.
	self
		assert: (scripter model ruleNamed: 'Start') source
		equals: 'Start : NamePart ":" NamePart;'.
	self
		assert: (scripter model ruleNamed: 'Other') source
		equals: 'Other : NamePart;'.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> renameStartDirectiveReference [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self addStartDirective.
	self
		refactor: 'Start'
		at: 'Start'
		shortcut: BlKeyCombination primaryR
		in: scripter.
	scripter type
		text: 'Rule';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	scripter assert
		// GtSmaCCCoderListElement;
		value: [ :list | list group coders first source ]
			equals: [ '%start StartRule;' ];
		play.
	self assert: (scripter model ruleNamed: 'Start') isNil.
	self
		assert: (scripter model startingProductions collect: #name) asArray
		equals: #('StartRule').
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> renameToExistingProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: 'Start : Item {''1''};
Item : "a" {1};
ItemPart : "b" {2};'.
	self
		refactor: 'Item'
		at: 'Item'
		shortcut: BlKeyCombination primaryR
		in: scripter.
	scripter type
		text: 'Part';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	scripter assert
		// GtRenameEditor;
		notExists;
		play.
	self assert: (scripter model rulesNamed: 'ItemPart') size equals: 2.
	self assert: (scripter model ruleNamed: 'Item') isNil.
	self
		assert: (scripter model ruleNamed: 'Start') source
		equals: 'Start : ItemPart {''1''};'.
	self
		withTemporaryCompilerIn: scripter
		do: [ :grammar | 
			self acceptGrammarIn: scripter.
			self assert: (grammar parserClass parse: 'a') equals: 1.
			self assert: (grammar parserClass parse: 'b') equals: 2 ].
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
GtSmaCCCoderByScripterExamples >> repairFilteredProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self filterInvalidRules.
	scripter click
		// #syntaxError;
		play.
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
	self assertListedRules: #('Start') in: scripter.
	(scripter keyPress: BlKeyboardKey arrowLeft) play.
	scripter type
		text: ' <word>';
		play.
	self
		assertStartRule: 'Start : <word> <word>;'
		valid: true
		in: scripter.
	self assertListedRules: #('Start') in: scripter.
	self removeFilterAt: 2 in: scripter.
	self assertListedRules: #('<word>' 'Start' 'Unused') in: scripter.
	self addFilter: 'Errors' in: scripter.
	self assertListedRules: #() in: scripter.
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
GtSmaCCCoderByScripterExamples >> requestCompletion: prefix replacing: source in: scripter [
	self selectSource: source in: scripter.
	scripter type
		text: prefix;
		play.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: (BlKeyCombination builder
				control;
				key: BlKeyboardKey space;
				build);
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> requireNonEmptyInput [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self parserSimulatorFor: 'Start : "a";'.
	scripter type
		text: 'a';
		play.
	self assertParseRows: #('Start' 'a') in: scripter.
	(scripter keyPress: BlKeyboardKey backspace) play.
	scripter assert
		// #testInput;
		value: [ :input | input editor text asString ] equals: [ '' ];
		play.
	self assertParseRows: #('Incomplete') in: scripter.
	scripter type
		text: 'a';
		play.
	self assertParseRows: #('Start' 'a') in: scripter.
	^ scripter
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
GtSmaCCCoderByScripterExamples >> revertGrammarFlags [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self enableGrammarFlags.
	#(unicode caseInsensitive glr)
		do: [ :id | 
			scripter click
				// id;
				play ].
	self assertFlags: #(false false false) in: scripter.
	self assert: scripter model isModified not.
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
GtSmaCCCoderByScripterExamples >> scrollAwayFromJavaScriptEdit [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self editJavaScriptIdentifier.
	scripter ifNil: [ ^ nil ].
	scripter
		doStep: [ :step | 
			step
				label: 'Scroll to the last definition';
				// GtSmaCCCoderListElement;
				action: [ :list | 
					list listElement
						scrollToPosition: list group coders size
						snap: BlInfiniteSnapStrategy end
						smooth: false ] ].
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = '<identifier>' ] ];
		notExists;
		play.
	self scrollToRule: '<identifier>' in: scripter.
	self assertEditedIdentifierIn: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> scrollToRule: name in: scripter [
	scripter
		doStep: [ :step | 
			step
				label: 'Scroll to ' , name;
				// GtSmaCCCoderListElement;
				action: [ :list | 
					| index |
					index := list group coders findFirst: [ :coder | coder name = name ].
					self assert: index > 0.
					list listElement
						scrollToPosition: index
						snap: BlInfiniteSnapStrategy center
						smooth: false ] ].
	scripter assert
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e coder name = name ] ];
		exists;
		play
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
GtSmaCCCoderByScripterExamples >> selectRuleFilter: kind in: scripter [
	scripter click
		// (GtFilterNameId indexed: 2);
		// GtFilterSettingsId;
		play.
	scripter click
		onSpaceRoot;
		// [ :e | (e isKindOf: BrButton) and: [ e label asString = kind ] ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> selectSource: source in: scripter [
	scripter
		doStep: [ :step | 
			step
				label: 'Select ' , source;
				// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
				// #editor;
				action: [ :editor | 
					| offset |
					offset := (editor text asString findString: source) - 1.
					self assert: offset >= 0.
					editor editor selecter
						overwrite;
						from: offset to: offset + source size;
						select ] ]
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> simulateAmbiguousInput [
	<gtExample>
	<return: #BlScripter>
	| scripter results |
	scripter := self
			parserSimulatorFor: '%glr; Start : Left | Right;
Left : "a";
Right : "a";'.
	scripter
		doStep: [ :step | 
			step
				// GtSmaCCParserSimulatorElement;
				action: [ :element | 
					element simulator
						when: GtSmaCCParserSimulationAccept
						doOnce: [ :event | results := event results ]
						for: self ] ].
	scripter type
		text: 'a';
		play.
	self assert: results size equals: 2.
	self
		assert: (results collect: [ :root | root items first rhs productionSymbol name ]) asSet
		equals: #('Left' 'Right') asSet.
	scripter assert
		// GtSmaCCParserSimulatorElement;
		satisfies: [ :sim | sim parseTreeElement viewModel root childrenNodes first value == results first ];
		play.
	self
		assertParseRows: {'Start'.
				results first items first rhs productionSymbol name.
				'a'}
		in: scripter.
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
GtSmaCCCoderByScripterExamples >> simulateExtractedProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self extractProduction.
	self simulateExpandedRuleIn: scripter.
	scripter click
		// #testInput;
		play.
	scripter type
		text: 'ab:cd';
		play.
	scripter assert
		// GtSmaCCParserSimulatorElement;
		value: [ :sim | 
				| root |
				root := sim parseTreeElement viewModel root childrenNodes first.
				{sim labelFor: root value.
					root childrenNodes collect: [ :child | sim labelFor: child value ].
					(sim childrenOf: root childrenNodes first value) asArray
						collect: [ :item | sim labelFor: item ]} ]
			equals: [ #('Start' #('Prefix' 'Name') #('Name' ':')) ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> simulateLeftRecursion [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self parserSimulatorFor: 'Start : Start "a" | "a";'.
	scripter type
		text: 'aaa';
		play.
	self assertParseRows: #('Start' 'Start' 'a') in: scripter.
	scripter assert
		// GtSmaCCParserSimulatorElement;
		value: [ :sim | 
				| root child |
				root := sim parseTreeElement viewModel root childrenNodes first value.
				child := root items first.
				{root sourceInterval.
					child sourceInterval.
					child items first sourceInterval} ]
			equals: [ {1 to: 3.
					1 to: 2.
					1 to: 1} ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> simulateRightRecursion [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self parserSimulatorFor: 'Start : "a" Start | "a";'.
	scripter type
		text: 'aaa';
		play.
	self assertParseRows: #('Start' 'a' 'Start' 'a' 'Start' 'a') in: scripter.
	scripter assert
		// GtSmaCCParserSimulatorElement;
		value: [ :sim | 
				| root child |
				root := sim parseTreeElement viewModel root childrenNodes first value.
				child := root items last.
				{root sourceInterval.
					child sourceInterval.
					child items last sourceInterval} ]
			equals: [ {1 to: 3.
					2 to: 3.
					3 to: 3} ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> simulateWithWhitespace [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			parserSimulatorFor: '<whitespace> : \s+;
<word> : [a-z]+;
Start : <word> ":" <word>;'.
	scripter type
		text: 'ab  :  xyz';
		play.
	self assertParseRows: #('Start' 'ab' ':' 'xyz') in: scripter.
	scripter assert
		// #testInput;
		value: [ :input | self parserSelectionPositionsIn: input editor text ]
			equals: [ #(8 9 10) ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> startProductionExtraction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self expandRule: 'Start' in: scripter.
	self selectSource: 'Name ":"' in: scripter.
	scripter shortcut
		// [ :e | (e isKindOf: GtSmaCCCoderElement) and: [ e isExpanded ] ];
		// #editor;
		combination: BlKeyCombination primaryE;
		play.
	scripter assert
		// GtRenameEditor;
		value: [ :editor | editor text asString ] equals: [ '' ];
		play.
	scripter assert
		// GtRenameEditor;
		satisfies: [ :editor | editor width between: 10 and: 16 ];
		play.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> suggestMultipleProductions [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			liveGrammarFor: '<word> : [a-z]+;
Start : Name;
Name : <word>;
NameList : Name+;'.
	self expandRule: 'Start' in: scripter.
	self
		requestCompletion: 'Na'
		replacing: 'Name'
		in: scripter.
	self assertCompletions: #('Name' 'NameList') in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> suggestProduction [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self productionReferences.
	self expandRule: 'Start' in: scripter.
	self
		requestCompletion: 'Na'
		replacing: 'Name'
		in: scripter.
	self assertCompletions: #('Name') in: scripter.
	^ scripter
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
GtSmaCCCoderByScripterExamples >> toggleASTBadge [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithReduceExpressions.
	self
		toggleBadge: 'AST'
		onRule: 'Entry'
		in: scripter.
	self assertListedRules: #('Entry' 'Alias' 'Other') in: scripter.
	self
		toggleBadge: 'AST'
		onRule: 'Alias'
		in: scripter.
	self
		assertListedRules: #('<whitespace>' '<word>' 'Start' 'Entry' 'Alias' 'Other' 'Count')
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> toggleBadge: label onRule: name in: scripter [
	scripter click
		label: 'Toggle ' , label , ' badge';
		// [ :each | (each isKindOf: GtSmaCCCoderElement) and: [ each coder name = name ] ];
		// #badges;
		// [ :button | (button isKindOf: BrButton) and: [ button label asString = label ] ];
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> toggleBadgeWithSearch [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithReduceExpressions.
	scripter click
		// #filter;
		// #editor;
		play.
	scripter type
		text: 'word';
		play.
	(scripter keyPress: BlKeyboardKey return) play.
	self
		assertListedRules: #('<word>' 'Entry' 'Alias' 'Other' 'Count')
		in: scripter.
	self
		toggleBadge: 'Code'
		onRule: 'Count'
		in: scripter.
	self assertListedRules: #('Count') in: scripter.
	self
		toggleBadge: 'Code'
		onRule: 'Count'
		in: scripter.
	self
		assertListedRules: #('<word>' 'Entry' 'Alias' 'Other' 'Count')
		in: scripter.
	^ scripter
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> toggleScannerMethodBadge [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self grammarWithReduceExpressions.
	self
		toggleBadge: 'Method'
		onRule: '<whitespace>'
		in: scripter.
	self assertListedRules: #('<whitespace>') in: scripter.
	self
		toggleBadge: 'Method'
		onRule: '<whitespace>'
		in: scripter.
	self
		assertListedRules: #('<whitespace>' '<word>' 'Start' 'Entry' 'Alias' 'Other' 'Count')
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

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> waitForCompletionPrefix: prefix in: scripter [
	scripter wait
		// GtSmaCCGrammarCoderElement;
		forElementCondition: [ :element | element coder productionCompletionStrategy hasCompletionEntryFor: prefix ]
			timeout: 3 seconds;
		play
]

{ #category : #examples }
GtSmaCCCoderByScripterExamples >> withTemporaryCompilerIn: scripter do: aBlock [
	| prefix packageName organizer |
	prefix := 'GtSmaCCExample' , UUID new asString36.
	packageName := 'GT4SmaCCTemporary-' , prefix.
	organizer := self class packageOrganizer.
	self assert: (organizer hasPackage: packageName) not.
	scripter model
		package: packageName;
		scannerClassName: (prefix , 'Scanner') asSymbol;
		parserClassName: (prefix , 'Parser') asSymbol.
	self assert: scripter model parserClass isNil.
	self assert: scripter model scannerClass isNil.
	[ aBlock value: scripter model ]
		ensure: [ organizer
				packageNamed: packageName
				ifPresent: [ :package | package removeFromSystem ] ].
	self assert: scripter model parserClass isNil.
	self assert: scripter model scannerClass isNil
]
