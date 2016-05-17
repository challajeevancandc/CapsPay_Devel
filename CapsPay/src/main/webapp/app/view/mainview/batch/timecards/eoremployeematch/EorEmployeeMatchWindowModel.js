/**
 * Batch - Eor Employee Match Win viewmodel
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.eor.EorEmployeeMatch',
	            'CapsPay.model.batch.Timecard'],
	alias : 'viewmodel.batch-employeematchwindow-viewmodel',
	stores : {
		/*Eor Employee Match store declaration*/
		possibleEorEmployeeMatchList : {
			model : 'CapsPay.model.eor.EorEmployeeMatch',
			autoLoad : false,
			autoDestroy:true,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getPossibleEorEmployeeMatchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});