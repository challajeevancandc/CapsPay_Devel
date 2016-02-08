/**
 * This class is the view model for the EmployeeCheck view of inquiry section in
 * main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.inquiry-employeecheck-viewmodel',
	requires : [ 'CapsPay.model.inquiry.EmployeeCheck' ],
	stores : /*{
		employeeCheckList : {
			model : 'CapsPay.model.inquiry.EmployeeCheck',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'employeeCheckController/getEmployeeCheckList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},*/
		
		{
			employeeCheckList : {
			model : 'CapsPay.model.inquiry.EmployeeCheck',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : true,
			sorters : [ {
				property : 'checkNumber',
				direction : 'asc'
			} ],
			proxy : {
				type : 'ajax',
				url : 'employeeCheckController/getEmployeeCheckList',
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
		empSearchComboList : {
			fields : [ 'empSearch', 'empSearchParam' ],
			data : [ {
				"empSearch" : "idEmployee",
				"empSearchParam" : "Employee#"
			}, {
				"empSearch" : "SSN",
				"empSearchParam" : "SSN#"
			}, {
				"empSearch" : "SSN4LastName",
				"empSearchParam" : "Last 4 of SSN# + Last Name"
			}, {
				"empSearch" : "Names",
				"empSearchParam" : "Last Name, First Name"
			}, {
				"empSearch" : "Phone",
				"empSearchParam" : "Phone"
			}, {
				"empSearch" : "Corp",
				"empSearchParam" : "Corporation name"
			}, {
				"empSearch" : "CorpFedId",
				"empSearchParam" : "Corporation Federal ID"
			}
			// ...
			]
		},

		// for Drill ID Combo
		drillIdComboList : {
			fields : [ 'drillId', 'drillIdDescription' ],
			data : [ {
				"drillId" : "1",
				"drillIdDescription" : "BATCH"
			}, {
				"drillId" : "4",
				"drillIdDescription" : "EMPLOYEE CHECK INQUIRY"
			}, {
				"drillId" : "5",
				"drillIdDescription" : "PAYROLL HISTORY INQUIRY"
			}, {
				"drillId" : "6",
				"drillIdDescription" : "EOR-EMPLOYEE"
			}
			// ...
			]
		},

		taxYearList : {
			fields : [ 'yearId', 'yearValue' ],
			data : [ {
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
			} ]
		}
	}

});