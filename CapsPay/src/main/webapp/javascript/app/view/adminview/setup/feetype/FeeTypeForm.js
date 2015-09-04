/**
 * Admin's setup - FeeType form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.feetype.FeeTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-feetypeform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdFee Type',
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
			columnWidth : 0.4,
			xtype : 'container',
			layout : 'vbox',
			defaults : {
				labelWidth : 170,
				width : '100%'
			},
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'Fee Type',
				maxWidth : 300,
				maxLength : 20,
				allowBlank : false,
				name : 'feeType'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Description',
				maxWidth : 500,
				maxLength : 40,
				allowBlank : false,
				name : 'description'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Contract',
				maxWidth : 300,
				bind : {
					store : '{contractList}'
				},
				listConfig : {
					minWidth : 350
				},
				valueField : 'id',
				displayField : 'contractName',
				queryMode : 'local',
				forceSelection : true,
				name : 'idContract'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Acct Code',
				maxWidth : 300,
				bind : {
					store : '{revenueGlAccountList}'
				},
				listConfig : {
					minWidth : 350
				},
				valueField : 'glAcct',
				displayField : 'glAcctName',
				queryMode : 'local',
				forceSelection : true,
				name : 'acctCode'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Rate',
				maxWidth : 300,
				maxLength : 16,
				maxValue : 99999999,
				decimalPrecision : 4,
				minValue : 0,
				name : 'rate'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Only For Union',
				maxWidth : 300,
				bind : {
					store : '{onlyForUnionList}'
				},
				valueField : 'unionId',
				displayField : 'unionId',
				queryMode : 'local',
				forceSelection : true,
				name : 'onlyForUnion'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Rate Type',
				maxWidth : 300,
				bind : {
					store : '{rateTypeList}'
				},
				allowBlank : false,
				forceSelection : true,
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				name : 'rateType'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Overhead Type',
				maxWidth : 500,
				bind : {
					store : '{overheadTypeList}'
				},
				valueField : 'overheadType',
				displayField : 'overheadTypeDesc',
				queryMode : 'local',
				allowBlank : false,
				forceSelection : true,
				name : 'overheadType'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'CostCode Overhead Type',
				maxWidth : 500,
				bind : {
					store : '{overheadTypeList}'
				},
				valueField : 'overheadType',
				displayField : 'overheadTypeDesc',
				queryMode : 'local',
				allowBlank : false,
				forceSelection : true,
				name : 'overheadTypeCc'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'UploadFiles Overhead Type',
				maxWidth : 500,
				bind : {
					store : '{overheadTypeList}'
				},
				valueField : 'overheadType',
				displayField : 'overheadTypeDesc',
				queryMode : 'local',
				allowBlank : false,
				forceSelection : true,
				name : 'overheadTypeUf'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Status',
				maxWidth : 300,
				bind : {
					store : '{statusList}'
				},
				valueField : 'id',
				displayField : 'value',
				value : 'A',
				queryMode : 'local',
				allowBlank : false,
				forceSelection : true,
				name : 'status'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Employee Type',
				maxWidth : 300,
				bind : {
					store : '{employeeTypeList}'
				},
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
				name : 'employeeType'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Based on WComp Type',
				inputValue : 1,
				uncheckedValue : 0,
				reference : 'cbBasedOnWcomp',
				name : 'isBasedOnWc'
			} ]
		}, {
			columnWidth : 0.6,
			xtype : 'panel',
			layout : 'vbox',
			border : false,
			bodyPadding : '0 0 0 20',
			items : [ {
				xtype : 'container',
				margin : '0 0 5 0',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 160,
					maxWidth : 200,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Calc on taxable gross',
					name : 'isCalcTaxableGross'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Calc on non-tax gross',
					name : 'isCalcNonTaxGross'
				} ]
			}, {
				xtype : 'container',
				margin : '0 0 5 0',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 160,
					maxWidth : 200,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Calc on taxable expenses',
					name : 'isCalcTaxableExpenses'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Calc on non-tax Expenses',
					name : 'isCalcNonTaxExpenses'
				} ]
			}, {
				xtype : 'container',
				margin : '0 0 5 0',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 160,
					maxWidth : 200,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Calc on WComp',
					name : 'isCalcWc'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Calc on Inv Total',
					name : ''
				} ]
			}, {
				xtype : 'container',
				margin : '0 0 5 0',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 160,
					maxWidth : 200,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Calc on Taxes',
					name : 'isCalcTaxes'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Calc on Fringes',
					name : ''
				} ]
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Allow for Batch',
				maxWidth : 200,
				labelWidth : 160,
				inputValue : 1,
				width : '50%',
				uncheckedValue : 0,
				name : 'isAllowForBatch'
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 150,
					maxWidth : 130,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
					
				},
				fieldLabel : 'Not Before Client Payroll',
				labelWidth : 160,
				labelStyle:'vertical-align:bottom',
				items : [
				{
					xtype : 'numberfield',
					fieldLabel : 'Payroll Weeks',
					allowDecimals : false,
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					labelAlign : 'top',
					labelSeparator : '',
					maxLength : 4,
					name : 'notBeforeClientPayrollWeeks'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Total Payroll Gross',
					decimalPrecision : 2,
					margin : '0 0 0 10',
					labelAlign : 'top',
					maxLength : 16,
					maxValue : 9999999,
					labelSeparator : '',
					name : 'notBeforeClientTotalGross'
				}, {
					xtype : 'datefield',
					maxWidth : 120,
					format : Helper.getDefaultDateFormat(),
					margin : '0 0 0 10',
					fieldLabel : 'Not Before Pay Date',
					labelAlign : 'top',
					labelSeparator : '',
					name : 'notBeforePayDateCol'
				}

				]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 160,
					maxWidth : 160,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				items : [ {
					xtype : 'displayfield',
					maxWidth : 170,
					fieldLabel : '',
					style : 'visibility:hidden'
				}, {
					xtype : 'displayfield',
					maxWidth : 130,
					labelSeparator : '',
					fieldLabel : 'Min'
				}, {
					xtype : 'displayfield',
					maxWidth : 130,
					margin : '0 0 0 10',
					labelSeparator : '',
					fieldLabel : 'Cap'
				} ]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					maxWidth : 130,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				fieldLabel : 'Person Invoice Amt',
				labelWidth : 160,
				items : [ {
					xtype : 'customnumberfield',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : 'minPersonInvoiceAmt'
				}, {
					xtype : 'customnumberfield',
					margin : '0 0 0 10',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : 'capPersonInvoiceAmt'
				} ]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					maxWidth : 130,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				fieldLabel : 'Person Day Invoice Amt',
				labelWidth : 160,
				style : {
					verticalAlign : 'bottom'
				},
				items : [ {
					xtype : 'customnumberfield',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : 'minPersonDayInvoiceAmt'
				}, {
					xtype : 'customnumberfield',
					margin : '0 0 0 10',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : 'capPersonDayInvoiceAmt'
				} ]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					maxWidth : 130,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				fieldLabel : 'Person Period Invoice Amt',
				labelWidth : 160,
				items : [ {
					xtype : 'customnumberfield',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : 'minPersonPeriodInvoiceAmt'
				}, {
					xtype : 'customnumberfield',
					margin : '0 0 0 10',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : 'capPersonPeriodInvoiceAmt'
				} ]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					maxWidth : 130,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				fieldLabel : 'Total Person YTD Amt',
				labelWidth : 160,
				items : [ {
					xtype : 'customnumberfield',
					style : 'visibility:hidden;',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : ''
				}, {
					xtype : 'customnumberfield',
					margin : '0 0 0 10',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : ''
				} ]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					maxWidth : 130,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0
				},
				fieldLabel : 'Total Invoice Amt',
				labelWidth : 160,
				items : [ {
					xtype : 'customnumberfield',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : 'minInvoiceAmt'
				}, {
					xtype : 'customnumberfield',
					margin : '0 0 0 10',
					decimalPrecision : 2,
					maxLength : 16,
					maxValue : 9999999,
					name : 'capTotalInvoiceAmt'
				} ]
			} ]
		}

		]
	},

	{
		xtype : 'tbspacer',
		height : 5,
		anchor : '100%'
	},
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		defaults : {
			maxWidth : 120,
			width : '35%'
		},
		bind : {
			hidden : '{!cbBasedOnWcomp.checked}'
		},
		fieldLabel : 'WComp Type',
		labelWidth : 170,
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			reference : 'cmbWCompType1',
			name : 'wcompType1'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			margin : '0 0 0 10',
			name : 'wcompType2'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			margin : '0 0 0 10',
			name : 'wcompType3'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			margin : '0 0 0 10',
			name : 'wcompType4'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			margin : '0 0 0 10',
			name : 'wcompType5'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			margin : '0 0 0 10',
			name : 'wcompType6'
		}]
	},
	{
		xtype : 'checkbox',
		inputValue : 1,
		uncheckedValue : 0,
		fieldLabel : 'Exclude?',
		labelWidth : 170,
		bind : {
			hidden : '{!cbBasedOnWcomp.checked}'
		},
		name : 'exclude'
	},
	{
		xtype : 'displayfield',
		anchor : '100%',
		height:8,
		visible : false,
		bind : {
			hidden : '{cbBasedOnWcomp.checked}'
		},
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 170,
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