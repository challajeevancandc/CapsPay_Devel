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
		modelName : 'CapsPay.model.batch.BatchFees',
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
			text : 'AICP#',
			minWidth : 100,
			flex : 1,
			dataIndex : 'tk1Value'
		} ],
		region : 'center',
		bind : {
			store : '{batchFeeList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'batch-batchfeesform',
		url : 'batchFeeController/saveOrUpdateBatchFee',
		region : 'south',
		flex : 2,
		maxHeight : 400,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'PaBatchFee',
		reference : 'batchFeesForm'
	}
	],
	listeners : {
		afterrender : 'populateFeeListBasedOnBatchId'
	}
});