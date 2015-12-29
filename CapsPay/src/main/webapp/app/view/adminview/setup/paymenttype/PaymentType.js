/**
 * Admin's setup - PaymentType detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.paymenttype.PaymentType', {
	extend : 'Ext.container.Container',
	xtype : 'setup-paymenttype',
	title : 'Payment Type',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.paymenttype.PaymentTypeController',
			'CapsPay.view.adminview.setup.paymenttype.PaymentTypeModel',
			'CapsPay.view.adminview.setup.paymenttype.PaymentTypeForm' ],
	controller : 'setup-paymenttype-viewctrl',
	viewModel : {
		type : 'setup-paymenttype-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'paymentTypeGrid',
	formReference : 'paymentTypeForm',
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
		modelName : 'CapsPay.model.setup.PaymentType',
		enablePaging : {
			storeName : '{setupPaymentTypeList}'
		},
//		titleText : 'Payment Type Maintenance',
		reference : 'paymentTypeGrid',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'PaymentTypeId',
			hidden : true,
			minWidth : 200,
			// flex : 1,
			dataIndex : 'paymentTypeId'
		}, {
			text : 'Pay Type',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'paymentType'
		}, {
			text : 'Description',
			minWidth : 200,
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'Multiplier',
			minWidth : 100,
			align : 'right',
			// flex : 1,
			dataIndex : 'scale',
		    renderer:  Ext.util.Format.numberRenderer('0.0000')
		}, {
			text : 'Sort Order',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'sortOrder'
		}, {
			text : 'Status',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'status'
		}, {
			text : 'Exp Mask',
			minWidth : 150,
			// flex : 1,
			dataIndex : 'expenseMask'
		}, {
			text : 'Exp Mask Corp',
			minWidth : 150,
			// flex : 1,
			dataIndex : 'expenseMaskCorp'
		}, {
			text : 'Rev Mask',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'revenueMask'
		}, {
			text : 'Rev Mask Corp',
			minWidth : 150,
			// flex : 1,
			dataIndex : 'revenueMaskCorp'
		}, {
			text : 'Is Vacation',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isVacation'
		}, {
			text : 'Is Usage',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isUsage'
		}, {
			text : 'Is Taxable',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isTaxable'
		}, {
			text : 'Is Session',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isSession'
		}, {
			text : 'Is Multiple',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isMultiple'
		}, {
			text : 'Is Misc',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isMisc'
		}, {
			text : 'Is Holiday',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isHoliday'
		}, {
			text : 'Is Fringeable',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isFringeable'
		}, {
			text : 'Is Feesable',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isFeesable'
		}, {
			text : 'Is Expense',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isExpense'
		}, {
			text : 'Is Compable',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isCompable'
		}, {
			text : 'Is Commissionable',
			minWidth : 120,
			hidden : true,
			// flex : 1,
			dataIndex : 'isCommissionable'
		}, {
			text : 'Is Regular Pay',
			minWidth : 120,
			hidden : true,
			// flex : 1,
			dataIndex : 'isRegularPay'
		}, {
			text : 'Is Overtime Pay',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isOvertimePay'
		}, {
			text : 'Is Supplemental Pay',
			minWidth : 120,
			hidden : true,
			// flex : 1,
			dataIndex : 'isSupplementalPay'
		}, {
			text : 'Is Artist',
			minWidth : 120,
			hidden : true,
			// flex : 1,
			dataIndex : 'isArtist'
		}, {
			text : 'Show Hours',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isShowHours'
		}, {
			text : 'Show Location',
			minWidth : 100,
			hidden : true,
			// flex : 1,
			dataIndex : 'isShowLocation'
		}, {
			text : 'Sicktime Accrual',
			minWidth : 120,
			hidden : true,
			// flex : 1,
			dataIndex : 'isSickTimeAccrual'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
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
			store : '{setupPaymentTypeList}'
		},
		flex : 1
	}, {
		xtype : 'setup-paymenttypeform',
		region : 'south',
		url : 'paymentTypeController/saveOrUpdatePaymentType',
		flex : 3,
		maxHeight : 360,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'PrPayType',
		reference : 'paymentTypeForm'
	} ]
});