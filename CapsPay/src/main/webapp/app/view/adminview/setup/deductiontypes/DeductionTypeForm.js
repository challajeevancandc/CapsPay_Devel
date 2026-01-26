/**
 * Admin's setup - Deduction Type form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-deductiontypeform',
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
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Deduction Type Id',
		hidden : true,
		name : 'deductionTypeId',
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
		xtype : 'container',
		layout : 'column',
		items : [{
			columnWidth : 0.5,
			xtype : 'container',
			layout : 'vbox',
			defaults : {
				labelWidth : 130,
				width : '100%'
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Deduction Type',
				maxWidth : 300,
				maxLength : 20,
				name : 'deductionType'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Short Description',
				maxWidth : 250,
				maxLength : 16,
				name : 'shortDescription'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Description',
				maxWidth : 500,
				maxLength : 50,
				name : 'description'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Deduction Class',
				maxWidth : 300,
				bind : {
					store : '{deductionClassList}'
				},
				valueField : 'deductionClassId',
				displayField : 'description',
				queryMode : 'local',
				allowBlank : false,
				forceSelection : true,
				reference : 'deductionClassCmb',
				name : 'deductionClassId',
                listeners : {
                    change : 'onDeductionClassComboSelect'
                }
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Calc Rate',
				maxWidth : 250,
				maxLength : 16,
				maxValue : 99999999,
				decimalPrecision : 6,
				minValue : 0,
				name : 'calculateRate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Calc On',
				maxWidth : 300,
				bind : {
					store : '{calculateOnList}'
				},
				valueField : 'calculateOnValue',
				displayField : 'calculateOnDescription',
				queryMode : 'local',
				name : 'calculateOn'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Calc By',
				maxWidth : 400,
				bind : {
					store : '{calculateByList}'
				},
				allowBlank : false,
				forceSelection : true,
				valueField : 'calculateByValue',
				displayField : 'calculateByDescription',
				queryMode : 'local',
				name : 'calculateBy'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Payable Account',
				maxWidth : 500,
				bind : {
					store : '{revenueGlAccountList}'
				},
				valueField : 'glAccount',
				displayField : 'glAccountName',
				queryMode : 'local',
				name : 'payableAccount'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'GL Debit Account',
				maxWidth : 500,
				bind : {
					store : '{revenueGlDebitAccountList}'
				},
				valueField : 'glAccount',
				displayField : 'glAccountName',
				queryMode : 'local',
				name : 'glDebitAccount'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'GL Credit Account',
				maxWidth : 500,
				bind : {
					store : '{revenueGlCreditAccountList}'
				},
				valueField : 'glAccount',
				displayField : 'glAccountName',
				queryMode : 'local',
				name : 'glCreditAccount'
			}]
		}, {
			columnWidth : 0.5,
			xtype : 'container',
			layout : 'vbox',
			defaults : {
				labelWidth : 145,
				maxLength : 16,
				maxValue : 99999999,
				decimalPrecision : 2,
				minValue : 0,
				width : '100%'
			},
			items : [{
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Work Period Amt',
				maxWidth : 300,
				name : 'capWorkPeriodAmount',
                reference : 'capWorkPeriodAmount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Check Amt',
				maxWidth : 300,
				name : 'capCheckAmount',
                reference : 'capCheckAmount'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Month Amt',
				maxWidth : 300,
				name : 'capMonthAmount',
				reference : 'capMonthAmount',
				listeners: {
				focus: 'onFocus',
				}
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap YTD Amt',
				maxWidth : 300,
				name : 'capYtdAmount',
				reference : 'capYtdAmount',
				listeners: {
				focus: 'onFocus',
				}
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Lifetime Amt',
				maxWidth : 300,
				name : 'capLifeTimeAmount',
                reference : 'capLifeTimeAmount'
			},
			// {
			// xtype:'tbspacer',
			// height:20
			// },
			{
				xtype : 'container',
				margin : '0 0 5 0',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 145,
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Union Deduction',
					width : '50%',
					maxWidth : 170,
					reference : 'cbIsUnionDeduction',
					name : 'isUnionDeduction',
					listeners : {
						change : 'onUnionDeductionChecked'
					}
				}, {
					xtype : 'checkbox',
					fieldLabel : 'DGA Employee Pension',
					width : '50%',
					maxWidth : 185,
					margin : '0 0 0 10',
					labelWidth : 150,
					name : 'isDgaEmployeePension'
				}, {
                    xtype : 'checkbox',
                    fieldLabel : 'Agent Fee',
                    labelWidth : 60,
                    name : 'isAgentFee'
                }, {
                    xtype: 'checkbox',
                    fieldLabel: 'Active',
                    checked: true,
                    width: 100,
                    labelWidth: 40,
                    margin: '0 0 0 30',
                    uncheckedValue: 0,
                    name: 'isActive',
                    reference: 'isActive'
                }]
			}, {
				xtype : 'container',
				margin : '0 0 5 0',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 145,
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Billable Deduction',
					width : '50%',
					maxWidth : 170,
					name : 'isBillableDeduction'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Allow for Batch',
					width : '50%',
					margin : '0 0 0 10',
					maxWidth : 185,
					labelWidth : 150,
					bind : {
						disabled : '{cbIsUnionDeduction.checked}'
					},
					reference : 'cbIsAllowForBatch',
					name : 'isAllowForBatch'
				},{
                    xtype : 'checkbox',
                    fieldLabel : '401K',
                    labelWidth : 60,
                    name : 'is401kDeduction'
                }]
			}, {
				xtype : 'container',
				margin : '0 0 5 0',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 145,
					inputValue : 1,
					uncheckedValue : 0
				},
				items : [{
					xtype : 'checkbox',
					fieldLabel : 'Allow for TC',
					width : '50%',
					maxWidth : 170,
					bind : {
						disabled : '{cbIsUnionDeduction.checked}'
					},
					reference : 'cbIsAllowForTc',
					name : 'isAllowForTc'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Send to AP',
					width : '50%',
					margin : '0 0 0 10',
					maxWidth : 185,
					labelWidth : 150,
					checked : true,
					reference : 'cbIsSendtoAP',
					name : 'isSendToAP'
					
					},{
                    xtype : 'checkbox',
                    fieldLabel : 'AICP 401K',
                    labelWidth : 60,
                    name : 'isAicp401k'
				}]
			},
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'W2 Code',
				maxWidth : 300,
				bind : {
					store : '{prDeductionTypeComboList}'
				},
				valueField : 'w2Code',
				displayField : 'w2Code',
				queryMode : 'local',
				allowBlank : true,
				reference : 'deductionTypeClassCmb',
				name : 'w2Code'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [{
					xtype : 'displayfield',
					labelWidth : 145,
					fieldLabel : 'Last updated By'
				}, {
					xtype : 'displayfield',
					name : 'userId'
				}, {
					xtype : 'displayfield',
					labelSeparator : '',
					margin : '0 0 0 5',
					labelWidth : 15,
					fieldLabel : ' @ '
				}, {
					xtype : 'displayfield',
					margin : '0 0 0 10',
					name : 'updateDatetime'
				}]
			}]
		}]
	}]
});