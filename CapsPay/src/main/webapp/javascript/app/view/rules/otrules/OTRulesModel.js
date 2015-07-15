/**
 * This class is the view model for the overtime detail view of the application.
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.rules.otrules.OTRulesModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.OTRules' ],
	alias : 'viewmodel.rules-otrules-viewmodel',
	stores : {
		/* OT Rules store declaration */
		otRulesList : {
			model : 'CapsPay.model.rules.OTRules',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'OTRules.json',
				reader : {
					type : 'json',
					rootProperty : 'OTRules'
				}
			}
		},
		otLongDayRulesList : {
			model : 'CapsPay.model.rules.OTRules'
		// data:[]
		},
		otRuleAssignmentList : {
			model : 'CapsPay.model.rules.OTRules'
		// data:[]
		},
		contractList : {
			model : 'CapsPay.model.ComboModel'
		// data:[]
		}
	/* declaration end */
	}
});