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
		labelSeparator : '',
		margin : '0 0 0 10'
	},
	items : [{
		xtype : 'datefield',
		fieldLabel : 'Invoice Date',
		allowBlank : false,
		width : '25%',
		maxWidth : 210,
		maxLength : 10,
		format : Helper.getDefaultDateFormat(),
		minValue : new Date(),
		value : new Date(),
		reference : 'invoiceDate',
		name : 'invoiceDate'
	/*
	 * listeners : { blur : function(field) { field.setValue(new Date()); } }
	 */
	},{
		xtype : 'button',
		text : 'Show Errors/Warnings',
		disabled : true,
		reference : 'btnShowErrorWarnings',
		handler : 'onShowErrorWarningsBtnClick'
	},{
	    xtype : 'combo',
		selectOnFocus : true,
		allowBlank : false,
		fieldLabel : 'Approval Status',
		valueField : 'approvalStatus',
		displayField : 'approvalStatusDescpription',
		queryMode : 'local',
		maxWidth : 250,
		bind : {
		        store : '{approvalStatusComboList}'
			   },
		reference : 'cmbApprovalStatus',
		name : 'approvalStatus'
	},{
		xtype : 'datefield',
		fieldLabel : 'Check Print Date',
		//allowBlank : false,
		width : '25%',
		maxWidth : 200,
		maxLength : 10,
		format : Helper.getDefaultDateFormat(),
		minValue : new Date(),
		//disabledDays:  [0, 6],
		//value : new Date(),
		reference : 'checkPrintDate',
		name : 'checkPrintDate',
		listeners:{
			afterrender:'onDateAfterRender'
		}
	},{
		xtype : 'checkbox',
		fieldLabel : 'Auto Mode',
		width : '10%',
		maxWidth: 150,
		checked : true,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isAutoMode',
		reference : 'isAutoMode',
		listeners : {
			change : 'onSelectAutoMode',
		}
   },{
		xtype : 'button',
		text : 'Save Auto',
		maxWidth : 100,
		maxLength : 10,
		disabled : true,
		id : 'btnSaveAuto',
		reference : 'btnSaveAuto',
		handler : 'onSaveAutoClick'
   },{
		xtype : 'displayfield',
		fieldLabel : 'Approved UserId',
		width : '100%',
		maxWidth : 220,
		reference : 'approvedUserId',
		hidden : true
	},{
		xtype : 'displayfield',
		fieldLabel : 'Approved Date',
		width : '100%',
		maxWidth : 250,
		reference : 'approvedDate',
		hidden : true
	}]

});