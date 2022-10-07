/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.batch.timecards.batcherror.BatchErrorWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.timecard.FringeError'],
	alias : 'viewmodel.batch-timecards-batcherror-batcherror-viewmodel',
	stores : {
		/* store declaration */

		batchErrorList : {
			model : 'CapsPay.model.timecard.FringeError',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getErrorsListForBatch',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		batchWarningList : {
			model : 'CapsPay.model.timecard.FringeError',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getErrorsListForBatch',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	/* declaration end */
	}
});