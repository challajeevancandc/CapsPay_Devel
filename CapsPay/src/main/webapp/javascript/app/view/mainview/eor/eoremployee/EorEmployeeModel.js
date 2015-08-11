/**
 * Main's eor - Eor Employee details viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.ComboModel' ],
	alias : 'viewmodel.eor-eoremployee-viewmodel',
	stores : {
		/*Garnishments store */
		garnishmentsList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		commentGarnishmentsList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		//For Garnishment Type Combo List
		garnishmentTypeList : {
			fields : [ 'garnishType', 'garnishTypeDesc' ],
			data : [ {
				"garnishType" : "IRS_LEVY",
				"garnishTypeDesc" : "IRS Levy"
			},{
				"garnishType" : "CHILD_SUPPORT",
				"garnishTypeDesc" : "Child Support"
			},{
				"garnishType" : "BANKRUPTCY",
				"garnishTypeDesc" : "Bankruptcy"
			},{
				"garnishType" : "STATE",
				"garnishTypeDesc" : "State"
			},{
				"garnishType" : "OTHER",
				"garnishTypeDesc" : "Other"
			},{
				"garnishType" : "CREDIT",
				"garnishTypeDesc" : "Credit"
			},{
				"garnishType" : "OTHER_IRS",
				"garnishTypeDesc" : "OTHER_IRS"
			},{
				"garnishType" : "OTHER_STATE",
				"garnishTypeDesc" : "OTHER_STATE"
			},{
				"garnishType" : "SPOUSAL_SUPPORT",
				"garnishTypeDesc" : "Spousal Support"
			}
			// ...
			]
		},
		//For Garnishment Inactive Reason Combo List
		garnishmentInactiveReasonList : {
			fields : [ 'inactive', 'inactiveDescription' ],
			data : [ {
				"inactive" : "TEMPORARY",
				"inactiveDescription" : "Temporarily Suspended"
			},{
				"inactive" : "COMPLETED",
				"inactiveDescription" : "Completed"
			},{
				"inactive" : "CANCELLED",
				"inactiveDescription" : "Cancelled"
			},{
				"inactive" : "BANKRUPTCY",
				"inactiveDescription" : "Bankruptcy Order received"
			}
			// ...
			]
		},
		// Deduction Store Declaration
		deductionList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		deductionCommentList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		//For Inactive Reason Combo List
		deductionInactiveReasonList : {
			fields : [ 'inactive', 'inactiveDescription' ],
			data : [ {
				"inactive" : "AWAITING",
				"inactiveDescription" : "Awaiting Approval"
			},{
				"inactive" : "TEMPORARY",
				"inactiveDescription" : "Temporarily Disabled"
			},{
				"inactive" : "CANCELLED",
				"inactiveDescription" : "Cancelled"
			},{
				"inactive" : "FULLYRECOUPED",
				"inactiveDescription" : "Fully Recouped"
			}
			// ...
			]
		},
		//for When to deduct Combo list
		deductionWhentoDeductList:{
			fields: ['whentoDeduct', 'whentoDeductDesc'],
		    data : [
		        {"whentoDeduct":"PC", "whentoDeductDesc":"Per Pay Check"},
		        {"whentoDeduct":"AP", "whentoDeductDesc":"Per Work Period"}
		        //...
		    ]
		},
		//for Calculate On Combo list
		deductionCalcOnList:{
			fields: ['calcOnValue', 'calcOnDescription'],
		    data : [
		        {"calcOnValue":"G", "calcOnDescription":"Gross"},
		        {"calcOnValue":"TG", "calcOnDescription":"Taxable Gross"},
		        {"calcOnValue":"PG", "calcOnDescription":"Pensionable Gross"},
		        {"calcOnValue":"SG", "calcOnDescription":"Scale Gross"},
		        {"calcOnValue":"STG", "calcOnDescription":"Straight Time Gross"},
		        {"calcOnValue":"STH", "calcOnDescription":"Straight Time Hours"},
		        {"calcOnValue":"H", "calcOnDescription":"Hours"},
		        {"calcOnValue":"D", "calcOnDescription":"Day"},
		        {"calcOnValue":"F", "calcOnDescription":"Flat"}
		        //...
		    ]
		},
		//for Calc By Combo list
		deductionCalcByList:{
			fields: ['calcByValue', 'calcByDescription'],
		    data : [
		        {"calcByValue":"P", "calcByDescription":"Percentage"},
		        {"calcByValue":"F", "calcByDescription":"Flat"}
		        //...
		    ]
		},
		
		/*Direct Deposit store */
		directDepositList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		commentDirectDepositList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		//for Account type Combo list
		accountTypeList : {
			fields: ['accType', 'accTypeDesc'],
		    data : [
		        {"accType":"C", "accTypeDesc":"CHECKIND"},
		        {"accType":"S", "accTypeDesc":"SAVINGS"}
		        //...
		    ]
		},

		
		/* clients store declaration */
		clientsList : {
			model : 'CapsPay.model.ComboModel',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'eorEmployeeController/getClientsList',
				reader : {
					type : 'json',
					rootProperty : ''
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
		}
	/* declaration end */
	}
});