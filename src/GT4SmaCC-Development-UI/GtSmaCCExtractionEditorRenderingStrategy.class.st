Class {
	#name : #GtSmaCCExtractionEditorRenderingStrategy,
	#superclass : #BrTextAdornmentAttributeSyncRenderingStrategy,
	#category : #'GT4SmaCC-Development-UI-UI'
}

{ #category : #private }
GtSmaCCExtractionEditorRenderingStrategy >> affect: aPiece in: anEditorElement [
	| editor action invalidStyle |
	editor := super affect: aPiece in: anEditorElement.
	editor constraintsDo: [ :c | c minWidth: 12 ].
	editor
		addAptitude: (BrGlamorousWithExplicitTooltipAptitude
				text: 'Start with a letter or underscore. Use only letters, digits and underscores.').
	action := self attribute renameAction.
	invalidStyle := BrStyleCommonAptitude new
			when: [ :state | state focused and: BrEditorModeState editable ]
			style: [ :style | style border: (BlBorder paint: editor theme status errorBorderColor width: 1) ].
	action
		when: GtRenameActionAnnouncement
		do: [ :event | 
			event eventType = #textUpdated
				ifTrue: [ (action newName isEmpty or: [ action isValid ])
						ifTrue: [ invalidStyle isAttachedToWidget
								ifTrue: [ editor removeAptitude: invalidStyle ] ]
						ifFalse: [ invalidStyle isAttachedToWidget
								ifFalse: [ editor addAptitude: invalidStyle ] ] ] ]
		for: editor.
	^ editor
]
