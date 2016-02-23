/**
 * This class is the view model for the Employee view of inquiry section in main
 * app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employee.EmployeeModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.inquiry-employee-viewmodel',
	requires : [ 'CapsPay.model.inquiry.Employee' ],
	stores : {
		employeeList : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			autoDestroy : true,
			remoteSort : true,
			pageSize : 100,//Helper.getDefaultPageSize(),
			startIndex : 0,
			remoteFilter : false,
			sorters : [ {
				property : 'checkDate',
				direction : 'DESC'
			} ],
			proxy : {
				type : 'ajax',
				url : 'employeeInquiryController/getEmployeeInquiryList',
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
					totalProperty : 'dataTotals'
				}
			}
		},

		// for Consolidate Combo
		consolidateByComboList : {
			fields : [ 'consolidateBy', 'consolidateByDescription' ],
			data : [ {
				"consolidateBy" : "N",
				"consolidateByDescription" : "None"
			}, {
				"consolidateBy" : "B",
				"consolidateByDescription" : "Batch #"
			}, {
				"consolidateBy" : "C",
				"consolidateByDescription" : "Check #"
			}
			// ...
			]
		},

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
		
		clientComboList : {
			model : 'CapsPay.model.inquiry.Employee',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'employeeInquiryController/getClientListOfEmployee',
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
				url : 'employeeInquiryController/getProjectListOfEmployee',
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
				url : 'employeeInquiryController/getBatchListOfEmployee',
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
				url : 'employeeInquiryController/getUnionComboDetails',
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
				url : 'employeeInquiryController/getPerformanceTypeComboDetails',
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
				url : 'employeeInquiryController/getPayTypeComboDetails',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Drill ID Combo
		drillIdComboList : {
			fields : [ 'drillId', 'drillIdDescription' ],
			data : [ {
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
			}
			// ...
			]
		}
	}

});