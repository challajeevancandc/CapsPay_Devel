/**
 * Admin's setup - contract-union-schedule-occupation-scale detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.setupcontractunionscheduleoccupationscaleviewmodel',
					requires : [ 'CapsPay.model.setup.ContractUnionScheduleOccupationScale' ],
					stores : {
						setupContractUnionScheduleOccupationList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationScaleController/getContractUnionScheduleOccupationsList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						setupContractUnionLocalScheduleList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
							autoLoad : true,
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
							autoLoad : true,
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
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationScaleController/getContractUnionLocalList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						setupProdList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationScaleController/getProdList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						setupRateUnitList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionScheduleOccupationScaleController/getRateUnitList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}

					}

				});