/**
 * Main's inquiry - Payroll History viewmodel
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistoryModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.inquiry-payrollhistory-viewmodel',
			requires : [ 'CapsPay.model.inquiry.StateTax',
					'CapsPay.model.inquiry.LocalTax',
					'CapsPay.model.inquiry.Deduction',
					'CapsPay.model.inquiry.EFTAccount'],
			stores : {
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
				stateTaxList : {
					model : 'CapsPay.model.inquiry.StateTax',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'payrollHistoryController/getStateTaxList',
						reader : {
							type : 'json',
							rootProperty : 'd'
						}
					}
				},
				localTaxList : {
					model : 'CapsPay.model.inquiry.LocalTax',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'payrollHistoryController/getLocalTaxList',
						reader : {
							type : 'json',
							rootProperty : 'd'
						}
					}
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
				},
				taxDeductionList : {
					model : 'CapsPay.model.inquiry.Deduction',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'payrollHistoryController/getTaxDeductionList',
						reader : {
							type : 'json',
							rootProperty : 'd'
						}
					}
				},
				employeeEftAccountList:{
					model : 'CapsPay.model.inquiry.EFTAccount',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'payrollHistoryController/getEFTAccountList',
						reader : {
							type : 'json',
							rootProperty : 'd'
						}
					}
				}
			}

		});