/**
 * Batch - Eor Employee Match Win viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.timecards.eoremployeematch.EorEmployeeMatchWindowModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.eor.EorEmployeeMatch', 'CapsPay.model.batch.Timecard'],
	alias : 'viewmodel.batch-employeematchwindow-viewmodel',
	stores : {
		/* Eor Employee Match store declaration */
		possibleEorEmployeeMatchList : {
			model : 'CapsPay.model.eor.EorEmployeeMatch',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getPossibleEorEmployeeMatchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		unmatchedEorEmployeeMatchList : {
			model : 'CapsPay.model.batch.Timecard',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : false,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getUnmatchedTimecardsList',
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
		}
	}
});