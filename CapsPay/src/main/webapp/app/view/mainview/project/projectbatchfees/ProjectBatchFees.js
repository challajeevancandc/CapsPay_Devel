/**
 * Project - ProjectBatchFees Detail view .
 * 
 * @author svangara
 */

Ext.define(
				'CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFees',
				{
					extend : 'Ext.container.Container',
					xtype : 'project-projectbatchfees',
					title : 'Project Batch Fees',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFeesModel',
							'CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFeesController',
							'CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFeesForm' ],
					controller : 'project-projectbatchfees-viewctrl',
					viewModel : {
						type : 'project-projectbatchfees-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'projectBatchFeesGrid',
					formReference : 'projectBatchFeesForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								reference : 'projectBatchFeesGrid',
								modelName : 'CapsPay.model.project.ProjectBatchFees',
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
											dataIndex : 'tk1Value'
										}, {
											text : 'tk2Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk2Value'
										}, {
											text : 'tk3Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk3Value'
										}, {
											text : 'tk4Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk4Value'
										}, {
											text : 'tk5Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk5Value'
										}, {
											text : 'tk6Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk6Value'
										}, {
											text : 'tk7Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk7Value'
										}, {
											text : 'tk8Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk8Value'
										}, {
											text : 'tk9Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk9Value'
										}, {
											text : 'tk10Value',
											minWidth : 100,
											flex : 1,
											hidden : true,
											dataIndex : 'tk10Value'
										} ],
								region : 'center',
								bind : {
									store : '{projectBatchFeesList}'
								},
								flex : 1,
								split : true
							},
							{
								xtype : 'project-projectbatchfeesform',
								url : 'projectBatchFeeController/saveOrUpdateProjectBatchFee',
								region : 'south',
								flex : 2,
								maxHeight : 400,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								permissionType : 'ClProjectBatchFee',
								reference : 'projectBatchFeesForm'
							} ],
					listeners : {
						afterrender : 'populateProjectFeeListBasedOnProjectId'
					}
				});