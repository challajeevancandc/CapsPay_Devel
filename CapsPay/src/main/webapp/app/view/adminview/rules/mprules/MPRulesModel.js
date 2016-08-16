/**
 * This class is the view model for the meal penalty rule detail view of the application.
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.MPRules'],
	alias : 'viewmodel.rules-mprules-viewmodel',
	stores : {
		/* MP Rules store declaration */
		mpRulesList : {
			model : 'CapsPay.model.rules.MPRules',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'mpRulesController/getMPRulesList',// CapsPay.util.Helper.getServicePath()+'MPRules.json',
				reader : {
					type : 'json',
					rootProperty : 'MPRules'
				}
			}
		},

		mpRulesEffectiveDateComboList : {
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
				url : 'mpRulesController/getMPRulesEfectiveDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		intervalsComboList : {
			fields : ['code', 'value'],
			data : [{
				"code" : "F",
				"value" : "F"
			}, {
				"code" : "PR",
				"value" : "PR"
			}, {
				"code" : "PR+F",
				"value" : "PR+F"
			}, {
				"code" : "PR2X",
				"value" : "PR2X"
			}, {
				"code" : "PR3X",
				"value" : "PR3X"
			}, {
				"code" : "PR3XP",
				"value" : "PR3XP"
			}, {
				"code" : "PAY1X",
				"value" : "PAY1X"
			}, {
				"code" : "PAY15",
				"value" : "PAY15"
			}, {
				"code" : "PAY2X",
				"value" : "PAY2X"
			}, {
				"code" : "PAY3X",
				"value" : "PAY3X"
			}]
		},
		only1MealComboList : {
			fields : ['code', 'value'],
			data : [{
				"code" : "MC",
				"value" : "MC"
			}, {
				"code" : "NS",
				"value" : "NS"
			}]
		}
	/* declaration end */
	}
});