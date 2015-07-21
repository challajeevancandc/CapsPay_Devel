/**
 * Admin's setup - contract-union-schedule-occupation detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.setup-contractunionscheduleoccupation-viewmodel',
					requires : [ 'CapsPay.model.setup.ContractUnionScheduleOccupation' ],
					stores : {
						setupContractUnionScheduleOccupationList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationController/getContractUnionScheduleOccupationsList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						setupContractUnionLocalScheduleList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationController/getContractUnionSchedulesList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						setupContractUnionLocalList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationController/getContractUnionLocalList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						setupWCompTypeList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationController/getWCompTypeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}

					}

				});