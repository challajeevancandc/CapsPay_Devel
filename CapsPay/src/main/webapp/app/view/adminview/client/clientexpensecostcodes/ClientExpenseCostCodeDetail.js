/**
 * Client - Client Expense Cost Code detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientexpensecostcodedetail',
					title : 'Client Expense CostCodes',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeDetailModel',
							'CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeDetailController',
							'CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeForm' ],
					controller : 'client-clientexpensecostcodedetail-viewctrl',
					viewModel : {
						type : 'client-clientexpensecostcodedetail-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientExpenseCostCodeGrid',
					formReference : 'clientExpenseCostCodeForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						// this model name property is used to add column level filter based
						// upon model data type
						modelName : 'CapsPay.model.client.ClientExpenseCostCode',
						reference : 'clientExpenseCostCodeGrid',
						 tbar : [ { xtype : 'combo',
								  selectOnFocus : true, 
								  forceSelection : true,
								  fieldLabel : 'Contract Name', 
								  cls : 'tbLblCls',
								  labelSeparator : '',
								  valueField : 'contractId',
								  displayField : 'contractName', 
								  emptyText : 'Select Contract...', 
								  reference : 'contractComboForClientExpenseCostCode', 
								  queryMode : 'local', 
								  width : '50%',
								  maxWidth:450,
								  listConfig : {
									minWidth : 300
								  },
								  bind : { 
									  store :  '{contractComboListForClient}' 
								  }, 
								 listeners : { 
									 select : 'onContractSelect'
								}
						   }],
						columns : [ {
							xtype : 'rownumberer', minWidth : 30
						}, {
							text : 'RVRuleAssignment Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'clientExpenseCostCodeId'
						}, {
							text : 'Contract Id',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractId'
						}, {
							text : 'Contract Union Id',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractUnionId'
						}, {
							text : 'Schedule Id',
							minWidth : 200,
							hidden : true,
							dataIndex : 'contractUnionScheduleId'
						}, {
							text : 'ScheduleOccupationId',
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
						},{
							text : 'Budget Id',
							hidden : true,
							minWidth : 100,
							dataIndex : 'budgetTypeId'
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
							text : 'ExpenseDefinitionId',
							minWidth : 120,
							hidden : true,
							dataIndex : 'expenseDefinitionId'
						}, {
							text : 'Expense Code',
							minWidth : 120,
							flex : 1,
							dataIndex : 'expenseCode'
						}, {
							text : 'TK 1 Val',
							minWidth : 100,
							flex : 1,
							reference : 'tk1Column',
							dataIndex : 'tk1Value'
						}, {
							text : 'TK 2 Val',
							minWidth : 100,
							flex : 1,
							reference : 'tk2Column',
							dataIndex : 'tk2Value'
						}, {
							text : 'TK 3 Val',
							minWidth : 100,
							flex : 1,
							reference : 'tk3Column',
							dataIndex : 'tk3Value'
						}, {
							text : 'TK 4 Val',
							minWidth : 100,
							flex : 1,
							reference : 'tk4Column',
							dataIndex : 'tk4Value'
						},
						 {
							text : 'TK 5 Val',
							minWidth : 100,
							flex : 1,
							reference : 'tk5Column',
							dataIndex : 'tk5Value'
						},{
							text : 'TK 6 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							reference : 'tk6Column',
							dataIndex : 'tk6Value'
						}, {
							text : 'TK 7 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							reference : 'tk7Column',
							dataIndex : 'tk7Value'
						}, {
							text : 'TK 8 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							reference : 'tk8Column',
							dataIndex : 'tk8Value'
						}, {
							text : 'TK 9 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							reference : 'tk9Column',
							dataIndex : 'tk9Value'
						}, {
							text : 'TK 10 Val',
							minWidth : 100,
							flex : 1,
							hidden : true,
							reference : 'tk10Column',
							dataIndex : 'tk10Value'
						}, /*{
							text : 'SortOrder',
							minWidth : 100,
							hidden : true,
							dataIndex : 'sortOrder'
						},*/ {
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
							store : '{clientExpenseCostCodeMappingList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'client-clientexpensecostcodeform',
						url : 'clientExpenseCostCodeController/saveOrUpdateClientExpenseCostCode',
						region : 'south',
						flex : 2,
						maxHeight : 370,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'AsExpenseAssignment',
						reference : 'clientExpenseCostCodeForm'
					}

					],
					listeners:{
						afterrender : 'populateContractComboListForClient'
					}
				});