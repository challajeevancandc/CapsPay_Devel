/**
 * Batch - Batch Deduction detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchDeduction', {
	extend : 'Ext.container.Container',
	xtype : 'batch-batchdeduction',
	title : ' Batch Deductions',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.batch.batchdeductions.BatchDeductionController',
			'CapsPay.view.mainview.batch.batchdeductions.BatchDeductionModel',
			'CapsPay.view.mainview.batch.batchdeductions.BatchDeductionForm' ],
	controller : 'batch-batchdeduction-viewctrl',
	viewModel : {
		type : 'batch-batchdeduction-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'batchDeductionGrid',
	formReference : 'batchDeductionForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		reference : 'batchDeductionGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdBatchDeduction',
			hidden : true,
			minWidth : 100,
			dataIndex : 'id'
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
		}, {
			text : 'Vendor',
			minWidth : 200,
			dataIndex : 'vendor'
		}, {
			text : 'Tk1',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk1'
		}, {
			text : 'Tk2',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk2'
		}, {
			text : 'Tk3',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk3'
		}, {
			text : 'Tk4',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk4'
		}, {
			text : 'Tk5',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk5'
		}, {
			text : 'Tk6',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk6'
		}, {
			text : 'Tk7',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk7'
		}, {
			text : 'Tk8',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk8'
		}, {
			text : 'Tk9',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk9'
		}, {
			text : 'Tk10',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk10'
		} ],
		bind : {
			store : '{batchDeductionList}'
		},
		flex : 1
	}, {
		xtype : 'batch-batchdeductionform',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'batchDeductionForm'
	} ]
});