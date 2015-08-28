/**
 * Admin's setup - Deduction Type form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.deductiontypes.DeductionTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-deductiontypeform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 130,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdDeduction Type',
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
		xtype : 'container',
		layout : 'column',
		items : [ {
			columnWidth : 0.5,
			xtype : 'container',
			layout:'vbox',
			defaults : {
				labelWidth : 130,
				width:'100%'
			},
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Deduction Type',
				maxWidth : 300,
				maxLength : 20,
				allowBlank : false,
				name : 'deductionType'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Short Description',
				maxWidth : 250,
				maxLength : 16,
				allowBlank : false,
				name : 'shortDescription'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Description',
				maxWidth : 500,
				maxLength : 50,
				allowBlank : false,
				name : 'description'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Deduction Class',
				maxWidth : 300,
				bind : {
					store : '{deductionClassList}'
				},
				valueField : 'symmetryTaxId',
				displayField : 'description',
				queryMode : 'local',
				allowBlank : false,
				forceSelection : true,
				name : 'deductionClass'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Calc Rate',
				maxWidth : 250,
				maxLength : 16,
				maxValue : 99999999,
				decimalPrecision : 2,
				minValue : 0,
				name : 'calcRate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Calc On',
				maxWidth : 300,
				bind : {
					store : '{calcOnList}'
				},
				valueField : 'calcOnValue',
				displayField : 'calcOnDescription',
				queryMode : 'local',
				forceSelection : true,
				name : 'calcOn'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Calc By',
				maxWidth : 400,
				bind : {
					store : '{calcByList}'
				},
				allowBlank : false,
				forceSelection : true,
				valueField : 'calcByValue',
				displayField : 'calcByDescription',
				queryMode : 'local',
				name : 'calcBy'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Payable Account',
				maxWidth : 500,
				bind : {
					store : '{revenueGlAccountList}'
				},
				valueField : 'glAcct',
				displayField : 'glAcctName',
				queryMode : 'local',
				forceSelection : true,
				name : 'payableAccount'
			} ]
		}, {
			columnWidth : 0.5,
			xtype : 'container',
			layout:'vbox',
			defaults : {
				labelWidth : 145,
				maxLength : 16,
				maxValue : 99999999,
				decimalPrecision : 2,
				minValue : 0,
				width:'100%'
			},
			items : [ {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Work Period Amt',
				maxWidth : 300,
				name : 'capWorkPeriodAmt'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Check Amt',
				maxWidth : 300,
				name : 'capCheckAmt'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Month Amt',
				maxWidth : 300,
				name : 'capMonthAmt'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap YTD Amt',
				maxWidth : 300,
				name : 'capYtdAmt'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Cap Lifetime Amt',
				maxWidth : 300,
				name : 'capLifetimeAmt'
			},
//			{
//				xtype:'tbspacer',
//				height:20
//			},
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
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Union Deduction',
					width : '50%',
					maxWidth : 170,
					reference : 'cbIsUnionDeduction',
					name : 'isUnionDeduction'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'DGA Employee Pension',
					width : '50%',
					maxWidth : 300,
					margin : '0 0 0 10',
					labelWidth : 150,
					name : 'isDGAEPension'
				} ]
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
				items : [ {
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
					maxWidth : 200,
					labelWidth : 150,
					bind : {
						disabled : '{cbIsUnionDeduction.checked}'
					},
					name : 'isAllowForBatch'
				} ]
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
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Allow for TC',
					width : '50%',
					maxWidth : 170,
					bind : {
						disabled : '{cbIsUnionDeduction.checked}'
					},
					name : 'isAllowForTc'
				} ]
			} ]
		} ]
	}, {
		xtype : 'tbspacer',
		height : 10,
		anchor : '100%'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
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
		} ]
	} ]
});