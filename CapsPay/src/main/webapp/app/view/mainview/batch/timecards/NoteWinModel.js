/**
 * Batch - Timecard Note Win viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.NoteWinModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.batch.Note' ],
	alias : 'viewmodel.batch-notewin-viewmodel',
	stores : {
		/* Timecard note store declaration */
		timecardNoteList : {
			model : 'CapsPay.model.batch.Note',
			autoDestroy : true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'preInvoiceAuditController/getInvoiceNotes',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});