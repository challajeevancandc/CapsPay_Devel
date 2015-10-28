/**
 * Batch - BatchFees Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchfees.BatchFees', {
	extend : 'Ext.container.Container',
	xtype : 'batch-batchfees',
	title : 'Batch Fees',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.batch.batchfees.BatchFeesModel',
			'CapsPay.view.mainview.batch.batchfees.BatchFeesController',
			'CapsPay.view.mainview.batch.batchfees.BatchFeesForm' ],
	controller : 'batch-batchfees-viewctrl',
	viewModel : {
		type : 'batch-batchfees-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'batchFeesGrid',
	formReference : 'batchFeesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		reference : 'batchFeesGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Fee Type',
			minWidth : 100,
			flex : 1,
			dataIndex : 'feeType'
		}, 
		{
			text : 'Rate Type',
			minWidth : 100,
			hidden : true,
			dataIndex : 'rateType'
		},
		{
			text : 'Rate',
			minWidth : 100,
			flex : 1,
			dataIndex : 'rate'
		}, {
			text : 'Default',
			minWidth : 300,
			hidden : true,
			dataIndex : 'isDefault'
		},
		{
			text : 'CreatedDatetime',
			minWidth : 100,
			hidden : true,
			dataIndex : 'createdDatetime'
		},
		{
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
		},
		{
			text : 'Min Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'minTotalBatchAmt'
		}, {
			text : 'Cap Total Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capTotalBatchAmt'
		},
		{
			text : 'IdBatch Fee',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'idBatchFee'
		}, {
			text : 'Id Fee Type',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'idFeeType'
		},
		{
			text : 'Flat Fee',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'isFlatFeeForBatch'
		}, {
			text : 'AICP#',
			minWidth : 100,
			flex : 1,
			dataIndex : 'aicpNumber'
		} ],
		region : 'center',
		bind : {
			store : '{batchFeesList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'batch-batchfeesform',
		url : '',
		region : 'south',
		flex : 2,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'batchFeesForm'
	}

	]
});