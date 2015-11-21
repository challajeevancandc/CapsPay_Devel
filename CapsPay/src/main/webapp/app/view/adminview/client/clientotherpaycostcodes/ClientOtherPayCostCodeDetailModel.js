/**
 * Client - Client Other Pay Cost Code detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientotherpaycostcodedetail-viewmodel',
					requires : [ 'CapsPay.model.client.ClientOtherPayCostCode',
					             'CapsPay.model.system.OtherPayDefinition' ,
					             'CapsPay.model.setup.Union',
					             'CapsPay.model.setup.ContractUnionSchedule',
					             'CapsPay.model.setup.ContractUnionScheduleOccupation',
					             'CapsPay.model.system.HireLocation',
					             'CapsPay.model.system.WorkZone',
					             'CapsPay.model.system.OtherPayDefinition',
					             'CapsPay.model.setup.Contracts'
					             ],
					stores : {
						clientOtherPayCostCodeMappingList : {
							model : 'CapsPay.model.client.ClientOtherPayCostCode',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientOtherPayCostCodeController/getClientOtherPayCostCodeList',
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
							fields : [ 'prod', 'prodDescription' ],
							data : [ {
								"prod" : "On",
								"prodDescription" : "On Prod"
							}, {
								"prod" : "Off",
								"prodDescription" : "Off Prod"
							}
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