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
							dataIndex : 'scheduleName'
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
							minWidth : 150,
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
						permissionType : 'ClClientGrossCCMapping',
						reference : 'clientGrossCostCodeForm'
					}
					],
					listeners:{
						afterrender : 'populateClientGrossCostCodeListBasedUponClient'
					}
				});