/**
 * Project - ProjectBatchFees Detail view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFees', {
	extend : 'Ext.container.Container',
	xtype : 'project-projectbatchfees',
	title : 'Project Batch Fees',
	requires : [ 'Ext.container.Container',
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
	items : [ {
		xtype : 'customgrid',
		reference : 'projectBatchFeesGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Fee Type',
			minWidth : 100,
			flex : 1,
			dataIndex : 'feeType'
		}, {
			text : 'Rate',
			minWidth : 100,
			flex : 1,
			dataIndex : 'rate'
		}, {
			text : 'Default',
			minWidth : 300,
			hidden : true,
			dataIndex : 'isDefault'
		}, {
			text : 'Update Count',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'UpdateDatetime',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update User',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'Min Person Batch Amt',
			minWidth : 200,
			hidden : true,
			dataIndex : 'minPersonInvoiceAmt'
		}, {
			text : 'Cap Person Batch Amt',
			minWidth : 200,
			hidden : true,
			dataIndex : 'capPersonInvoiceAmt'
		}, {
			text : 'Min Person Day Batch Amt',
			minWidth : 200,
			hidden : true,
			dataIndex : 'minPersonDayInvoiceAmt'
		}, {
			text : 'Cap Person Day Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capPersonDayInvoiceAmt'
		}, {
			text : 'Min Person Period Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'minPersonPeriodInvoiceAmt'
		}, {
			text : 'Cap Person Period Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capPersonPeriodInvoiceAmt'
		}, {
			text : 'Flat Fee',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'isFlatFeeForBatch'
		}, {
			text : 'AICP#',
			minWidth : 100,
			flex : 1,
			dataIndex : 'capTotalInvoiceAmt'
		} ],
		region : 'center',
		bind : {
			store : '{projectBatchFeesList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'project-projectbatchfeesform',
		url : '',
		region : 'south',
		flex : 2,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'projectBatchFeesForm'
	}

	]
});