/**
 * Client - Client Fee Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFee', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientfee',
	title : 'Client Fees',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.client.clientfees.ClientFeeModel',
			'CapsPay.view.adminview.client.clientfees.ClientFeeController',
			'CapsPay.view.adminview.client.clientfees.ClientFeeForm' ],
	controller : 'client-clientfee-viewctrl',
	viewModel : {
		type : 'client-clientfee-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'clientFeeGrid',
	formReference : 'clientFeeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.ClientFee',
		reference : 'clientFeeGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Fee Type',
			minWidth : 100,
			flex : 1,
			dataIndex : 'feeType'
		}, {
			text : 'Cost Code',
			minWidth : 100,
			flex : 1,
			dataIndex : 'costCode'
		}, {
			text : 'Rate',
			minWidth : 100,
			flex : 1,
			dataIndex : 'rate'
		}, {
			text : 'Is Default',
			minWidth : 300,
			hidden : true,
			dataIndex : 'isDefault'
		}, {
			text : 'Create Datetime',
			minWidth : 100,
			hidden : true,
			dataIndex : 'createDatetime'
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
			text : 'Not Before Client Payroll Weeks',
			minWidth : 200,
			hidden : true,
			dataIndex : 'notBeforeClientPayrollWeeks'
		}, {
			text : 'Not Before Client Total Gross',
			minWidth : 200,
			hidden : true,
			dataIndex : 'notBeforeClientTotalGross'
		}, {
			text : 'Not Before Pay Date',
			minWidth : 200,
			hidden : true,
			dataIndex : 'notBeforePayDate'
		}, {
			text : 'Min Person Invoice Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'minPersonInvoiceAmt'
		}, {
			text : 'Cap Person Invoice Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capPersonInvoiceAmt'
		}, {
			text : 'Min Person Day Invoice Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'minPersonDayInvoiceAmt'
		}, {
			text : 'Cap Person Day Invoice Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capPersonDayInvoiceAmt'
		}, {
			text : 'Min Person Period Invoice Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'minPersonPeriodInvoiceAmt'
		}, {
			text : 'Cap Person Period Invoice Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capPersonPeriodInvoiceAmt'
		}, {
			text : 'Min Invoice Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'minInvoiceAmt'
		}, {
			text : 'Cap Total Invoice Amt',
			minWidth : 200,
			flex : 1,
			hidden : true,
			dataIndex : 'capTotalInvoiceAmt'
		}, {
			text : 'Client Fee Id',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'clientFeeId'
		}, {
			text : 'Fee Type Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'feeTypeId'
		}, {
			text : 'Default Rate',
			minWidth : 100,
			hidden : true,
			dataIndex : 'defaultRate'
		}, {
			text : 'Description',
			minWidth : 200,
			hidden : true,
			flex : 1,
			dataIndex : 'description'
		} ],
		region : 'center',
		bind : {
			store : '{clientFeeList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'client-clientfeeform',
		url : 'clientFeesController/saveOrUpdateClientFees',
		region : 'south',
		flex : 2,
		maxHeight : 400,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'clientFeeForm'
	}

	]
});