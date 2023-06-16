/**
 * This is contract union deduction form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.ContractUnionDeductionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype : 'setup-contractuniondeductionform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	layout : 'anchor',
	fieldDefaults : {
		labelWidth : 150,
		labelSeparator : ''
	},
	defaults : {
		xtype : 'customtextfield',
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'ContractUnionDeductionId',
		hidden : true,
		name : 'contractUnionDeductionId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */

	{
		xtype : 'container',
		layout : 'column',
		defaults : {
			maxWidth : 300
		},
		items : [{
			columnWidth : .3,
			xtype : 'container',
			defaults : {
				labelWidth : 150,
				maxWidth : 300
			},
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Deduction Type',
				listConfig : {
					minWidth : 250
				},
				bind : {
					store : '{deductionTypeComboList}'
				},
				forceSelection : true,
				valueField : 'deductionTypeId',
				displayField : 'deductionTypeDescription',
				queryMode : 'local',
				allowBlank : false,
				reference : 'deductionTypeCmb',
				name : 'deductionTypeId',
				listeners : {
					select : 'onDeductionTypeSelect'
				}
			}, {
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				maxWidth : 260,
				allowBlank : false,
				format : Helper.getDefaultDateFormat(),
				name : 'effectiveDate'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Is Active',
				inputValue : 1,
				uncheckedValue : 0,
				checked : true,
				reference : 'cbIsActive',
				name : 'isActive',
				listeners : {
					change : 'isActiveChecked'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Calculate On',
				bind : {
					store : '{calculateOnComboList}'
				},
				valueField : 'calculateOnValue',
				displayField : 'calculateOnDescription',
				queryMode : 'local',
				forceSelection : true,
				allowBlank : false,
				reference : 'calculateOnField',
				name : 'calculateOn',
				listeners : {
					select : 'calculateOnSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'When to deduct',
				bind : {
					store : '{whenToDeductionComboList}'
				},
				valueField : 'deductPayValue',
				displayField : 'deductPayDescription',
				queryMode : 'local',
				name : 'payCycle'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Lifetime Amount',
				maxLength : 9,
				decimalPrecision : 2,
				maxWidth : 260,
				reference : 'capLifetimeAmount',
				/* allowBlank : false, */
				name : 'capLifetimeAmount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Month Amount',
				maxLength : 9,
				decimalPrecision : 2,
				maxWidth : 260,
				reference : 'capMonthAmount',
				/* allowBlank : false, */
				name : 'capMonthAmount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Employer Match Amount',
				maxLength : 9,
				decimalPrecision : 2,
				maxWidth : 260,
				name : 'employerMatchAmount'
			}, /*
				 * { xtype : 'textfield', fieldLabel : 'Bank Account', reference : 'txtBankAccount', maxLength : 20, name : 'bankAccount' },
				 */{
				xtype : 'fieldcontainer',
				fieldLabel : 'Vendor Number',
				layout : {
					type : 'hbox',
					pack : 'start',
					align : 'stretch'
				},
				items : [{
					xtype : 'textfield',
					name : 'vendorId',
					reference : 'txtVendorId',
					hidden : true,
					flex : 1
				}, {
					xtype : 'textfield',
					name : 'vendorNumber',
					reference : 'txtVendorNumber',
					flex : 1,
					listeners : {
						change : 'onVendorNumberChange',
						specialkey : 'onVendorNumberEnterClick'
					}
				}, {
					xtype : 'button',
					width : 25,
					iconCls : 'magnifier-icon',
					listeners : {
						click : 'onFindVendorBtnClick'
					}
				}]

			}]
		}, {
			columnWidth : .3,
			xtype : 'container',
			layout : {
				type : 'anchor',
				// align:'stretch',
				pack : 'start'
			},
			margin : '0 0 0 20',
			defaults : {
				labelWidth : 150,
				maxWidth : 300,
				anchor : '100%'
			},
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Description',
				cls : 'displayfieldCls',
				labelWidth : 90,
				reference : 'descriptionDisplayField',
				name : 'description'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Priority',
				name : 'priority',
				minValue : 0,
				maxLength : 2,
				decimalPrecision : 0,
				allowDecimals : false
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				forceSelection : true,
				fieldLabel : 'Inactive Reason',
				listConfig : {
					minWidth : 150
				},
				bind : {
					store : '{inactiveReasonComboList}'
				},
				disabled : true,
				valueField : 'inactiveReasonValue',
				displayField : 'inactiveReasonDescription',
				queryMode : 'local',

				reference : 'cmbInActiveReason',
				name : 'inActiveReason'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Calculate By',
				bind : {
					store : '{calculateByCmoboList}'
				},
				valueField : 'calculateByValue',
				displayField : 'calculateByDescription',
				queryMode : 'local',
				forceSelection : true,
				allowBlank : false,
				reference : 'calculateByField',
				name : 'calculateBy'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Net Check Minimum',
				maxLength : 9,
				decimalPrecision : 2,
				maxWidth : 260,
				/* allowBlank : false, */
				reference : 'nfNetCheckMinimum',
				name : 'netCheckMinimum'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap YTD Amount',
				maxLength : 9,
				decimalPrecision : 2,
				maxWidth : 260,
				reference : 'capYtdAmount',
				/* allowBlank : false, */
				name : 'capYtdAmount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Check Amount',
				maxLength : 9,
				decimalPrecision : 2,
				maxWidth : 260,
				reference : 'capCheckAmount',
				/* allowBlank : false, */
				name : 'capCheckAmount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Employer Match Percent',
				decimalPrecision : 4,
				maxWidth : 260,
				name : 'employerMatchPercent'
			}, /*
				 * { xtype : 'textfield', fieldLabel : 'Bank Route', maxLength : 9, reference : 'txtBankRoute', name : 'bankRoute' },
				 */{
				xtype : 'displayfield',
				fieldLabel : 'Vendor Name',
				reference : 'txtVendorName',
				name : 'vendorName'
			}]
		}, {
			columnWidth : .4,
			xtype : 'container',
			layout : {
				type : 'anchor',
				// align:'stretch',
				pack : 'start'
			},
			margin : '0 0 0 20',
			defaults : {
				labelWidth : 180,
				maxWidth : 260,
				anchor : '100%'
			},
			items : [{
				xtype : 'displayfield',
				cls : 'displayfieldCls',
				hidden : true,
				reference : 'dsfBillingDeduction',
				fieldLabel : 'Billing Deduction'
			}, {
				xtype : 'hiddenfield',
				reference : 'hiddenBilling',
				name : 'isBillableDeduction'
			}, {
				xtype : 'displayfield',
				cls : 'displayfieldCls',
				reference : 'dsfEmpty',
				fieldLabel : ''
			}, {
				xtype : 'displayfield',
				cls : 'displayfieldCls',
				fieldLabel : ''
			}, {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				fieldLabel : 'Reduce Pensionable Wages',
				name : 'isReducePensionableWages'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Amount/Percentage',
				decimalPrecision : 6,
				reference : 'calculateRateField',
				name : 'calculateRate'
			}, {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				fieldLabel : 'Zero Net Check',
				reference : 'cbZeroNetCheck',
				name : 'zeroNet'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap YTD Catch-up Amount',
				decimalPrecision : 2,
				reference : 'capYtdCatchupAmount',
				name : 'capYtdCatchupAmount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Work Period Amount',
				decimalPrecision : 2,
				reference : 'capWorkPeriodAmount',
				/* allowBlank : false, */
				name : 'capWorkPeriodAmount'
			}, {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				fieldLabel : 'Exclude Vac Pay',
				name : 'isExcludeVacationPay'
			}, {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				fieldLabel : 'Exclude Hol Pay',
				name : 'isExcludeHolidayPay'
			}, {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				fieldLabel : 'Calc on Presumed Salary',
				name : 'isCalcOnPresumedSalary',
				reference : 'isCalcOnPresumedSalary'
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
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
	}

	]
});