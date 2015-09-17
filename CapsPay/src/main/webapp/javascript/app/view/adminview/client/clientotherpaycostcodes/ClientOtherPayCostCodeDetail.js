/**
 * Client - Client Other Pay Cost Code detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientotherpaycostcodedetail',
					title : 'Client Other Pay CostCodes',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetailModel',
							'CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetailController',
							'CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeForm' ],
					controller : 'client-clientotherpaycostcodedetail-viewctrl',
					viewModel : {
						type : 'client-clientotherpaycostcodedetail-viewmodel'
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
						// this model name property is used to add column level filter based
						// upon model data type
						modelName : 'CapsPay.model.client.ClientOtherPayCostCode',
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
						   }],
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'ClientOtherPayCostCodeId',
							minWidth : 120,
							hidden : true,
							dataIndex : 'clientOtherPayCostCodeId'
						}, {
							text : 'ContractId',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractId'
						}, {
							text : 'ContractUnionId',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractUnionId'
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
							text : 'IsOtherPayDefinition',
							minWidth : 120,
							hidden : true,
							dataIndex : 'isOtherPayDefinition'
						}, {
							text : 'OtherPay Code',
							minWidth : 120,
							flex : 1,
							dataIndex : 'otherPayCode'
						},{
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
						xtype : 'client-clientotherpaycostcodeform',
						url : 'clientOtherPayCostCodeController/saveOrUpdateClientOtherPayCostCode',
						region : 'south',
						flex : 2,
						maxHeight : 370,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'clientOtherPayCostCodeForm'
					}

					]
				});