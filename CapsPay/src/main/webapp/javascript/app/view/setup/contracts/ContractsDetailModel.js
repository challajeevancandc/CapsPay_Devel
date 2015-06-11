/**
 * This class is the view model for the set up contracts detail view  of the application.
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.contracts.ContractsDetailModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.setup.Contracts'],
    alias: 'viewmodel.setupcontractsdetailviewmodel',
	stores:{
		/*Contracts store declaration*/
		setUpContractsList:{
			model:'CapsPay.model.setup.Contracts',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'contractController/getContractsList',//CapsPay.util.Helper.getServicePath()+'OTRules.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'd'
		            }
		        }
		}
/*,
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
		*/
		/*declaration end*/
	}
});