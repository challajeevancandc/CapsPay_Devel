/**
 * This class is the view model for the ProjectAccrued view of project section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectaccrued.ProjectAccruedModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.project-projectaccrued-viewmodel',
	requires : ['CapsPay.model.project.ProjectAccrued'],
	stores : {

		projectAccruedList : {
			model : 'CapsPay.model.project.ProjectAccrued',
			autoLoad : true,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : false,
			sorters : [{
				property : 'employeeName',
				direction : 'asc'
			}],
			proxy : {
				type : 'ajax',
				url : 'projectAccruedController/getProjectAccruedList',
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
					rootProperty : 'dataList',
					totalProperty : 'dataTotals'
				}
			}
		},
		// Fringe Type and sub type combo list
		fringeTypeList : {
			model : 'CapsPay.model.rules.FringeType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'fringeTypeController/getFringeTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});