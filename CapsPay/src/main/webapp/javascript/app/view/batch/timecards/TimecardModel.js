/**
 * Batch - Timecards detail viewmodel
 * @author kshahu
 */
Ext.define('CapsPay.view.batch.timecards.TimecardModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.batch.Timecard','CapsPay.model.ComboModel' ],
	alias : 'viewmodel.batch-timecard-viewmodel',
	stores : {
		/*Timecards store declaration*/
		timecardList : {
			model : 'CapsPay.model.batch.Timecard',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		occCodeList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});