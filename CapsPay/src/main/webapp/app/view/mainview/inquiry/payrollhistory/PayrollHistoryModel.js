/**
 * Main's inquiry - Payroll History viewmodel
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistoryModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.inquiry-payrollhistory-viewmodel',
	requires : ['CapsPay.model.inquiry.StateTax', 'CapsPay.model.inquiry.LocalTax', 'CapsPay.model.inquiry.Deduction', 'CapsPay.model.inquiry.EFTAccount'],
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

		stateTaxList : {
			model : 'CapsPay.model.inquiry.StateTax'
		},
		localTaxList : {
			model : 'CapsPay.model.inquiry.LocalTax'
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
		taxDeductionList : {
			model : 'CapsPay.model.inquiry.Deduction'
		},
		employeeEftAccountList : {
			model : 'CapsPay.model.inquiry.EFTAccount'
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