/**
 * Batch - Batch Deduction detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchDeduction',
				{
					extend : 'Ext.container.Container',
					xtype : 'batch-batchdeduction',
					title : ' Batch Deductions',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.batch.batchdeductions.BatchDeductionController',
							'CapsPay.view.mainview.batch.batchdeductions.BatchDeductionModel',
							'CapsPay.view.mainview.batch.batchdeductions.BatchDeductionForm' ],
					controller : 'batch-batchdeduction-viewctrl',
					viewModel : {
						type : 'batch-batchdeduction-viewmodel'
					},
		/* added property to get the grid object and form xtype dynamically */		
					gridReference : 'batchDeductionGrid',
					formReference : 'batchDeductionForm',
				/*            End              */
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						region : 'center',
						xtype : 'customgrid',
						modelName : 'CapsPay.model.batch.BatchDeduction',
						reference : 'batchDeductionGrid',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'BatchDeduction Id',
							hidden : true,
							minWidth : 100,
							dataIndex : 'batchDeductionId'
						}, {
							text : 'Deduction Date',
							minWidth : 120,
							dataIndex : 'deductionDate'
						}, {
							text : 'Deduction Type',
							minWidth : 200,
							dataIndex : 'deductionType'
						}, {
							text : 'Description',
							minWidth : 300,
							flex : 1,
							dataIndex : 'description'
						},{
							text : 'Vendor',
							minWidth : 200,
							dataIndex : 'vendorName'
						}, {
							text : 'Tk1',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk1Value'
						}, {
							text : 'Tk2',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk2Value'
						}, {
							text : 'Tk3',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk3Value'
						}, {
							text : 'Tk4',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk4Value'
						}, {
							text : 'Tk5',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk5Value'
						}, {
							text : 'Tk6',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk6Value'
						}, {
							text : 'Tk7',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk7Value'
						}, {
							text : 'Tk8',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk8Value'
						}, {
							text : 'Tk9',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk9Value'
						}, {
							text : 'Tk10',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk10Value'
						} ],
						bind : {
							store : '{batchDeductionList}'
						},
						flex : 1
					}, {
						xtype : 'batch-batchdeductionform',
						region : 'south',
						url : 'batchDeductionController/saveOrUpdateBatchDeduction',
						flex : 2,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'PaBatchDeduction',
						reference : 'batchDeductionForm'
					} ],
					listeners : {
						afterrender : 'populateDeductionListBasedOnBatchId'
					}
				});