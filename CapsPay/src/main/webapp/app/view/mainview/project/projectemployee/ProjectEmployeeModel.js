/**
 * Main's project - Project Employees viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.project.ProjectEmployee' ],
	alias : 'viewmodel.project-projectemployee-viewmodel',
	stores : {
		/* ProjectEmployees store declaration */
		projectEmployeesList : {
			model : 'CapsPay.model.project.ProjectEmployee',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [ {
				property : 'lastName',
				direction : 'asc'
			} ],
			proxy : {
				type : 'ajax',
				url : 'projectEmployeeController/getProjectEmployeeList',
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
		
		//for hire location combo list
		hireLocationComboList : {
			model : 'CapsPay.model.system.HireLocation',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'hireLocationController/getHireLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});