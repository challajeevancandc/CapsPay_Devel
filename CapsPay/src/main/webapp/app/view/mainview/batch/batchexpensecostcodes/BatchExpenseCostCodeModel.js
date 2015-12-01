/**
 * Batch - Batch Expense Cost Codes detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchexpensecostcodes.BatchExpenseCostCodeModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.batch-batchexpensecostcode-viewmodel',
					requires : [ 'CapsPay.model.batch.BatchExpenseCostCode' ],
					stores : {
						batchExpenseCostCodeMappingList : {
							model : 'CapsPay.model.batch.BatchExpenseCostCode',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'batchExpenseCostCodeController/getBatchExpenseCostCodeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						/*contractComboListForClient : {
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
						},*/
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