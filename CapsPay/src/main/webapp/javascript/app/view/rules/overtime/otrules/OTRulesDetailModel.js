/**
 * This class is the view model for the overtime detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.rules.overtime.otrules.OTRulesDetailModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.OTRuleModel'],
    alias: 'viewmodel.otrulesviewmodel',
	stores:{
		/*OT Rules store declaration*/
		otRulesList:{
			model:'CapsPay.model.OTRuleModel',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:CapsPay.util.Helper.getServicePath()+'OTRules.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'OTRules'
		            }
		        }
		},
		otLongDayRulesList:{
			model:'CapsPay.model.OTRuleModel'
			//data:[]
		},
		otRuleAssignmentList:{
			model:'CapsPay.model.OTRuleModel'
			//data:[]
		},
		contractList:{
			model:'CapsPay.model.ComboModel'
			//data:[]
		}
		/*declaration end*/
	}
});