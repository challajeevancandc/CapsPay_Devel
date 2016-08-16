/**
 * Admin's rules - Rest Violation Rules viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.RestViolationRules'],
	alias : 'viewmodel.rules-restviolationrules-viewmodel',
	stores : {
		/* RestViolationRules store declaration */
		restViolationRulesList : {
			model : 'CapsPay.model.rules.RestViolationRules',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'restViolationRuleController/getRestViolationRuleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		restViolationRuleEffectiveDateComboList : {
			// model : 'CapsPay.model.rules.OtRule',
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
				url : 'restViolationRuleController/getRestViolationRuleEfectiveDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for RV Multiplier Cap Combo list
		rvMultiplierCapList : {
			fields : ['rvMultiplierCap', 'rvMultiplierCapDesc'],
			data : [{
				"rvMultiplierCap" : "0",
				"rvMultiplierCapDesc" : " "
			}, {
				"rvMultiplierCap" : "100",
				"rvMultiplierCapDesc" : "1X"
			}, {
				"rvMultiplierCap" : "150",
				"rvMultiplierCapDesc" : "1.5X"
			}, {
				"rvMultiplierCap" : "200",
				"rvMultiplierCapDesc" : "2X"
			}, {
				"rvMultiplierCap" : "250",
				"rvMultiplierCapDesc" : "2.5X"
			}, {
				"rvMultiplierCap" : "300",
				"rvMultiplierCapDesc" : "3X"
			}, {
				"rvMultiplierCap" : "350",
				"rvMultiplierCapDesc" : "3.5X"
			}, {
				"rvMultiplierCap" : "400",
				"rvMultiplierCapDesc" : "4X"
			}
			// ...
			]
		}
	/* declaration end */
	}
});