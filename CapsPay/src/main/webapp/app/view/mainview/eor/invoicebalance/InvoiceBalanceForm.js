/**
 * Main's EOR - InvoiceBalance form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicebalance.InvoiceBalanceForm', {
	extend : 'Ext.form.Panel',
	xtype : 'eor-invoicebalanceform',
	bodyPadding : '15 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [{
		xtype : 'customtextfield',
		fieldLabel : 'Invoice Id',
		hidden : true,
		name : 'invoiceId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	}, {
		xtype : 'container',
		layout : 'vbox',
		items : [{
			xtype : 'customnumberfield',
			fieldLabel : 'Invoice Balance',
			labelWidth : 120,
			maxWidth : 250,
			allowBlank : false,
			name : 'invoiceBalance'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Payment on Hold',
			labelWidth : 120,
			maxWidth : 250,
			inputValue : 1,
			uncheckedValue : 0,
			name : 'isPaymentOnHold'
		}, {
			xtype : 'datefield',
			fieldLabel : 'Payment Due Date',
			labelWidth : 120,
			maxWidth : 250,
			format : Helper.getDefaultDateFormat(),
			name : 'paymentDueDate'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Invoice Credit Terms',
			allowBlank : false,
			reference : 'invoiceCreditTerms',
			name : 'creditTerms',
			valueField : 'creditTerms',
			displayField : 'creditTerms',
			queryMode : 'local',
			/*listConfig : {
				minWidth : 500
			},*/
			bind : {
				store : '{clientProjectCreditTermList}'
			},
			labelWidth : 120,
			maxWidth : 300
		}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Create Payment Record in this Amount',
			labelWidth : 210,
			maxWidth : 295,
			labelAlign : 'right',
			anchor : '50%',
			name : 'paymentRecordAmount'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Payment Record Notes',
			labelWidth : 210,
			maxWidth : 400,
			labelAlign : 'right',
			anchor : '70%',
			name : 'paymentRecordNotes'
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 120,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 10,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updatedOn'
		}]
	}]
});