/**
 * Batch - Batch Gross Cost Code detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCode',
				{
					extend : 'Ext.container.Container',
					xtype : 'batch-batchgrosscostcode',
					title : 'Batch Gross CostCodes',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCodeModel',
							'CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCodeController',
							'CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCodeForm' ],
					controller : 'batch-batchgrosscostcode-viewctrl',
					viewModel : {
						type : 'batch-batchgrosscostcode-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'batchGrossCostCodeGrid',
					formReference : 'batchGrossCostCodeForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						modelName : 'CapsPay.model.batch.BatchGrossCostCode',
						reference : 'batchGrossCostCodeGrid',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'batchGrossCostCodeId',
							minWidth : 120,
							hidden : true,
							dataIndex : 'batchGrossCostCodeId'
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
							reference : 'tk1Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk1Value'
						}, {
							text : 'TK 2 Val',
							reference : 'tk2Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk2Value'
						}, {
							text : 'TK 3 Val',
							reference : 'tk3Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk3Value'
						}, {
							text : 'TK 4 Val',
							reference : 'tk4Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk4Value'
						}, {
							text : 'TK 5 Val',
							reference : 'tk5Column',
							minWidth : 100,
							flex : 1,
							dataIndex : 'tk5Value'
						}, {
							text : 'TK 6 Val',
							reference : 'tk6Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk6Value'
						}, {
							text : 'TK 7 Val',
							reference : 'tk7Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk7Value'
						}, {
							text : 'TK 8 Val',
							reference : 'tk8Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk8Value'
						}, {
							text : 'TK 9 Val',
							reference : 'tk9Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk9Value'
						}, {
							text : 'TK 10 Val',
							reference : 'tk10Column',
							minWidth : 100,
							flex : 1,
							hidden : true,
							dataIndex : 'tk10Value'
						},{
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
							store : '{batchGrossCostCodeMappingList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'batch-batchgrosscostcodeform',
						url : 'batchGrossCostCodeController/saveOrUpdateBatchGrossCostCode',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'batchGrossCostCodeForm'
					}

					],
					listeners:{
						afterrender : 'populateBatchtGrossCostCodeListBasedUponBatch'
					}
				});