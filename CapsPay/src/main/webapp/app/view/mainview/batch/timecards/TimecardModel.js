/**
 * Batch - Timecards detail viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.TimecardModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.batch.Timecard', 'CapsPay.model.ComboModel' ],
	alias : 'viewmodel.batch-timecard-viewmodel',
	stores : {
		/* Timecards store declaration */
		timecardList : {
			model : 'CapsPay.model.batch.Timecard',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getTimecardList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		occCodeList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getOccCodeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});