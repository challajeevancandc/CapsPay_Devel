/**
 * Eor - TaxPayment form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.taxpayments.TaxPaymentForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'eor-taxpaymentform',
	autoScroll : true,
	bodyPadding : 10,

	layout : {
		type : 'vbox'
	},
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
		fieldLabel : 'IdTax Type',
		name : 'id'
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
		name : 'taxtType'
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Description',
		width : '100%',
		name : 'description'
	}, {
		xtype : 'displayfield',
		fieldLabel : 'Mastertax Code',
		width : '100%',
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
			value : new Date(),
			maxWidth : 250,
			width : '40%',
			allowBlank : false,
			disabled : true,
			reference : 'rfSettlementDate',
			maxLength : 9
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Pmt Year/Month',
			name : 'pmtYearMonth',
			margin : '0 0 0 20',
			maxWidth : 300,
			width : '30%',
			labelWidth : 100
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Tax Year/Month',
			name : 'taxYearMonth',
			margin : '0 0 0 10',
			maxWidth : 300,
			width : '30%',
			labelWidth : 100
		} ]
	}, {
		xtype : 'datefield',
		fieldLabel : 'Liability Date',
		maxWidth : 250,
		width : '100%',
		format : Helper.getDefaultDateFormat(),
		value : new Date(),
		allowBlank : false,
		disabled : true,
		reference : 'rfLiabilityDate',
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
			listConfig : {
				minWidth : 250
			},
			maxWidth : 250,
			width : '50%',
			fieldLabel : 'Check Type',
			name : 'checkType',
			allowBlank : false,
			disabled : true,
			reference : 'rfCheckType',
			forceSelection : true,
			listeners : {
				change : 'cmbCheckTypeSelect'
			}
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Sent to GL',
			name : 'isSentToGl',
			labelWidth : 80,
			maxWidth : 300,
			width : '50%',
			disabled : true,
			reference : 'rfIsSentToGl',
			margin : '0 0 0 20'
		} ]
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Check Number',
		maxWidth : 250,
		width : '100%',
		maxLength : 10,
		allowBlank : false,
		disabled : true,
		reference : 'rfCheckNumber',
		name : 'checkNumber'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		valueField : 'id',
		displayField : 'value',
		queryMode : 'local',
		/*
		 * bind : { store : '{checkTypeList}' },
		 */
		listConfig : {
			minWidth : 300
		},
		maxWidth : 600,
		width : '100%',
		fieldLabel : 'Bank',
		name : 'bank',
		allowBlank : false,
		disabled : true,
		reference : 'rfBank',
		forceSelection : true
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Amount',
		decimalPrecision : 2,
		minValue : 0,
		maxWidth : 250,
		width : '100%',
		readOnly : true,
		maxLength : 10,
		disabled : true,
		reference : 'rfAmount',
		name : 'amount'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Payment Comment',
		maxWidth : 600,
		width : '100%',
		maxLength : 10,
		disabled : true,
		reference : 'rfPaymentComment',
		name : 'paymentComment'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defualts : {
			labelSeparator : '',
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