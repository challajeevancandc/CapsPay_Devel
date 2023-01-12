/**
 * eor employee search viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.common.eoremployeesearch.EorEmployeeSearchModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eoremployeesearch-viewmodel',
	requires : ['CapsPay.model.eor.EorEmployee', 'CapsPay.model.eor.EorEmployeeExternal'],
	stores : {
		// for Employee Search Combo
		eorEmployeeSearchComboList : {
			fields : ['searchType', 'searchBy'],
			data : [{
				"searchType" : "SSN",
				"searchBy" : "SSN#"
			}, {
				"searchType" : "AlternateEmployeeID",
				"searchBy" : "ETC Employee ID"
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
			}, {
				"searchType" : "ClientEmployeeID",
				"searchBy" : "Client Employee ID (Alt ID, Client ID)"
			}]
		},

		eorEmpolyeeSearchList : {
			model : 'CapsPay.model.eor.EorEmployee',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : false,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [{
				property : 'lastName',
				direction : 'asc'
			}],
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
		},

		eorEmpolyeeExternalSearchList : {
			model : 'CapsPay.model.eor.EorEmployeeExternal',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeExternalSearch',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		// For Eor Employee Customer Num search
		eorEmployeeCustomerNum : {
			fields : [{
				name : 'clientId',
				type : 'int'
			}, {
				name : 'amCustomerNum',
				type : 'string'
			}],
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getEorEmployeeCustomerNum',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});