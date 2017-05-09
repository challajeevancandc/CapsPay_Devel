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