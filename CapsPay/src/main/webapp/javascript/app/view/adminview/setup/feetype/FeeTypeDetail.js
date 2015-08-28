/**
 * Admin's setup - FeeType detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.feetype.FeeTypeDetail', {
	extend : 'Ext.container.Container',
	xtype : 'setup-feetypedetail',
	title : 'Fee Type',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.feetype.FeeTypeDetailController',
			'CapsPay.view.adminview.setup.feetype.FeeTypeDetailModel',
			'CapsPay.view.adminview.setup.feetype.FeeTypeForm' ],
	controller : 'setup-feetypedetail-viewctrl',
	viewModel : {
		type : 'setup-feetypedetail-viewmodel'
	},
	// added property to get the grid object and form 
	// dynamically
	gridReference : 'feeTypeGrid',
	formReference : 'feeTypeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.FeeType',
		//for paging
		enablePaging : {
			storeName : '{setupFeeTypeList}'
		},
		titleText : 'Fee Type',
		reference : 'feeTypeGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdFee Type',
			hidden : true,
			minWidth : 100,
			//flex : 1,
			dataIndex : 'id'
		}, {
			text : 'Fee Type',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'feeType'
		}, {
			text : 'Description',
			minWidth : 300,
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'Acct Code',
			minWidth : 100,
			align : 'right',
			//flex : 1,
			dataIndex : 'acctCode'
		}, {
			text : 'Rate',
			minWidth : 100,
			//flex : 1,
			dataIndex : 'rate'
		}, {
			text : 'Rate Type',
			minWidth : 100,
			//flex : 1,
			dataIndex : 'rateType'
		}, {
			text : 'Overhead Type',
			minWidth : 150,
			//flex : 1,
			dataIndex : 'overheadType'
		}, {
			text : 'Overhead Type CC',
			minWidth : 150,
			//flex : 1,
			dataIndex : 'overheadTypeCc'
		}, {
			text : 'Overhead Type UF',
			minWidth : 100,
			//flex : 1,
			dataIndex : 'overheadTypeUf'
		}, {
			text : 'Is Calc Taxable Gross',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalcTaxableGross'
		}, {
			text : 'Is Calc NonTax Gross',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalcNonTaxGross'
		}, {
			text : 'Is Calc Taxable Expenses',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalcTaxableExpenses'
		}, {
			text : 'Is Calc NonTax Expenses',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalcNonTaxExpenses'
		}, {
			text : 'Is Calc Taxes',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalcTaxes'
		}, {
			text : 'Is Calc Union',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalcUnion'
		}, {
			text : 'Is Calc Wc',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalcWc'
		}, {
			text : 'Is Based on WC',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isBasedOnWc'
		}, {
			text : 'Is Local',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isLocal'
		}, {
			text : 'Is State',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isState'
		}, {
			text : 'Not Before Client Payroll Weeks',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'notBeforeClientPayrollWeeks'
		}, {
			text : 'Not Before Client Total Gross',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'notBeforeClientTotalGross'
		}, {
			text : 'Min Person Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'minPersonInvoiceAmt'
		}, {
			text : 'Cap Person Invoice Amt',
			minWidth : 120,
			hidden : true,
			//flex : 1,
			dataIndex : 'capPersonInvoiceAmt'
		}, {
			text : 'Min Person Day Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'minPersonDayInvoiceAmt'
		}, {
			text : 'Cap Person Day Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'capPersonDayInvoiceAmt'
		}, {
			text : 'Min Person Period Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'minPersonPeriodInvoiceAmt'
		}, {
			text : 'Cap Person Period Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'capPersonPeriodInvoiceAmt'
		}, {
			text : 'Min Invoice Amt',
			minWidth : 120,
			hidden : true,
			//flex : 1,
			dataIndex : 'minInvoiceAmt'
		}, {
			text : 'Cap Total Invoice Amt',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'capTotalInvoiceAmt'
		}, {
			text : 'Status',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'status'
		}, {
			text : 'Employee Type',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'employeeType'
		}, {
			text : 'Is Calc Flat Percent',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'isCalcFlatPercent'
		}, {
			text : 'Id Union Local',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'idUnionLocal'
		}, {
			text : 'Id Contract',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'idContract'
		}, {
			text : 'NotBeforePayDateCol',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'notBeforePayDateCol'
		}, {
			text : 'Is Allow For Batch',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'isAllowForBatch'
		}, {
			text : 'Is Gl Breakdown',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'isGlBreakdown'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateDateTime',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupFeeTypeList}'
		},
		flex : 1
	}, {
		xtype : 'setup-feetypeform',
		region : 'south',
		url : '',
		flex : 4,
		maxHeight : 530,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'feeTypeForm'
	} ],
	
	listeners:{
		afterrender : 'onOverheadTypeViewRender'
	}
});