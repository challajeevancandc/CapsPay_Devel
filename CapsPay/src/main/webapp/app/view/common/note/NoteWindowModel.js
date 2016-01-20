/**
 * Project - batch Note Win viewmodel
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.common.note.NoteWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.common.Notes' ],
	alias : 'viewmodel.notewin-viewmodel',
	stores : {
		/* note store declaration */
		noteWindowList : {
			model : 'CapsPay.model.common.Notes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'noteController/getNoteList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});