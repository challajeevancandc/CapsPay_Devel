/**
 * This class is the view model for the ConsecDayRules view of the application.
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.consecdayrules.ConsecDayRulesModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.ConsecDayRules', 'CapsPay.model.rules.ConsecDayPayBand'],
	alias : 'viewmodel.rules-consecdayrules-viewmodel',
	stores : {
		/* Consec Day Rules store declaration */
		consecDayRuleList : {
			model : 'CapsPay.model.rules.ConsecDayRules',
			autoDestroy : true,
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'consecDayRulesController/getConsecDayRuleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		consecDayRuleEfectiveDateComboList : {
			fields : [{
				name : 'id',
				type : 'int'
			}, {
				name : 'effectiveDate',
				type : 'string'
			}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'consecDayRulesController/getConsecDayRuleEfectiveDateComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Consec Pay Band combo list
		payBandList : {
			model : 'CapsPay.model.rules.ConsecDayPayBand',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'consecDayPayBandController/getConsecDayPayBandComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// for Pension Code Combo list
		pensionCodeList : {
			fields : ['pensionCode', 'pensionCodeDesc'],
			data : [{
				"pensionCode" : "NONE",
				"pensionCodeDesc" : "NONE  - No Pension"
			}, {
				"pensionCode" : "PAID",
				"pensionCodeDesc" : "PAID  - Paid Hours"
			}, {
				"pensionCode" : "GUAR",
				"pensionCodeDesc" : "GUAR  - Guaranteed Hours"
			}, {
				"pensionCode" : "MCALL",
				"pensionCodeDesc" : "MCALL - Minimum Call Hours"
			}, {
				"pensionCode" : "HALF",
				"pensionCodeDesc" : "HALF  - Guaranteed Hours divided by 2 (Half Day)"
			}, {
				"pensionCode" : "FLAT",
				"pensionCodeDesc" : "FLAT  - Entered Hours"
			}, {
				"pensionCode" : "GROSS",
				"pensionCodeDesc" : "GROSS  - Guaranteed Gross"
			}
			// ...
			]
		}
	/* declaration end */
	}
});