/**
 * Batch - Batch Other Pay Cost Code detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCodeModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.batch-batchotherpaycostcode-viewmodel',
					requires : [ 'CapsPay.model.batch.BatchOtherPayCostCode' ],
					stores : {
						batchOtherPayCostCodeMappingList : {
							model : 'CapsPay.model.batch.BatchOtherPayCostCode',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'batchOtherPayCostCodeController/getBatchOtherPayCostCodeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						contractComboListForClient : {
							model : 'CapsPay.model.setup.Contracts',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'contractController/getContractComboListForClient',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						contractUnionComboListByContractId : {
							model : 'CapsPay.model.setup.ContractUnion',
							autoLoad : false,
//											autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'contractUnionController/getContractUnionComboListByContractId',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						contractUnionScheduleComboListByUnionId : {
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
						contractUnionScheduleOccupationComboListByScheduleId : {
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
						budgetList:{
							model:'CapsPay.model.system.LookUpTable',
							autoLoad: true,
							proxy: {
						            type: 'ajax',
						            url:'lookupController/getContractTypeList',
						            extraParams:{
						            	lookupName:'BUDGET'		            	
						            },
						            reader: {
						                type: 'json',
						                rootProperty: ''
						            }
						        }
						}, 
						hiringLocationComboList : {
							model : 'CapsPay.model.system.HireLocation',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'hireLocationController/getHireLocationComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						workZoneComboList : {
							model : 'CapsPay.model.system.WorkZone',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'workZoneController/getWorkZoneComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						prodComboList : {
							fields:[{name : 'prod'}],
							autoLoad : false,
							data : [
							        {prod : 'On'},
							        {prod : 'Off'}
							        ]
							
						},
						otherPayComboList : {
							model : 'CapsPay.model.system.OtherPayDefinition',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'otherPayDefinitionController/getOtherPayDefinitionComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					}

				});