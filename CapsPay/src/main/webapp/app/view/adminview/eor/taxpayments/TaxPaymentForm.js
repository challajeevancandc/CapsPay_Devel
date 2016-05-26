/**
 * Eor - TaxPayment form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentForm', {
	extend : 'Ext.form.Panel',
	requires : [ 'Ext.form.Panel', 'Ext.button.Button',
	 			'CapsPay.view.common.CustomTextField',
				'Ext.grid.plugin.RowEditing' ],
	xtype : 'eor-taxpaymentform',
	autoScroll : true,
	bodyPadding : '5 10 5 10',

	layout : {
		type : 'vbox'
	},
	dockedItems : [ {
		xtype : 'toolbar',
		dock : 'top',
		enableOverflow : true,
		defaults : {
			xtype : 'button'
		},
		items : [ {
			text : 'Clear',
			handler : 'onClearBtnClick',
			reference : 'tbClearBtn'
		}, {
			text : 'Save',
			handler : 'onSaveValidateForm',
			iconCls : 'save-icon',
			reference : 'tbSaveBtn'
		}, {
			text : 'Refresh List',
			iconCls : 'refresh-icon',
			handler : 'onRefreshBtnClick',
			reference : 'refreshBtn'
		}, {
			xtype : 'tbseparator',
			reference : 'refreshBtnSep'
		}, {
			text : 'Clear Filter',
			iconCls : 'clearFilter-icon',
			handler : 'onClearFilterBtnClick',
			reference : 'clearFilterBtn'
		} ]
	} ],
	defaults : {
		labelWidth : 130,
		maxWidth : 800
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/*
	 * hidden field is used to save the form details
	 */
	{
		xtype : 'textfield',
		hidden : true,
		fieldLabel : 'IdTax Payment',
		name : 'taxPaymentId'
	},{
		xtype : 'textfield',
		hidden : true,
		fieldLabel : 'IdTax Type',
		name : 'taxTypeId'
	}, {
		xtype : 'textfield',
		hidden : true,
		fieldLabel : 'UpdateCount',
		name : 'updateCount'
	},
	/* end of hidden field */
	{
		xtype : 'displayfield',
		fieldLabel : 'Tax Type',
		width : '100%',
		reference : 'dspTaxType',
		name : 'taxType'
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Description',
		width : '100%',
		reference : 'dspTaxTypeDescription',
		name : 'description'
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Mastertax Code',
		width : '100%',
		reference : 'dspMasterTaxCode',
		name : 'masterTaxCode'
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		width : '100%',
		defaults : {
			labelWidth : 130
		},
		items : [ {
			xtype : 'datefield',
			fieldLabel : 'Settlement Date',
			name : 'settlementDate',
			format : Helper.getDefaultDateFormat(),
			maxWidth : 240,
			width : '40%',
			allowBlank : false,
			disabled : true,
			reference : 'dtSettlementDate'
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Pmt Year/Month',
			name : 'fromPayYearMonth',
			reference : 'dspPaymentYearMonth',
			value : '',
			margin : '0 0 0 20',
			maxWidth : 300,
			width : '30%',
			labelWidth : 100
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Tax Year/Month',
			name : 'toPayYearMonth',
			reference : 'dspTaxYearMonth',
			margin : '0 0 0 10',
			maxWidth : 300,
			width : '30%',
			labelWidth : 100
		} ]
	}, {
		xtype : 'datefield',
		fieldLabel : 'Liability Date',
		maxWidth : 240,
		width : '100%',
		format : Helper.getDefaultDateFormat(),
		allowBlank : false,
		disabled : true,
		reference : 'dtLiabilityDate',
		name : 'liabilityDate'
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			align : 'stretch',
			pack : 'start'
		},
		width : '100%',
		defaults : {
			xtype : 'customtextfield',
			labelWidth : 130
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'type',
			displayField : 'name',
			queryMode : 'local',
			bind : {
				store : '{checkTypeList}'
			},
			maxWidth : 240,
			width : '50%',
			fieldLabel : 'Check Type',
			name : 'checkType',
			allowBlank : false,
			disabled : true,
			reference : 'cmbCheckType',
			forceSelection : true,
			listeners : {
				change : 'cmbCheckTypeSelect'
			}
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Sent to GL',
			name : 'sentToGl',
			labelWidth : 80,
			maxWidth : 300,
			width : '50%',
			disabled : true,
			reference : 'cbIsSentToGl',
			margin : '0 0 0 20'
		} ]
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Check Number',
		maxWidth : 240,
		width : '100%',
		maxLength : 10,
//		allowBlank : false,
		disabled : true,
		reference : 'txtCheckNumber',
		name : 'checkNumber'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		valueField : 'bankAccountId',
		displayField : 'bankName',
		queryMode : 'local',
		bind : {
			store : '{bankAccountComboList}' 
		},
		listConfig : {
			minWidth : 300
		},
		maxWidth : 600,
		width : '100%',
		fieldLabel : 'Bank',
		name : 'bankId',
//		allowBlank : false,
		disabled : true,
		reference : 'cmbBank',
		forceSelection : true
	}, {
		xtype : 'customnegitivenumberfield',
		fieldLabel : 'Amount',
		decimalPrecision : 2,
		maxWidth : 240,
		width : '100%',
		readOnly : true,
		maxLength : 10,
		disabled : true,
		allowNegative : true,
		reference : 'nfAmount',
		name : 'taxDue'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Payment Comment',
		maxWidth : 600,
		width : '100%',
		maxLength : 10,
		disabled : true,
		reference : 'txtPaymentComment',
		name : 'paymentComment'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defualts : {
			labelSeparator : ''
		},
		items : [ {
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
		} ]
	} ]

});