/**
 * Main -> EOR - PreInvoice/audit form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.preinvoiceaudit.PreInvoiceAuditForm', {
	extend : 'Ext.form.Panel',
	xtype : 'main-eor-preinvoiceauditform',
	autoScroll : true,
	bodyPadding : 10,

	layout : {
		type : 'hbox'
	},
	defaults : {
		margin : '0 0 0 10'
	},
	items : [ {
		xtype : 'datefield',
		fieldLabel : 'Invoice Date',
		allowBlank : false,
		width : '25%',
		maxWidth : 210,
		maxLength : 10,
		format : Helper.getDefaultDateFormat(),// 'm/d/Y',
		value : new Date(),
		reference : 'invoiceDate',
		forceSelection : true,
		name : 'invoiceDate',
		listeners : {
				       blur : function(field) {
				       field.setValue(new Date());
				       }
				    } 

	}, {
		xtype : 'button',
		text : 'Show Errors/Warnings',
		disabled : true,
		reference : 'btnShowErrorWarnings',
		handler : 'onShowErrorWarningsBtnClick'
	} ]

});