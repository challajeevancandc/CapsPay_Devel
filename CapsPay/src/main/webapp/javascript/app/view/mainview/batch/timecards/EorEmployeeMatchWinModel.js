/**
 * Batch - Eor Employee Match Win viewmodel
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.EorEmployeeMatchWinModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.batch.Timecard'],
	alias : 'viewmodel.batch-employeematchwin-viewmodel',
	stores : {
		/*Eor Employee Match store declaration*/
		employeesWithNoEorEmployeeMatchList : {
			model : 'CapsPay.model.batch.Timecard',
			autoDestroy:true,
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getEmployeesWithNoEorEmployeeMatchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		possibleEorEmployeeMatchList : {
			model : 'CapsPay.model.batch.Timecard',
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