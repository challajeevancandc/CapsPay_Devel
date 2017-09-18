/**
 * Admin's rules - Sick Time Accrual Rules form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-sicktimeaccrualrulesform',
	bodyPadding : '5 0 5 10',
	isDuplicateBtn : true,
	autoScroll : true,

	layout : {
		type : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'hiddenfield',
		fieldLabel : 'SickTimeAccrualRule Id',
		hidden : true,
		name : 'sickTimeAccrualRuleId',
		anchor : '70%'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'container',
		layout : 'column',
		items : [{
			columnWidth : 0.50,
			xtype : 'container',
			maxWidth : 510,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Rule Name',
				labelWidth : 130,
				allowBlank : false,
				maxLength : 45,
				reference : 'ruleNameCmb',
				name : 'ruleName'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'State',
				labelWidth : 130,
				maxWidth : 250,
				name : 'state',
				bind : {
					store : '{stateList}'
				},
				listConfig : {
					minWidth : 50
				},
				valueField : 'state',
				displayField : 'state',
				queryMode : 'local'
			}]
		}, {
			columnWidth : 0.25,
			xtype : 'container',
			maxWidth : 250,
			margin : '0 0 0 10',
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Active',
				inputValue : 1,
				uncheckedValue : 0,
				width : 100,
				name : 'isActive'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'City',
				maxWidth : 300,
				maxLength : 60,
				name : 'city'
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'column',
		items : [{
			columnWidth : 0.25,
			xtype : 'container',
			maxWidth : 250,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			items : [{
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				labelWidth : 130,
				allowBlank : false,
				maxWidth : 250,
				format : Helper.getDefaultDateFormat(),
				name : 'effectiveDate'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Min Work Hours',
				minValue : 0, // prevents negative numbers
				// Remove spinner buttons, and arrow key and mouse wheel listeners
				decimalPrecision : 0,
				labelWidth : 130,
				maxWidth : 250,
				maxLength : 4,
				name : 'employeeMinimumWorkHours'
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Min Employee Count',
				minValue : 0,
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				allowDecimals : false,
				labelWidth : 130,
				maxWidth : 250,
				maxLength : 4,
				name : 'minimumEmployeeCount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Accrual Rate',
				minValue : 0,
				decimalPrecision : 2,
				labelWidth : 130,
				maxWidth : 250,
				maxLength : 4,
				name : 'accrualRate'
			}, /*{
				columnWidth : 0.25,
				xtype : 'container',
				labelWidth : 130,
				layout : {
					type : 'hbox',
					align : 'stretch'
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Balance Carry Over',
					inputValue : 1,
					uncheckedValue : 0,
					labelWidth : 130,
					reference : 'isBalanceCarryOver',
					name : 'isBalanceCarryOver'
				}, {
					xtype : 'customnumberfield',
					maxWidth : 200,
					width : '38%',
					minValue : 0,
					maxLength : 4,
					decimalPrecision : 0,
					margin : '0 0 0 30',
					name : 'balanceCarryOverCap',
					reference : 'balanceCarryOverCapField',
					bind : {
						disabled : '{!isBalanceCarryOver.checked}'
					}
				}]
			},*/ {
				xtype : 'checkbox',
				fieldLabel : 'Balance Carry Over',
				inputValue : 1,
				uncheckedValue : 0,
				labelWidth : 130,
				maxWidth : 250,
				reference : 'isBalanceCarryOver',
				name : 'isBalanceCarryOver'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Carry On Rehire',
				inputValue : 1,
				uncheckedValue : 0,
				labelWidth : 130,
				maxWidth : 250,
				name : 'isCarryOnRehire'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Display Available Balance on Check Stub',
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 250,
				labelWidth : 130,
				name : 'isShowOnCheckStub'
			}]
		}, {
			columnWidth : 0.25,
			xtype : 'container',
			maxWidth : 250,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			margin : '0 0 0 10',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelStyle : 'visibility : hidden ;'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Min Work Days',
				minValue : 0,
				decimalPrecision : 0,
				labelWidth : 130,
				maxLength : 4,
				maxWidth : 250,
				name : 'employeeMinimumWorkDays'
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Max Employee Count',
				minValue : 0,
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				allowDecimals : false,
				maxWidth : 250,
				labelWidth : 130,
				maxLength : 4,
				name : 'maximumEmployeeCount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Min Accrual Hours',
				minValue : 0,
				decimalPrecision : 0,
				maxWidth : 250,
				labelWidth : 130,
				maxLength : 4,
				name : 'accrualMinimumHours'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Balance Carry Over Cap',
				minValue : 0,
				decimalPrecision : 0,
				maxWidth : 250,
				labelWidth : 130,
				maxLength : 4,
				name : 'balanceCarryOverCap',
				reference : 'balanceCarryOverCapField',
				bind : {
					disabled : '{!isBalanceCarryOver.checked}'
				}
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Rehired Days',
				minValue : 0,
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				allowDecimals : false,
				maxWidth : 250,
				labelWidth : 130,
				maxLength : 4,
				name : 'rehiredDays'
			}]
		}, {
			columnWidth : 0.25,
			xtype : 'container',
			maxWidth : 250,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			margin : '0 0 0 10',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				labelStyle : 'visibility : hidden ;'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Min Weekly Work Hours',
				minValue : 0,
				decimalPrecision : 0,
				maxWidth : 250,
				labelWidth : 150,
				maxLength : 4,
				name : 'employeeMinimumWeeklyWorkHours'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Wait Period',
				minValue : 0,
				decimalPrecision : 0,
				maxWidth : 250,
				labelWidth : 150,
				maxLength : 4,
				name : 'waitPeriodDays'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Max Accrual Per Year',
				minValue : 0,
				decimalPrecision : 0,
				maxWidth : 250,
				labelWidth : 150,
				maxLength : 4,
				name : 'maximumAccrualPerYear'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Available Balance Cap',
				minValue : 0,
				decimalPrecision : 0,
				maxWidth : 250,
				labelWidth : 150,
				maxLength : 4,
				name : 'availableBalanceCap'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Payout',
				inputValue : 1,
				uncheckedValue : 0,
				// width : '35%',
				maxWidth : 250,
				labelWidth : 150,
				name : 'isPayout'
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '0 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 130,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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