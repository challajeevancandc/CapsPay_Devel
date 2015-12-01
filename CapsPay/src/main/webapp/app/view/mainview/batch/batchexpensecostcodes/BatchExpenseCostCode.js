/**
 * Batch - Batch Expense Cost Code detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchexpensecostcodes.BatchExpenseCostCode',
				{
					extend : 'Ext.container.Container',
					xtype : 'batch-batchexpensecostcode',
					title : 'Batch Expense CostCodes',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.batch.batchexpensecostcodes.BatchExpenseCostCodeModel',
							'CapsPay.view.mainview.batch.batchexpensecostcodes.BatchExpenseCostCodeController',
							'CapsPay.view.mainview.batch.batchexpensecostcodes.BatchExpenseCostCodeForm' ],
					controller : 'batch-batchexpensecostcode-viewctrl',
					viewModel : {
						type : 'batch-batchexpensecostcode-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'batchExpenseCostCodeGrid',
					formReference : 'batchExpenseCostCodeForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						modelName : 'CapsPay.model.batch.BatchExpenseCostCode',
						reference : 'batchExpenseCostCodeGrid',
						 tbar : [ { xtype : 'combo',
								selectOnFocus : true, 
							  fieldLabel : 'Contract Name', 
							  labelSeparator : '',
							  cls : 'tbLblCls',
							  valueField : 'contractId',
							  displayField : 'contractName', 
							  emptyText : 'Select Contract...', 
							  reference : 'contractComboForBatchExpenseCostCode', 
							  queryMode : 'local', 
							  width : '50%',
								maxWidth:450,
								listConfig : {
									minWidth : 300
								},
								  bind : { 
									  store :  '{contractList}' 
								  }, 
								  listeners : { 
										 select : 'onContractSelect'
									}
						   } ],
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'BatchExpenseCostCode Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'batchExpenseCostCodeId'
						}, {
							text : 'IdContract',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractId'
						}, {
							text : 'contractUnionId',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractUnionId'
						}, {
							text : 'contractUnionScheduleId',
							minWidth : 200,
							hidden : true,
							dataIndex : 'contractUnionScheduleId'
						}, {
							text : 'contractUnionScheduleOccupationId',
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
							text : 'IsExpenseDefinition',
							minWidth : 120,
							hidden : true,
							dataIndex : 'isExpenseDefinition'
						}, {
							text : 'Expense Code',
							minWidth : 120,
							flex : 1,
							dataIndex : 'expenseCode'
						}, {
							text : 'TK 1 Val',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk1Val'
						}, {
							text : 'TK 2 Val',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk2Val'
						}, {
							text : 'TK 3 Val',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk3Val'
						}, {
							text : 'TK 4 Val',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk4Val'
						}, {
							text : 'TK 6 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk6Val'
						}, {
							text : 'TK 7 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk7Val'
						}, {
							text : 'TK 8 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk8Val'
						}, {
							text : 'TK 9 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk9Val'
						}, {
							text : 'TK 10 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk10Val'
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
							store : '{batchExpenseCostCodeMappingList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'batch-batchexpensecostcodeform',
						url : '',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'batchExpenseCostCodeForm'
					}

					]
				});