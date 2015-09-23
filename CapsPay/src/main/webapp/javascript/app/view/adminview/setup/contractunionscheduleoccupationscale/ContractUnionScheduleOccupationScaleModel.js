/**
 * Admin's setup - contract-union-schedule-occupation-scale detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleModel',
{
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunionscheduleoccupationscale-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionScheduleOccupationScale' ],
	stores : {
		setupContractUnionScheduleOccupationList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationScaleController/getContractUnionScheduleOccupationScaleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		setupContractUnionLocalScheduleList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationScaleController/getContractUnionSchedulesList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		setupContractUnionLocalScheduleOccCodeList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationScaleController/getContractUnionLocalScheduleOccCodeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		setupContractUnionLocalList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationScaleController/getContractUnionLocalList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
//						prodComboList : {
//							fields: ['prodValue', 'prodDescription'],
//						    data : [
//						        {"prodValue":"On", "prodDescription":"On Prod"},
//						        {"prodValue":"Off", "prodDescription":"Off Prod"}
//						        //...
//						    ]
//						},
		rateUnitList : {
			fields: ['rateUnits', 'rateUnitDescription'],
		    data : [
		        {"rateUnits":"H", "rateUnitDescription":"Hourly"},
		        {"rateUnits":"D", "rateUnitDescription":"Daily"},
		        {"rateUnits":"W", "rateUnitDescription":"Weekly"}
		        //...
		    ]
		}

	}

});