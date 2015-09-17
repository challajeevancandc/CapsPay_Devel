/**
 * Client - Client Gross Cost Code detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientgrosscostcodedetail',
					title : 'Client Gross CostCodes',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeDetailModel',
							'CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeDetailController',
							'CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeForm' ],
					controller : 'client-clientgrosscostcodedetail-viewctrl',
					viewModel : {
						type : 'client-clientgrosscostcodedetail-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientGrossCostCodeGrid',
					formReference : 'clientGrossCostCodeForm',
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
						modelName : 'CapsPay.model.client.ClientGrossCostCode',
						reference : 'clientGrossCostCodeGrid',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'ClientGrossCostCodeId',
							minWidth : 120,
							hidden : true,
							dataIndex : 'clientGrossCostCodeId'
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
							text : 'Htg Pay Code',
							minWidth : 120,
							dataIndex : 'htgPayCode'
						}, {
							text : 'Mult',
							minWidth : 50,
							dataIndex : 'multiplier'
						}, {
							text : 'Contract Name',
							minWidth : 150,
							dataIndex : 'contractName'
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
							text : 'Day Number',
							minWidth : 100,
							dataIndex : 'dayNumber'
						}, {
							text : 'Day Of Week',
							minWidth : 100,
							dataIndex : 'dayOfWeek'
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
							store : '{clientGrossCostCodeMappingList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'client-clientgrosscostcodeform',
						url : 'clientGrossCostCodeController/saveOrUpdateClientGrossCostCode',
						region : 'south',
						flex : 2,
						maxHeight : 370,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'clientGrossCostCodeForm'
					}

					]
				});