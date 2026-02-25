/**
 * Admin's setup - PaymentType form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.paymenttype.PaymentTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-paymenttypeform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 130,
		labelSeparator : ''
	},
	loadRecord: function(record) {
		this.isLoadingRecord = true;
		this.callParent(arguments);
		// store the original deductionTypeId
		this.originalDeductionTypeId = record.get('deductionTypeId');
		this.isLoadingRecord = false;
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'PaymentTypeId',
		hidden : true,
		name : 'paymentTypeId',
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
		name : 'paymentType'
	}, {
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			margin : '0 0 5 10'
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Description',
			width : '50%',
			allowBlank : false,
			maxLength : 40,
			maxWidth : 400,
			name : 'description'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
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
		},{
			xtype : 'checkbox',
			fieldLabel : 'Auto Deduction Default',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 145,
			name : 'isAutoDeductionDefault',
			inputValue: 1,
			uncheckedValue: 0,
			listeners: {
				change: function(cb, newValue, oldValue) {
					var form = cb.up('form');
					var combo = form.down('[name=deductionTypeId]');
					if (newValue) {
						combo.show();
						combo.setDisabled(false);
						combo.allowBlank = false;   // required when visible
						// restore the original value when rechecked
						if (form.originalDeductionTypeId) {
							combo.setValue(form.originalDeductionTypeId);
						}
					} else {
						combo.hide();
						combo.setDisabled(true);
						combo.setValue(0);           // save 0 when disabled
						combo.allowBlank = true;
					}
					if (form.isResetting === true || form.isLoadingRecord === true || form.isRefreshing === true) {
						return;
					}
					var isApply = form.down('[name=isApplyAutoDeduction]').getValue();
					if (isApply && oldValue === true && newValue === false) {
						Ext.Msg.alert(
							'Not Allowed',
							'You cannot uncheck "Auto Deduction Default" while "Apply Auto Deduction" is enabled.'
						);
						// Revert selection
						cb.setValue(true);
						return; // stop further UI logic
					}
				}
			}
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Deduction Type',
			bind : {
				store : '{deductionTypeList}'
			},
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			forceSelection : true,
			labelWidth : 160,
			width : '50%',
			maxWidth : 300,
			name : 'deductionTypeId',
			hidden: true,        // initially hidden
			disabled: true,      // disabled until checkbox checked
			allowBlank: true,    // allow empty when hidden
			listConfig: {
				maxHeight: 250,
				shadow: true
			}
		}
		]
	}, {
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			margin : '0 0 5 10'
		},
		items : [{
			xtype : 'customnumberfield',
			fieldLabel : 'Multiplier',
			decimalPrecision : 4,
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
		},{
			xtype : 'checkbox',
			fieldLabel : 'Apply Auto Deduction',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 145,
			name : 'isApplyAutoDeduction',
			inputValue: 1,
			uncheckedValue: 0,
			listeners: {
				change: function(cb, newValue) {
					var form = cb.up('form');
					var autoDefault = form.down('[name=isAutoDeductionDefault]');

					if (newValue) {
						autoDefault.setValue(true);      // auto-check it
						autoDefault.setDisabled(false);  // keep active if needed
					} else {
						autoDefault.setDisabled(false);
						autoDefault.setValue(false);
					}
				}
			}
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			margin : '0 0 5 10'
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Revenue Mask',
			anchor : '70%',
			width : '50%',
			allowBlank : false,
			maxLength : 30,
			maxWidth : 400,
			name : 'revenueMask'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Corporate Revenue Mask',
			width : '50%',
			maxLength : 30,
			allowBlank : false,
			maxWidth : 300,
			labelWidth : 160,
			name : 'revenueMaskCorp'
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			labelWidth : 130,
			margin : '0 0 5 10'
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Expense Mask',
			anchor : '70%',
			width : '50%',
			allowBlank : false,
			maxLength : 30,
			maxWidth : 400,
			name : 'expenseMask'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Corporate Expense Mask',
			width : '50%',
			maxLength : 30,
			labelWidth : 160,
			allowBlank : false,
			maxWidth : 300,
			name : 'expenseMaskCorp'
		}]
	}, {
		xtype : 'tbspacer',
		height : 10,
		anchor : '100%'
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [{
			xtype : 'checkbox',
			fieldLabel : 'Other Pay',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isSession'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Vacation Pay',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 145,
			name : 'isVacation'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Taxable',
			labelWidth : 90,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 155,
			name : 'isTaxable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Expense',
			labelWidth : 100,
			width : '25%',
			maxWidth : 150,
			name : 'isExpense'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Regular Pay',
			labelWidth : 110,
			width : '25%',
			maxWidth : 150,
			name : 'isRegularPay'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Worked Hours',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isPtWorkedHours',
			reference :'isPtWorkedHours',
			listeners : {
				change : 'isPtWorkedHoursChange'
			}
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Meal Penalty',
			labelWidth : 175,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isMealPenalty',
			reference :'isMealPenalty'

		}]
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [{
			xtype : 'checkbox',
			labelWidth : 130,
			margin : '0 0 0 10',
			fieldLabel : 'Artist',
			width : '25%',
			maxWidth : 150,
			name : 'isArtist'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Holiday Pay',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 145,
			name : 'isHoliday'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Fringeable',
			labelWidth : 90,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 155,
			name : 'isFringeable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Compable',
			labelWidth : 100,
			width : '25%',
			maxWidth : 150,
			name : 'isCompable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Overtime Pay',
			labelWidth : 110,
			width : '25%',
			maxWidth : 150,
			name : 'isOvertimePay'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Non Worked Hours',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isPtNonWorkedHours',
			reference :'isPtNonWorkedHours',
			listeners : {
				change : 'isPtNonWorkedHoursChange'
			}
		},{
			xtype : 'checkbox',
			fieldLabel : 'Nondiscretionary',
			labelWidth : 175,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isNondiscretionary'
		}]
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [{
			xtype : 'checkbox',
			fieldLabel : 'Show Hours',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isShowHours'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Miscellaneous Pay',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 145,
			name : 'isMisc'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Feesable',
			labelWidth : 90,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 155,
			name : 'isFeesable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Commissionable',
			labelWidth : 100,
			width : '25%',
			maxWidth : 150,
			name : 'isCommissionable'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Supplemental Pay',
			labelWidth : 110,
			width : '25%',
			maxWidth : 150,
			name : 'isSupplementalPay'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'FICA and Med Exempt',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isFicaAndMedExempt'
		},{
			xtype : 'checkbox',
			fieldLabel : 'Exclude from Vacation Accruals',
			labelWidth : 175,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isExcludeFromVacationAccruals'
		}]
	}, {
		xtype : 'container',
		margin : '0 0 5 0',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			inputValue : 1,
			uncheckedValue : 0
		},
		items : [{
			xtype : 'checkbox',
			fieldLabel : 'Show Location',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isShowLocation'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Sicktime Accrual',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 145,
			name : 'isSickTimeAccrual'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Is Worked Hours',
			labelWidth : 90,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 155,
			name : 'isWorkedHours'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Multiple',
			labelWidth : 100,
			width : '25%',
			maxWidth : 150,
			name : 'isMultiple'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Usage',
			labelWidth : 110,
			width : '25%',
			maxWidth : 150,
			name : 'isUsage'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'SDI Exempt',
			labelWidth : 120,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isSDIExempt'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Sick Pay',
			labelWidth : 175,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 150,
			name : 'isSickPay'
		}]
	},{
			xtype : 'container',
			margin : '0 0 5 0',
			layout : 'hbox',
			anchor : '100%',
			defaults : {
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Daily Pay',
				labelWidth : 130,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 150,
				name : 'isDailyPay',
				reference :'isDailyPay'
			},
			{
				xtype : 'checkbox',
				fieldLabel : 'Vacation Accrual Taken',
				labelWidth : 127,
				margin : '0 0 0 10',
				width : '25%',
				maxWidth : 155,
				name : 'isVacationAccrualTaken',
				reference :'isVacationAccrualTaken'
			}]
		}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 10',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}]
});