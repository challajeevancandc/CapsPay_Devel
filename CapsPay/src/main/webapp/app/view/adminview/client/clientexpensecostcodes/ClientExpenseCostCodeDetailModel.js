/**
 * Client - Client Expense Cost Codes detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientexpensecostcodedetail-viewmodel',
					requires : [ 'CapsPay.model.client.ClientExpenseCostCode','CapsPay.model.setup.Contracts',
								'CapsPay.model.setup.ContractUnion', 'CapsPay.model.setup.ContractUnionSchedule',
								'CapsPay.model.setup.ContractUnionScheduleOccupation' ,'CapsPay.model.system.LookUpTable',
								'CapsPay.model.system.HireLocation', 'CapsPay.model.system.WorkZone', 'CapsPay.model.system.ExpenseDefinition'
								],
					stores : {
						clientExpenseCostCodeMappingList : {
							model : 'CapsPay.model.client.ClientExpenseCostCode',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientExpenseCostCodeController/getClientExpenseCostCodeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						contractList : {
							model : 'CapsPay.model.setup.Contracts',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'contractController/getContractComboList',
								extraParams : {
									filterByParam : 'deleted',
									orderByParam1 : 'contractName',
									orderByParam2 : 'contractType'
								},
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
							//model : 'CapsPay.model.system.HireLocation',
							fields:[{name : 'prod'}],
							autoLoad : false,
							data : [
							        {prod : 'On'},
							        {prod : 'Off'}
							        ]
							
						},
						expenseComboList : {
							model : 'CapsPay.model.system.ExpenseDefinition',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'expenseDefinitionController/getExpenseDefinitionComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					}
				});