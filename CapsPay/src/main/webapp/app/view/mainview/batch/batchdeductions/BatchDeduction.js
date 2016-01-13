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
							text : 'Tk1 Value',
							reference : 'tk1Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk1Value'
						}, {
							text : 'Tk2 Value',
							reference : 'tk2Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk2Value'
						}, {
							text : 'Tk3 Value',
							reference : 'tk3Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk3Value'
						}, {
							text : 'Tk4 Value',
							reference : 'tk4Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk4Value'
						}, {
							text : 'Tk5 Value',
							reference : 'tk5Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk5Value'
						}, {
							text : 'Tk6 Value',
							reference : 'tk6Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk6Value'
						}, {
							text : 'Tk7 Value',
							reference : 'tk7Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk7Value'
						}, {
							text : 'Tk8 Value',
							reference : 'tk8Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk8Value'
						}, {
							text : 'Tk9 Value',
							reference : 'tk9Column',
							minWidth : 100,
							hidden : true,
							dataIndex : 'tk9Value'
						}, {
							text : 'Tk10 Value',
							reference : 'tk10Column',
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