/**
 * Admin's setup - PaymentType form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.paymenttype.PaymentTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-paymenttypeform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 130
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdPayType',
		hidden : true,
		name : 'id',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Payment Type',
		anchor : '70%',
		maxWidth : 300,
		allowBlank : false,
		style : {
			marginLeft : '10px;'
		},
		marginLeft : '10',
		maxLength : 20,
		name : 'payType'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			margin : '0 0 0 10'
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Description',
			// anchor : '70%',
			width : '50%',
			allowBlank : false,
			maxLength : 40,
			maxWidth : 400,
			name : 'description'
		}, {
			xtype : 'combo',
			fieldLabel : 'Status',
			bind : {
				store : '{statusList}'
			},
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			allowBlank : false,
			forceSelection : true,
			labelWidth : 160,
			width : '50%',
			maxWidth : 300,
			name : 'status'
		}

		]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			margin : '0 0 0 10'
		},
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Multiplier',
			decimalPrecision : 4,
			// anchor : '70%',
			width : '50%',
			allowBlank : false,
			maxLength : 16,
			maxWidth : 300,
			name : 'scale'
		}, {
			xtype : 'tbspacer',
			maxWidth : 90,
			width : 90
		}, {
			xtype : 'numberfield',
			fieldLabel : 'Sort Order',
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			minValue : 0,
			width : '50%',
			maxLength : 4,
			allowBlank : false,
			labelWidth : 160,
			maxWidth : 300,
			name : 'sortOrder'
		}

		]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			margin : '0 0 0 10'
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Revenue Mask',
			anchor : '70%',
			width : '50%',
			allowBlank : false,
			maxLength : 30,
			maxWidth : 400,
			name : 'revMask'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Corporate Revenue Mask',
			width : '50%',
			maxLength : 30,
			allowBlank : false,
			maxWidth : 300,
			labelWidth : 160,
			name : 'revMaskCorp'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			margin : '0 0 0 10'
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Expense Mask',
			anchor : '70%',
			width : '50%',
			allowBlank : false,
			maxLength : 30,
			maxWidth : 400,
			name : 'expMask'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Corporate Expense Mask',
			width : '50%',
			maxLength : 30,
			labelWidth : 160,
			allowBlank : false,
			maxWidth : 300,
			name : 'expMaskCorp'
		} ]
	}, {
		xtype : 'tbspacer',
		height : 30,
		anchor : '100%'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10'
		},
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Other Pay',
			width : '25%',
			maxWidth : 150,
			name : 'isSession'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Vacation Pay',
			width : '25%',
			maxWidth : 150,
			name : 'isVacation'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Taxable',
			width : '25%',
			maxWidth : 150,
			name : 'isTaxable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Expense',
			width : '25%',
			maxWidth : 150,
			name : 'isExpense'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Regular Pay',
			width : '25%',
			maxWidth : 150,
			name : 'isRegularPay'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10'
		},
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Multiple Rates',
			width : '25%',
			maxWidth : 150,
			name : 'isMultiple'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Holiday Pay',
			width : '25%',
			maxWidth : 150,
			name : 'isHoliday'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Fringeable',
			width : '25%',
			maxWidth : 150,
			name : 'isFringeable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Compable',
			width : '25%',
			maxWidth : 150,
			name : 'isCompable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Overtime Pay',
			width : '25%',
			maxWidth : 150,
			name : 'isOvertimePay'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10'
		},
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Based on Usage',
			width : '25%',
			maxWidth : 150,
			name : 'isUsage'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Miscellaneuos Pay',
			width : '25%',
			maxWidth : 150,
			name : 'isMisc'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Feasable',
			width : '25%',
			maxWidth : 150,
			name : 'isFeesable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Commissionable',
			width : '25%',
			maxWidth : 150,
			name : 'isCommissionable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Supplemental Pay',
			width : '25%',
			maxWidth : 150,
			name : 'isSupplementalPay'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10'
		},
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Artist',
			width : '25%',
			maxWidth : 150,
			name : 'isArtist'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Show Hours',
			width : '25%',
			maxWidth : 150,
			name : 'isShowHours'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Show Location',
			width : '25%',
			maxWidth : 150,
			name : 'isShowLocation'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Sicktime Accrual',
			width : '25%',
			maxWidth : 150,
			name : 'isSickTimeAccrual'
		} ]
	}, {
		xtype : 'tbspacer',
		height : 20,
		anchor : '100%'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By',
			style : {
				marginLeft : '10px;'
			},
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : '2%'
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : '2%'
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]
});