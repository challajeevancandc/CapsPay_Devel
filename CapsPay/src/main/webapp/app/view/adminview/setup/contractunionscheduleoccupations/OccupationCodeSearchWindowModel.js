/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.ContractUnionScheduleOccupation' ],
	alias : 'viewmodel.setup-contractunionscheduleoccupations-occupationcodesearch-viewmodel',
	stores : {
		/* CostGroupDetails store declaration */
		occupationCodeSearchList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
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
		// for occupation code Combo
		occupationComboList : {
			fields : [ 'id', 'value' ],
			data : [ {
				"id" : "occ_code",
				"value" : "OCC Code"
			}, {
				"id" : "description",
				"value" : "Description"
			}
			// ...
			]
		}
	/* declaration end */
	}
});