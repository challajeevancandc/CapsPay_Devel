/**
 * This class is the view model for the set up contract-union-schedule detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionschedules.ContractUnionScheduleDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setupcontractunionscheduleviewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionSchedule' ],
	stores : {
		setupContractUnionSchedules : {
			model : 'CapsPay.model.setup.ContractUnionSchedule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url :'contractUnionScheduleController/getContractUnionSchedulesList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		setupContractUnionLocals : {
			model : 'CapsPay.model.setup.ContractUnionSchedule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url :'contractUnionScheduleController/getContractUnionLocalList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});