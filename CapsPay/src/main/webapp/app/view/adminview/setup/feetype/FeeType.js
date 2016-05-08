/**
 * Admin's setup - FeeType detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.feetype.FeeType', {
	extend : 'Ext.container.Container',
	xtype : 'setup-feetype',
	title : 'Fee Type',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.feetype.FeeTypeController',
			'CapsPay.view.adminview.setup.feetype.FeeTypeModel',
			'CapsPay.view.adminview.setup.feetype.FeeTypeForm' ],
	controller : 'setup-feetype-viewctrl',
	viewModel : {
		type : 'setup-feetype-viewmodel'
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
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.FeeType',
		//for paging
		enablePaging : {
			storeName : '{setupFeeTypeList}'
		},
		reference : 'feeTypeGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Fee Type Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'feeTypeId'
		}, {
			text : 'Fee Type',
			minWidth : 200,
			dataIndex : 'feeType',
			filterField : true
		}, {
			text : 'Description',
			minWidth : 300,
			flex : 1,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'Acct Code Id',
			minWidth : 100,
			hidden : true,
			align : 'right',
			dataIndex : 'accountId',
			filterField : true
		},{
			text : 'Acct Code',
			minWidth : 100,
			align : 'right',
			dataIndex : 'glAccount',
			filterField : true
		}, {
			text : 'Rate',
			minWidth : 100,
			//flex : 1,
			dataIndex : 'rate',
			renderer:  Ext.util.Format.numberRenderer('0.000000'),
			filterField : true
		}, {
			text : 'Rate Type',
			minWidth : 100,
			//flex : 1,
			dataIndex : 'rateType',
			filterField : true
		}, {
			text : 'Overhead Type Id',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'overheadTypeId'
		}, {
			text : 'Overhead Type CC Id',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'costCodeOverheadTypeId'
		}, {
			text : 'Overhead Type UF Id',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'uploadFilesOverheadTypeId'
		}, {
			text : 'Overhead Type',
			minWidth : 150,
			//flex : 1,
			dataIndex : 'overheadType',
			filterField : true
		}, {
			text : 'Overhead Type CC',
			minWidth : 150,
			//flex : 1,
			dataIndex : 'costCodeOverheadType',
			filterField : true
		}, {
			text : 'Overhead Type UF',
			minWidth : 100,
			//flex : 1,
			dataIndex : 'uploadFilesOverheadType',
			filterField : true
		}, {
			text : 'Is Calc Taxable Gross',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalculateOnTaxableGross'
		}, {
			text : 'Is Calc NonTax Gross',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalculateOnNonTaxableGross'
		}, {
			text : 'Is Calc Taxable Expenses',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalculateOnTaxableExpenses'
		}, {
			text : 'Is Calc NonTax Expenses',
			minWidth : 150,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalculateOnNonTaxableExpenses'
		}, {
			text : 'Is Calc Taxes',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalculateOnTaxes'
		}, 
		{
			text : 'Is Calc Union',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalculateOnFringes'
		},
		{
			text : 'Is Calc Wc',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalculateOnWorkersCompensation'
		}, {
			text : 'Is Based on WC',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isBasedOnWorkersCompensationType'
		}, 
		{
			text : 'Is Local',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isCalculateOnInvoiceTotal'
		}, {
			text : 'Is State',
			minWidth : 100,
			hidden : true,
			//flex : 1,
			dataIndex : 'isBasedOnLocation'
		}, 
		{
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
			dataIndex : 'minPersonInvoiceAmount'
		}, {
			text : 'Cap Person Invoice Amt',
			minWidth : 120,
			hidden : true,
			//flex : 1,
			dataIndex : 'capPersonInvoiceAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Min Person Day Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'minPersonDayInvoiceAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Cap Person Day Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'capPersonDayInvoiceAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Min Person Period Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'minPersonPeriodInvoiceAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Cap Person Period Invoice Amt',
			minWidth : 200,
			hidden : true,
			//flex : 1,
			dataIndex : 'capPersonPeriodInvoiceAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Min Invoice Amt',
			minWidth : 120,
			hidden : true,
			//flex : 1,
			dataIndex : 'minInvoiceAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Cap Total Invoice Amt',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'capTotalInvoiceAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00')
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
		}, 
		/*{
			text : 'Is Calc Flat Percent',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'isCalcFlatPercent'
		},*/
		{
			text : 'Union Local Id',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'unionLocalId'
		}, {
			text : 'Contract Id',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'contractId'
		}, {
			text : 'NotBeforePayDateCol',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'notBeforePayDate'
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
		url : 'feeTypeController/saveOrUpdateFeeType',
		flex : 4,
		maxHeight : 530,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'CfFeeType',
		reference : 'feeTypeForm'
	} ],	
	listeners:{
		afterrender : 'onOverheadTypeViewRender'
	}
});