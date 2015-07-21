/**
 * Admin's setup - contract-union-schedule-occupation-scale detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.setup-contractunionscheduleoccupationscale-viewmodel',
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
//						prodList : {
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