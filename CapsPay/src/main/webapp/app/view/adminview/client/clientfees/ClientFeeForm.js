/**
 * Client - Client Fee form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFeeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'Ext.form.field.Date', 'Ext.form.field.Checkbox', 'Ext.form.field.Display', 'Ext.form.FieldContainer', 'Ext.form.field.Number', 'Ext.layout.container.HBox', 'Ext.layout.container.Column', 'Ext.container.Container'],
	xtype : 'client-clientfeeform',
	bodyPadding : '5 10 10 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelWidth : 100,
		labelSeparator : ''
	},
	defaults : {
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Client Fee Id',
		hidden : true,
		name : 'clientFeeId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	
	
	 {
		xtype : 'form',
		reference : 'clientfeeEffectiveForm',
		border : false,
		autoHeight : true,
		// layout : 'column', 
		items : [
		/* 1st row */
		{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			items : [{
				xtype : 'datefield',
				labelAlign : 'top',
				fieldLabel : 'Effective Date',
				width : '25%',
				maxWidth : 120,
				format : Helper.getDefaultDateFormat(),
				reference : 'effectiveDate',
				allowBlank : false,
				name : 'effectiveDate'
			}, {
				xtype : 'datefield',
				labelAlign : 'top',
				fieldLabel : 'Expiry Date',
				width : '25%',
				maxWidth : 120,
				format : Helper.getDefaultDateFormat(),
				margin : '0 0 0 10',
				reference : 'expiryDate',
				name : 'expiryDate'
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Blank',
				width : '25%',
				maxWidth : 100,
				labelStyle : 'visibility:hidden'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				labelAlign : 'top',
				fieldLabel : 'Effective-Dated rows',
				width : '25%',
				maxWidth : 120,
				margin : '0 0 0 10',
				valueField : 'effectiveDate',
				displayField : 'effectiveDate',
				reference : 'effectiveDateList',
				queryMode : 'local',
				bind : {
					store : '{clientEfectiveDateComboList}'
				},
				submitValue : false,
				name : 'effectiveDate',
				listeners : {
					select : 'onEffectiveSelectDate'
				}
			}]
		}]
	},
	
	{
		xtype : 'container',
		layout : 'column',
		items : [{
			columnWidth : 0.5,
			maxWidth : 600,
			xtype : 'container',
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Fee Type',
				reference : 'feeTypeCombo',
				bind : {
					store : '{feeTypeComboList}'
				},
				maxWidth : 600,
				width : '90%',
				allowBlank : false,
				forceSelection : true,
				valueField : 'feeTypeId',
				displayField : 'description',
				queryMode : 'local',
				name : 'feeTypeId',
				listeners : {
						change : 'onFeeTypeComboSelect'
					}
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Cost Code',
				maxWidth : 250,
				width : '90%',
				name : 'costCode',
				maxLength : 50
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Default',
				width : '90%',
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isDefault',
				reference : 'defaultCheckBoxField'
			/*
			 * , listeners : { change : 'onDefaultValueChange' }
			 */
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Rate',
				width : '90%',
				maxWidth : 250,
				name : 'rate',
				reference : 'txtRate',
				value : '',
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				allowNegative : false,
				allowDecimals : true,
				decimalSeparator : '.',
				decimalPrecision : 4,
				maxValue : 9999999,
				maxLength : 16
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Default Rate',
				maxWidth : 250,
				name : 'defaultRate',
				renderer : Ext.util.Format.numberRenderer('0.000000')
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Rebate Rate',
				width : '90%',
				maxWidth : 250,
				name : 'rebateRate',
				reference : 'txtRebateRate',
				value : '',
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				allowNegative : false,
				allowDecimals : true,
				decimalSeparator : '.',
				decimalPrecision : 4,
				maxValue : 9999999,
				maxLength : 16
			},  {
				xtype : 'checkbox',
				fieldLabel : 'Tech Fee',
				width : '90%',
				checked : false,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isTechFee',
				reference : 'techFeeFlag',
				listeners : {
						click : 'onTechFeeFlagChecked'
					}
},
				{
				xtype : 'numberfield',
				fieldLabel : 'Tech Fee Rate',
				width : '90%',
				maxWidth : 250,
				name : 'techFeeRate',
				reference : 'txtTechFeeRate',
				value : '',
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				allowNegative : false,
				allowDecimals : true,
				decimalSeparator : '.',
				decimalPrecision : 4,
				maxValue : 9999999,
				maxLength : 16,
				bind:{
				disabled : '{!techFeeFlag.checked}'
			}
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Default Tech Fee Rate',
				maxWidth : 250,
				name : 'defaultTechFeeRate',
				renderer : Ext.util.Format.numberRenderer('0.000000'),
				reference : 'txtTechFeeRate'
			}]
		}, {
			columnWidth : 0.5,
			maxWidth : 550,
			xtype : 'container',
			layout : 'column',
			items : [{
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 20 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					width : 100,
					fieldLabel : 'Payroll Weeks'
				}, {
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Total Payroll Gross'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 20 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Not Before Client Payroll'
				}, {
					xtype : 'numberfield',
					width : 100,
					name : 'notBeforeClientPayrollWeeks',
					reference : 'notBeforeClientPayrollWeeksNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					value : 0,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 4
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'notBeforeClientTotalGross',
					reference : 'notBeforeClientTotalGrossNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 20 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					width : 100,
					fieldLabel : 'Min'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Cap'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 20 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Person Invoice Amt'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'minimumPersonInvoiceAmount',
					reference : 'minPersonInvoiceAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capPersonInvoiceAmount',
					reference : 'capPersonInvoiceAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 20 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Person Day Invoice Amt'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'minimumPersonDayInvoiceAmount',
					reference : 'minPersonDayInvoiceAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capPersonDayInvoiceAmount',
					reference : 'capPersonDayInvoiceAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 20 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Person Period Invoice Amt'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'minimumPersonPeriodInvoiceAmount',
					reference : 'minPersonPeriodInvoiceAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capPersonPeriodInvoiceAmount',
					reference : 'capPersonPeriodInvoiceAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 140 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Total Person YTD Amt'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capPersonYTDAmount',
					reference : 'capTotalPersonYtdAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 20 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Total Invoice Amt'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'minimumInvoiceAmount',
					reference : 'minTotalInvoiceAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capTotalInvoiceAmount',
					reference : 'capTotalInvoiceAmtNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '0 20 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Not Before Pay Date'
				}, {
					xtype : 'datefield',
					width : 100,
					format : Helper.getDefaultDateFormat(),
					name : 'notBeforePayDate',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					reference : 'notBeforePayDateField'
				}]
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
	}]

});