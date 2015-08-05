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
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : 'd'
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
		}
	}

});