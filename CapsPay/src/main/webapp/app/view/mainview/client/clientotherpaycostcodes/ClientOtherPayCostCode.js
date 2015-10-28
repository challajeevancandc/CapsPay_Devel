/**
 * Client - Client Other Pay Cost Code detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientotherpaycostcodes.ClientOtherPayCostCode',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientotherpaycostcode',
					title : 'Client Other Pay CostCodes',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.client.clientotherpaycostcodes.ClientOtherPayCostCodeModel',
							'CapsPay.view.mainview.client.clientotherpaycostcodes.ClientOtherPayCostCodeController',
							'CapsPay.view.mainview.client.clientotherpaycostcodes.ClientOtherPayCostCodeForm' ],
					controller : 'client-clientotherpaycostcode-viewctrl',
					viewModel : {
						type : 'client-clientotherpaycostcode-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientOtherPayCostCodeGrid',
					formReference : 'clientOtherPayCostCodeForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						reference : 'clientOtherPayCostCodeGrid',
						 tbar : [ { xtype : 'combo',
								selectOnFocus : true, 
							  fieldLabel : 'Contract Name', 
							  cls : 'tbLblCls',
							  labelSeparator : '',
							  valueField : 'contractId',
							  displayField : 'contractName', 
							  emptyText : 'Select Contract...', 
							  reference : 'contractComboForClientOtherPayCostCode', 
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
							text : 'IdUnionContract',
							minWidth : 100,
							hidden : true,
							dataIndex : 'idUnionContract'
						}, {
							text : 'IdSchedule',
							minWidth : 200,
							hidden : true,
							dataIndex : 'idSchedule'
						}, {
							text : 'IdScheduleOccupation',
							minWidth : 150,
							hidden : true,
							dataIndex : 'idScheduleOccupation'
						}, {
							text : 'IdUnionJurisdiction',
							minWidth : 150,
							hidden : true,
							dataIndex : 'idUnionJurisdiction'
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
							dataIndex : 'occCode'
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
							text : 'IsOtherPayDefinition',
							minWidth : 120,
							hidden : true,
							dataIndex : 'isOtherPayDefinition'
						}, {
							text : 'OtherPay Code',
							minWidth : 120,
							flex : 1,
							dataIndex : 'otherPayCode'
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
						},
						{
							text : 'TK 5 Val',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk5Val'
						},{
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
							store : '{clientOtherPayCostCodeMappingList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'mainclient-clientotherpaycostcodeform',
						url : '',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'clientOtherPayCostCodeForm'
					}

					]
				});