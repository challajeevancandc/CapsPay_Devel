/**
 * Batch - BatchFee Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchfee.BatchFee', {
	extend : 'Ext.container.Container',
	xtype : 'batch-batchfee',
	title : 'Batch Fees',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.batch.batchfee.BatchFeeModel',
			'CapsPay.view.mainview.batch.batchfee.BatchFeeController',
			'CapsPay.view.mainview.batch.batchfee.BatchFeeForm' ],
	controller : 'batch-batchfee-viewctrl',
	viewModel : {
		type : 'batch-batchfee-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'batchFeeGrid',
	formReference : 'batchFeeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		modelName : 'CapsPay.model.batch.BatchFee',
		reference : 'batchFeeGrid',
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
			dataIndex : 'rate',
			renderer:  Ext.util.Format.numberRenderer('0.0000')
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
			dataIndex : 'createDatetime'
		},
		 {
			text : 'UpdateDatetime',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateDatetime'
		}, 
		{
			text : 'Update User',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateUser'
		},
		{
			text : 'Update Count',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateCount'
		},
		{
			text : 'Min Person Batch Amt',
			minWidth : 200,
			hidden : true,
			dataIndex : 'minimumPersonBatchAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Cap Person Batch Amt',
			minWidth : 200,
			hidden : true,
			dataIndex : 'capPersonBatchAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Min Person Day Batch Amt',
			minWidth : 200,
			hidden : true,
			dataIndex : 'minimumPersonDayBatchAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Cap Person Day Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capPersonDayBatchAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Min Person Period Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'minimumPersonPeriodBatchAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Cap Person Period Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capPersonPeriodBatchAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		},
		{
			text : 'Min Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'minimumBatchAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Cap Total Batch Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capTotalBatchAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		},
		{
			text : 'Batch Fee Id',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'batchFeeId'
		}, {
			text : 'Fee Type Id',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'feeTypeId'
		},
		{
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
			store : '{batchFeeList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'batch-batchfeeform',
		url : 'batchFeeController/saveOrUpdateBatchFee',
		region : 'south',
		flex : 2,
		maxHeight : 400,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'PaBatchFee',
		reference : 'batchFeeForm'
	}
	],
	listeners : {
		afterrender : 'populateFeeListBasedOnBatchId'
	}
});