/**
 * This class is the view model for the Employee view of inquiry section in main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employee.EmployeeModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.inquiry-employee-viewmodel',
	requires : ['CapsPay.model.inquiry.Employee'],
	stores : {
		employeeList : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,// Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : false,
			sorters : [{
				property : 'checkDate',
				direction : 'DESC'
			}],
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getEmployeeInquiryList',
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

		// for Consolidate Combo
		consolidateByComboList : {
			fields : ['consolidateBy', 'consolidateByDescription'],
			data : [{
				"consolidateBy" : "N",
				"consolidateByDescription" : "None"
			}, {
				"consolidateBy" : "B",
				"consolidateByDescription" : "Batch #"
			}, {
				"consolidateBy" : "C",
				"consolidateByDescription" : "Check #"
			}]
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

		clientComboList : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getClientListOfEmployee',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		projectComboList : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getProjectListOfEmployee',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		batchComboList : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getBatchListOfEmployee',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		unionComboList : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getUnionComboDetails',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		performanceTypeCmb : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getPerformanceTypeComboDetails',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		payTypeCmb : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'submitReportController/getPayTypeComboDetails',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Drill ID Combo
		drillIdComboList : {
			fields : ['drillId', 'drillIdDescription'],
			data : [{
				"drillId" : "1",
				"drillIdDescription" : "BATCH"
			}, {
				"drillId" : "2",
				"drillIdDescription" : "EMPLOYEE CHECK INQUIRY"
			}, {
				"drillId" : "3",
				"drillIdDescription" : "PAYROLL HISTORY INQUIRY"
			}, {
				"drillId" : "4",
				"drillIdDescription" : "EOR-EMPLOYEE"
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
		},

		batchTypeList : {
			fields : ['batchType', 'batchTypeDesc'],
			data : [{
				"batchType" : "Crew",
				"batchTypeDesc" : "Crew"
			}, {
				"batchType" : "Actors",
				"batchTypeDesc" : "Actors"
			}, {
				"batchType" : "Extras",
				"batchTypeDesc" : "Extras"
			}, {
				"batchType" : "Accr-Payout",
				"batchTypeDesc" : "Accr-Payout"
			}, {
				"batchType" : "Adjustment",
				"batchTypeDesc" : "Adjustment"
			}, {
				"batchType" : "Reissue-Checks",
				"batchTypeDesc" : "Reissue-Checks"
			}, {
				"batchType" : "FeeOnly",
				"batchTypeDesc" : "FeeOnly"
			}, {
				"batchType" : "PensionOnly",
				"batchTypeDesc" : "PensionOnly"
			}
			// ...
			]
		}
	}

});