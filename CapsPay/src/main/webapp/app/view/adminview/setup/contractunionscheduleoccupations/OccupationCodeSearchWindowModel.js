/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.ContractUnionScheduleOccupation',
	            'CapsPay.model.setup.ContractUnionScheduleOccupationSearch' ],
	alias : 'viewmodel.setup-contractunionscheduleoccupations-occupationcodesearch-viewmodel',
	stores : {
		/* CostGroupDetails store declaration */
		occupationCodeSearchList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupationSearch',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getContractUnionScheduleOccupationListByColumns',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for Vendor Combo
		occupationComboList : {
			fields : [ 'id', 'value' ],
			data : [ {
				"id" : "OCCCode",
				"value" : "OCC Code"
			}, {
				"id" : "Description",
				"value" : "Description"
			}
			// ...
			]
		}
	/* declaration end */
	}
});