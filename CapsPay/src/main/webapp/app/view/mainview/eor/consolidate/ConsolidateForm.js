/**
 * Main -> EOR - consolidate form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.ConsolidateForm', {
	extend : 'Ext.form.Panel',
	// extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'main-eor-consolidateForm',
	autoScroll : true,
	bodyPadding : 10,

	layout : {
		type : 'hbox'
	},
	defaults : {
		margin : '0 0 0 10',
		labelSeparator : ''
	},
	items : [{
		xtype : 'checkbox',
		fieldLabel : 'One Invoice per batch',
		width : '25%',
		maxWidth : 160,
		labelWidth : 125,
		inputValue : 1,
		uncheckedValue : 0,
		reference : 'cbOneInvoicePerBatch',
		name : 'oneInvoicePerBatch'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Invoice Date',
		allowBlank : false,
		reference : 'invoiceDate',
		width : '25%',
		maxWidth : 210,
		format : Helper.getDefaultDateFormat(),// 'm/d/Y',
		value : new Date(),
		reference : 'invoiceDate',
		name : 'invoiceDate'
	}, {
		xtype : 'button',
		text : 'Generate Invoice',
		disabled : true,
		reference : 'btnGenerateInvoice',
		hidden : Permission.isUserAuthorized("Consolidate", null),
		handler : 'onGenerateInvoiceBtnClick'
	}]

});