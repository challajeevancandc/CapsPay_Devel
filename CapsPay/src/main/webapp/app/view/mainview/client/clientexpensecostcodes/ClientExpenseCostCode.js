/**
 * Client - Client Expense Cost Code detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientexpensecostcodes.ClientExpenseCostCode',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientexpensecostcode',
					title : 'Client Expense CostCodes',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.client.clientexpensecostcodes.ClientExpenseCostCodeModel',
							'CapsPay.view.mainview.client.clientexpensecostcodes.ClientExpenseCostCodeController',
							'CapsPay.view.mainview.client.clientexpensecostcodes.ClientExpenseCostCodeForm' ],
					controller : 'client-clientexpensecostcode-viewctrl',
					viewModel : {
						type : 'client-clientexpensecostcode-viewmodel'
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
						reference : 'clientExpenseCostCodeGrid',
						 tbar : [ { xtype : 'combo',
								selectOnFocus : true, 
							  fieldLabel : 'Contract Name', 
							  labelSeparator : '',
							  cls : 'tbLblCls',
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
									  store :  '{contractList}' 
								  }, 
								 listeners : { 
									 select : 'onContractSelect'
								}
						   }],
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'HgRvRuleAssignmentId',
							minWidth : 120,
							hidden : true,
							dataIndex : 'hgRvRuleAssignmentId'
						}, {
							text : 'ContractId',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractId'
						}, {
							text : 'UnionContractId',
							minWidth : 100,
							hidden : true,
							dataIndex : 'unionContractId'
						}, {
							text : 'ScheduleId',
							minWidth : 200,
							hidden : true,
							dataIndex : 'scheduleId'
						}, {
							text : 'ScheduleOccupationId',
							minWidth : 150,
							hidden : true,
							dataIndex : 'scheduleOccupationId'
						}, {
							text : 'UnionJurisdictionId',
							minWidth : 150,
							hidden : true,
							dataIndex : 'unionJurisdictionId'
						}, {
							text : 'Union Id',
							minWidth : 100,
							flex : 1,
							dataIndex : 'unionId'
						}, {
							text : 'Schedule',
							minWidth : 100,
							dataIndex : 'schedule'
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
							text : 'TK 1 Value',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk1Value'
						}, {
							text : 'TK 2 Value',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk2Value'
						}, {
							text : 'TK 3 Value',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk3Value'
						}, {
							text : 'TK 4 Value',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk4Value'
						}, {
							text : 'TK 6 Value',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk6Val'
						}, {
							text : 'TK 7 Value',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk7Value'
						}, {
							text : 'TK 8 Value',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk8Value'
						}, {
							text : 'TK 9 Value',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk9Value'
						}, {
							text : 'TK 10 Value',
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
							text : 'UpdateDateTime',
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
						xtype : 'mainclient-clientexpensecostcodeform',
						url : '',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'clientExpenseCostCodeForm'
					}

					]
				});