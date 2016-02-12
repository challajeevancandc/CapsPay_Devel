/**
 * eor employee search viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.common.eoremployeesearch.EorEmployeeSearchModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eoremployeesearch-viewmodel',
	requires : ['CapsPay.model.eor.EorEmployee'],
	stores : {
		// for Employee Search Combo
		eorEmployeeSearchComboList : {
			fields : [ 'searchType', 'searchBy' ],
			data : [ {
				"searchType" : "EmployeeId",
				"searchBy" : "Employee#"
			}, {
				"searchType" : "SSN",
				"searchBy" : "SSN#"
			}, {
				"searchType" : "SSN4LastName",
				"searchBy" : "Last 4 of SSN# + Last Name"
			}, {
				"searchType" : "Names",
				"searchBy" : "Last Name, First Name"
			}, {
				"searchType" : "Phone",
				"searchBy" : "Phone"
			}, {
				"searchType" : "Corp",
				"searchBy" : "Corporation name"
			}, {
				"searchType" : "CorpFedId",
				"searchBy" : "Corporation Federal ID"
			}
			]
		},
		
		eorEmpolyeeSearchList : {
			model : 'CapsPay.model.eor.EorEmployee',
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
				url : 'eorEmployeeController/getEorEmployeeSearchByParams',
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
	/* declaration end */
	}
});