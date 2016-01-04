/**
 * Hour Timecard  viewModel
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.batch.timecard.HourTimecard', 
	             'CapsPay.model.project.ProjectLocations',
	             'CapsPay.model.setup.Contracts', 
	             'CapsPay.model.setup.ContractUnionScheduleOccupation',
	             'CapsPay.model.setup.ContractUnion',
	             'CapsPay.model.setup.ContractUnionSchedule',
	             'CapsPay.model.system.WorkZone',
	             'CapsPay.model.system.WorkStatus',
	             'CapsPay.model.client.ClientProdJobNumber' ],
	alias : 'viewmodel.batch-hourtimecard-viewmodel',
	stores : {
		/* Hour Timecard store declaration */
		hourTimecardList : {
			model : 'CapsPay.model.batch.timecard.HourTimecard',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'hourTimecardController/getHourTimecardList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		workLocationComboList : {
			model : 'CapsPay.model.project.ProjectLocations',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getWorkLocationComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractComboList : {
			model : 'CapsPay.model.setup.Contracts',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractController/getContractComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		jobTitleComboList : {
			model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleOccupationController/getContractUnionScheduleOccupationComboListByScheduleId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		unionLocalComboList : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionController/getContractUnionComboListByContractId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		scheduleComboList : {
			model : 'CapsPay.model.setup.ContractUnionSchedule',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionScheduleController/getContractUnionScheduleComboListByUnionId',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		clientProductionJobNumberComboList : {
			model : 'CapsPay.model.client.ClientProdJobNumber',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientProdJobNumberController/getclientProdJobNumberList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		workZoneComboList : {
			model : 'CapsPay.model.system.WorkZone',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workZoneController/getWorkZoneList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		workStatusComboList : {
			model : 'CapsPay.model.system.WorkStatus',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'workStatusController/getWorkStatusList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		totalsList : {
			fields : ['type', 'total'],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'hourtimeCardController/getTotalsList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}
});