/**
 * Project - ProjectBatchFee Detail view .
 * 
 * @author svangara
 */

Ext.define(
				'CapsPay.view.mainview.project.projectbatchfee.ProjectBatchFee',
				{
					extend : 'Ext.container.Container',
					xtype : 'project-projectbatchfee',
					title : 'Project Batch Fees',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.project.projectbatchfee.ProjectBatchFeeModel',
							'CapsPay.view.mainview.project.projectbatchfee.ProjectBatchFeeController',
							'CapsPay.view.mainview.project.projectbatchfee.ProjectBatchFeeForm' ],
					controller : 'project-projectbatchfee-viewctrl',
					viewModel : {
						type : 'project-projectbatchfee-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'projectBatchFeeGrid',
					formReference : 'projectBatchFeeForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								reference : 'projectBatchFeeGrid',
								modelName : 'CapsPay.model.project.ProjectBatchFee',
								columns : [
										{
											xtype : 'rownumberer'
										},
										{
											text : 'Fee Type',
											minWidth : 100,
											flex : 1,
											dataIndex : 'feeType'
										},
										{
											text : 'Rate',
											minWidth : 100,
											flex : 1,
											dataIndex : 'rate',
											renderer : Ext.util.Format.numberRenderer('0.0000')
										},
										{
											text : 'Default',
											minWidth : 300,
											hidden : true,
											dataIndex : 'isDefault'
										},
										{
											text : 'Min Person Batch Amount',
											minWidth : 200,
											hidden : true,
											dataIndex : 'minimumPersonInvoiceAmount',
											renderer : Ext.util.Format.numberRenderer('0.00')
										},
										{
											text : 'Cap Person Batch Amount',
											minWidth : 200,
											hidden : true,
											dataIndex : 'capPersonInvoiceAmount',
											renderer : Ext.util.Format.numberRenderer('0.00')
										},
										{
											text : 'Min Person Day Batch Amount',
											minWidth : 200,
											hidden : true,
											dataIndex : 'minimumPersonDayInvoiceAmount',
											renderer : Ext.util.Format.numberRenderer('0.00')
										},
										{
											text : 'Cap Person Day Batch Amount',
											minWidth : 200,
											flex : 1,
											hidden : true,
											dataIndex : 'capPersonDayInvoiceAmount',
											renderer : Ext.util.Format.numberRenderer('0.00')
										},
										{
											text : 'Min Person Period Batch Amount',
											minWidth : 200,
											flex : 1,
											hidden : true,
											dataIndex : 'minimumPersonPeriodInvoiceAmount',
											renderer : Ext.util.Format.numberRenderer('0.00')
										},
										{
											text : 'Cap Person Period Batch Amount',
											minWidth : 200,
											flex : 1,
											hidden : true,
											dataIndex : 'capPersonPeriodInvoiceAmount',
											renderer : Ext.util.Format.numberRenderer('0.00')
										}, {
											text : 'Flat Fee',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'isFlatFeeForBatch'
										}, {
											text : 'tk1Value',
											minWidth : 100,
											flex : 1,
											reference : 'tk1Column',
											dataIndex : 'tk1Value'
										}, {
											text : 'tk2Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk2Column',
											dataIndex : 'tk2Value'
										}, {
											text : 'tk3Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk3Column',
											dataIndex : 'tk3Value'
										}, {
											text : 'tk4Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk4Column',
											dataIndex : 'tk4Value'
										}, {
											text : 'tk5Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk5Column',
											dataIndex : 'tk5Value'
										}, {
											text : 'tk6Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk6Column',
											dataIndex : 'tk6Value'
										}, {
											text : 'tk7Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk7Column',
											dataIndex : 'tk7Value'
										}, {
											text : 'tk8Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk8Column',
											dataIndex : 'tk8Value'
										}, {
											text : 'tk9Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk9Column',
											dataIndex : 'tk9Value'
										}, {
											text : 'tk10Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											reference : 'tk10Column',
											dataIndex : 'tk10Value'
										} ],
								region : 'center',
								bind : {
									store : '{projectBatchFeeList}'
								},
								flex : 1,
								split : true
							},
							{
								xtype : 'project-projectbatchfeeform',
								url : 'projectBatchFeeController/saveOrUpdateProjectBatchFee',
								region : 'south',
								flex : 2,
								maxHeight : 400,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								permissionType : 'ClProjectBatchFee',
								reference : 'projectBatchFeeForm'
							} ],
					listeners : {
						afterrender : 'populateProjectFeeListBasedOnProjectId'
					}
				});