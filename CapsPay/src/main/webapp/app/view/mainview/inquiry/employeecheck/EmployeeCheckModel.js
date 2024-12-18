/**
 * This class is the view model for the EmployeeCheck view of inquiry section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.inquiry-employeecheck-viewmodel',
	requires : ['CapsPay.model.inquiry.EmployeeCheck'],
	stores : {
		employeeCheckList : {
			model : 'CapsPay.model.inquiry.EmployeeCheck',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : false,
			sorters : [{
				property : 'checkDate',
				direction : 'asc'
			}],
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getEmployeeCheckList',
				simpleSortMode : true,
				startParam : 'startIndex',
				limitParam : 'pageSize',
				sortParam : 'sortColumn',
				directionParam : 'sortOrder',
				actionMethods : {
					read : 'GET'
				},
				jsonData : true,
				reader : {
					type : 'json',
					rootProperty : 'dataList',
					totalProperty : 'total'
				}
			}
		},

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

		// for Drill ID Combo
		drillIdComboList : {
			fields : ['drillId', 'drillIdDescription'],
			data : [{
				"drillId" : "1",
				"drillIdDescription" : "BATCH"
			}, {
				"drillId" : "2",
				"drillIdDescription" : "EMPLOYEE INQUIRY"
			}, {
				"drillId" : "3",
				"drillIdDescription" : "PAYROLL HISTORY INQUIRY"
			}, {
				"drillId" : "4",
				"drillIdDescription" : "EOR-EMPLOYEE"
			}]
		},

		taxYearList : {
			fields : ['yearId', 'yearValue'],
			data : [{
				"yearId" : "2013",
				"yearValue" : "2013"
			}, {
				"yearId" : "2014",
				"yearValue" : "2014"
			}, {
				"yearId" : "2015",
				"yearValue" : "2015"
			}, {
				"yearId" : "2016",
				"yearValue" : "2016"
			}, {
				"yearId" : "2017",
				"yearValue" : "2017"
			}, {
				"yearId" : "2018",
				"yearValue" : "2018"
			}, {
				"yearId" : "2019",
				"yearValue" : "2019"
			}, {
				"yearId" : "2020",
				"yearValue" : "2020"
			}, {
				"yearId" : "2021",
				"yearValue" : "2021"
			}, {
				"yearId" : "2022",
				"yearValue" : "2022"
			}, {
				"yearId" : "2023",
				"yearValue" : "2023"
			},{
				"yearId" : "2024",
				"yearValue" : "2024"
			},{
				"yearId" : "2025",
				"yearValue" : "2025"
			}]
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
	}

});