/**
 * Batch - Move Timecard Win viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.movetimecards.MoveTimecardWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.ComboModel'],
	alias : 'viewmodel.batch-movetimecardwindow-viewmodel',
	stores : {
		/* Move Timecard store declaration */
		targetedBatchComboList : {
			fields : [{
				name : 'batchId',
				type : 'int'
			}, {
				name : 'batchDescription',
				type : 'string'
			}],
			autoDestroy : true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getTargetBatchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});