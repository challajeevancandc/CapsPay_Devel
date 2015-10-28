/**
 * Project - batch Note Win viewmodel
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.mainview.project.batches.NoteWinModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.project.Note' ],
	alias : 'viewmodel.project-notewin-viewmodel',
	stores : {
		/* batch note store declaration */
		batchNoteList : {
			model : 'CapsPay.model.project.Note',
			autoDestroy : true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'batchController/getBatchNoteList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});