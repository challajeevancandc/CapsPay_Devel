/**
 * Admin's setup - PaymentType detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.paymenttype.PaymentType', {
	extend : 'Ext.form.Panel',
	xtype : 'setup-paymenttype',
	title : 'Payment Type',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.setup.paymenttype.PaymentTypeController', 'CapsPay.view.adminview.setup.paymenttype.PaymentTypeModel', 'CapsPay.view.adminview.setup.paymenttype.PaymentTypeForm'],
	controller : 'setup-paymenttype-viewctrl',
	viewModel : {
		type : 'setup-paymenttype-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'paymentTypeGrid',
	formReference : 'paymentTypeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.setup.PaymentType',
		enablePaging : {
			storeName : '{setupPaymentTypeList}'
		},
		reference : 'paymentTypeGrid',
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'PaymentTypeId',
			hidden : true,
			minWidth : 200,
			dataIndex : 'paymentTypeId'
		}, {
			text : 'Pay Type',
			minWidth : 100,
			dataIndex : 'paymentType',
			filterField : true
		}, {
			text : 'Description',
			minWidth : 200,
			flex : 1,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'Multiplier',
			minWidth : 100,
			align : 'right',
			dataIndex : 'scale',
			filterField : true,
			renderer : Ext.util.Format.numberRenderer('0.0000')
		}, {
			text : 'Sort Order',
			minWidth : 100,
			dataIndex : 'sortOrder',
			filterField : true
		}, {
			text : 'Status',
			minWidth : 100,
			dataIndex : 'status',
			filterField : {
				xtype : 'combobox',
				store : [['=A', 'A'], ['=I', 'I']]
			}
		}, {
			text : 'Exp Mask',
			minWidth : 150,
			dataIndex : 'expenseMask',
			filterField : true
		}, {
			text : 'Exp Mask Corp',
			minWidth : 150,
			dataIndex : 'expenseMaskCorp',
			filterField : true
		}, {
			text : 'Rev Mask',
			minWidth : 100,
			dataIndex : 'revenueMask',
			filterField : true
		}, {
			text : 'Rev Mask Corp',
			minWidth : 150,
			dataIndex : 'revenueMaskCorp',
			filterField : true
		}, {
			text : 'Auto Deduction Default',
			minWidth : 100,
			dataIndex : 'isAutoDeductionDefault',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Apply Auto Deduction',
			minWidth : 100,
			dataIndex : 'isApplyAutoDeduction',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Deduction Type',
			minWidth : 150,
			hidden : true,
			dataIndex : 'deductionTypeId'
		}, {
			text : 'Is Vacation',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isVacation',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Usage',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isUsage',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Taxable',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isTaxable',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Session',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isSession',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Multiple',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isMultiple',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Misc',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isMisc',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Holiday',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isHoliday',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Fringeable',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isFringeable',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Feesable',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isFeesable',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Expense',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isExpense',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Compable',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isCompable',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Commissionable',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isCommissionable',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Regular Pay',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isRegularPay',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Overtime Pay',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isOvertimePay',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Supplemental Pay',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isSupplementalPay',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is Artist',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isArtist',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Non Worked Hours',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isPtNonWorkedHours',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Worked Hours',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isPtWorkedHours',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Show Hours',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isShowHours'
		}, {
			text : 'Show Location',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isShowLocation',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Sicktime Accrual',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isSickTimeAccrual',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is FICA and Med Exempt',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isFicaAndMedExempt',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Is SDI Exempt',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isSDIExempt',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Nondiscretionary',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isNondiscretionary',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		},{
			text : 'Daily Pay',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isDailyPay',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Vacation Accrual Taken',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isVacationAccrualTaken',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}, {
			text : 'Exclude from Vacation Accruals',
			minWidth : 120,
			hidden : true,
			dataIndex : 'isExcludeFromVacationAccruals',
			filterField : {
				xtype : 'combobox',
				store : [['=0', '0'], ['=1', '1']]
			}
		}],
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
	}]
});