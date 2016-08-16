/**
 * Batch - Timecards detail viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.TimecardModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.batch.Timecard', 'CapsPay.model.project.ProjectEmployeeOccupation'],
	alias : 'viewmodel.batch-timecard-viewmodel',
	stores : {
		/* Timecards store declaration */
		timecardList : {
			model : 'CapsPay.model.batch.Timecard',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : false,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getTimecardsList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortDirection',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'data',
					totalProperty : 'total'
				}
			}
		},
		occupationCodeList : {
			model : 'CapsPay.model.project.ProjectEmployeeOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getOccupationCodeList',
				async : false,
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});