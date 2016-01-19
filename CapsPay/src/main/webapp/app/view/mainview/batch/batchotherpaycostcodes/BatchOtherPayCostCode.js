/**
 * Batch - Batch Other Pay Cost Code detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCode',
				{
					extend : 'Ext.container.Container',
					xtype : 'batch-batchotherpaycostcode',
					title : 'Batch Other Pay CostCodes',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCodeModel',
							'CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCodeController',
							'CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCodeForm' ],
					controller : 'batch-batchotherPaycostcode-viewctrl',
					viewModel : {
						type : 'batch-batchotherpaycostcode-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'batchOtherPayCostCodeGrid',
					formReference : 'batchOtherPayCostCodeForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						modelName : 'CapsPay.model.batch.BatchOtherPayCostCode',
						reference : 'batchOtherPayCostCodeGrid',
						 tbar : [ { xtype : 'combo',
									selectOnFocus : true,
									forceSelection : true,
									fieldLabel : 'Contract Name',
									labelSeparator : '',
									cls : 'tbLblCls',
									valueField : 'contractId',
									displayField : 'contractName',
									emptyText : 'Select Contract...',
									reference : 'contractComboForBatchOtherPayCostCode',
									queryMode : 'local',
									width : '50%',
									maxWidth : 450,
									listConfig : {
										minWidth : 300
									},
									bind : {
										store : '{contractComboListForClient}'
									},
									listeners : {
										select : 'onContractSelect'
									}
						   } ],
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'BatchOtherPayCostCode Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'batchOtherPayCostCodeId'
						}, {
							text : 'Contract Id',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractId'
						}, {
							text : 'ContractUnionId',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractUnionId'
						}, {
							text : 'ContractUnionScheduleId',
							minWidth : 200,
							hidden : true,
							dataIndex : 'contractUnionScheduleId'
						}, {
							text : 'ContractUnionScheduleOccupationId',
							minWidth : 150,
							hidden : true,
							dataIndex : 'contractUnionScheduleOccupationId'
						}, {
							text : 'HireLocationId',
							minWidth : 150,
							hidden : true,
							dataIndex : 'hireLocationId'
						}, {
							text : 'Union Id',
							minWidth : 100,
							flex : 1,
							dataIndex : 'unionId'
						}, {
							text : 'Schedule',
							minWidth : 100,
							dataIndex : 'scheduleName'
						}, {
							text : 'Occ Code',
							minWidth : 100,
							dataIndex : 'occupationCode'
						}, {
							text : 'Contract Type',
							minWidth : 150,
							hidden : true,
							dataIndex : 'contractType'
						}, {
							text : 'Budget',
							minWidth : 100,
							dataIndex : 'budget'
						}, {
							text : 'Work Zone',
							minWidth : 100,
							dataIndex : 'workZone'
						}, {
							text : 'Prod',
							minWidth : 50,
							dataIndex : 'prod'
						}, {
							text : 'OtherPayDefinitionId',
							minWidth : 120,
							hidden : true,
							dataIndex : 'otherPayDefinitionId'
						}, {
							text : 'Other pay Code',
							minWidth : 120,
							flex : 1,
							dataIndex : 'otherPayCode'
						}, {
							text : 'TK 1 Value',
							reference : 'tk1Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk1Value'
						}, {
							text : 'TK 2 Value',
							reference : 'tk2Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk2Value'
						}, {
							text : 'TK 3 Value',
							reference : 'tk3Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk3Value'
						}, {
							text : 'TK 4 Value',
							reference : 'tk4Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk4Value'
						}, {
							text : 'TK 5 Value',
							reference : 'tk5Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk5Value'
						}, {
							text : 'TK 6 Value',
							reference : 'tk6Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk6Value'
						},{
							text : 'TK 7 Value',
							reference : 'tk7Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk7Value'
						}, {
							text : 'TK 8 Value',
							reference : 'tk8Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk8Value'
						}, {
							text : 'TK 9 Value',
							reference : 'tk9Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk9Value'
						}, {
							text : 'TK 10 Value',
							reference : 'tk10Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk10Value'
						}, {
							text : 'SortOrder',
							minWidth : 100,
							hidden : true,
							dataIndex : 'sortOrder'
						}, {
							text : 'UpdateUser',
							minWidth : 100,
							hidden : true,
							dataIndex : 'updateUser'
						}, {
							text : 'UpdateCount',
							minWidth : 100,
							hidden : true,
							dataIndex : 'updateCount'
						}, {
							text : 'UpdateDatetime',
							minWidth : 120,
							hidden : true,
							dataIndex : 'updateDatetime'
						} ],
						region : 'center',
						bind : {
							store : '{batchOtherPayCostCodeMappingList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'batch-batchotherpaycostcodeform',
						url : 'batchOtherPayCostCodeController/saveOrUpdateBatchOtherPayCostCode',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'batchOtherPayCostCodeForm'
					}

					],
					listeners:{
						afterrender : 'populateContractComboListForClient'
					}
				});