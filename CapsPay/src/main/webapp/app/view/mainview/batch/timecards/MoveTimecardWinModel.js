/**
 * Batch - Move Timecard Win viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.MoveTimecardWinModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.ComboModel'],
	alias : 'viewmodel.batch-movetimecardwin-viewmodel',
	stores : {
		/* Move Timecard store declaration */
		targetedBatchList : {
			model : 'CapsPay.model.ComboModel',
			autoDestroy : true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getTargetedBatchListList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});