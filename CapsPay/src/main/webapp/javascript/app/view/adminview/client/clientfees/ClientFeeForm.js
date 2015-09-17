/**
 * Client - Client Fee form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFeeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'client-clientfeeform',
	bodyPadding : '5 10 10 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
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
		xtype : 'container',
		layout : 'column',
		items : [ {
			columnWidth : 0.5,
			maxWidth:600,
			xtype : 'container',
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Fee Type',
				reference : 'feeTypeCombo',
//				bind : {
//					store : '{feeTypeComboList}'
//				},
				maxWidth : 600,
				width:'90%',
				allowBlank : false,
				forceSelection : true,
				valueField : 'feeTypeId',
				displayField : 'feeType',
				queryMode : 'local',
				name : 'feeTypeId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Cost Code',
				maxWidth : 250,
				width:'90%',
				name : 'costCode',
				maxLength : 50
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Default',
				width:'90%',
				checked:true,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isDefault'
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Rate',
				width:'90%',
				maxWidth : 250,
				decimalPrecision : 4,
				name : 'rate',
				maxValue : 9999999,
				maxLength : 16
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Default Rate',
				maxWidth : 250,
				name : 'defaultRate'
			} ]

		}, {
			columnWidth : 0.5,
			maxWidth:600,
			xtype : 'container',
			layout : 'column',
			items : [ {
				columnWidth : 0.4,
				xtype : 'container',
				defaults : {
					labelSeparator : '',
					labelWidth:220
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Not Before Client Payroll'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Invoice Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Day Invoice Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Period Invoice Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Total Person YTD Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Total Invoice Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Not Before Pay Date'
				}, ]
			}, {
				columnWidth : 0.3,
				xtype : 'container',
				defaults : {
					labelSeparator : ''
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Payroll Weeks',
				}, {
					xtype : 'displayfield',
					name : 'notBeforeClientPayrollWeeks'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Min',
				}, {
					xtype : 'displayfield',
					name : 'minPersonInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'minPersonDayInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'minPersonPeriodInvoiceAmt'
				}, {
					xtype : 'displayfield'
				}, {
					xtype : 'displayfield',
					name : 'minInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'notBeforePayDate'
				} ]
			}, {
				columnWidth : 0.3,
				xtype : 'container',
				defaults : {
					labelSeparator : '',
					labelWidth:130
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Total Payroll Gross',
				}, {
					xtype : 'displayfield',
					name : 'notBeforeClientTotalGross'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Cap',
				}, {
					xtype : 'displayfield',
					name : 'capPersonInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'capPersonDayInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'capPersonPeriodInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'capTotalInvoiceAmt'
				}, {
					xtype : 'displayfield',
					name : 'capTotalInvoiceAmt'
				} ]
			} ]
		} ]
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