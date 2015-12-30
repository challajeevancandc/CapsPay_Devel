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
						 tbar : [ {
									xtype : 'combo',
									selectOnFocus : true,
									forceSelection : true,
									fieldLabel : 'Contract Name',
									cls : 'tbLblCls',
									labelSeparator : '',
									valueField : 'contractId',
									displayField : 'contractName',
									emptyText : 'Select Contract...',
									reference : 'contractComboForClientOtherPayCostCode',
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
							dataIndex : 'contractUnionScheduleId'
						}, {
							text : 'ScheduleOccupationId',
							minWidth : 150,
							hidden : true,
							dataIndex : 'contractUnionScheduleOccupationId'
						}, {
							text : 'UnionJurisdictionId',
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
							text : 'OtherPay Code',
							minWidth : 120,
							flex : 1,
							dataIndex : 'otherPayCode'
						},{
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
						permissionType : 'AsOtherPayAssignment',
						reference : 'clientOtherPayCostCodeForm'
					}

					],
					listeners:{
						afterrender : 'populateContractComboListForClient'
					}
				});