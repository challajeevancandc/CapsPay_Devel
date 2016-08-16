/**
 * Reports - Report Group form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.reports.reportgroup.ReportGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'reports-reportgroupform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	/*
	 * defaults : { maxWidth : 700 },
	 */
	fieldDefaults : {
		labelWidth : 120,
		anchor : '100%',
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Report Group Id',
		hidden : true,
		reference : 'txtReportGroupId',
		name : 'reportGroupId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Report Group Code',
		allowBlank : false,
		maxWidth : 300,
		maxLength : 20,
		reference : 'txtReportGroupCode',
		name : 'reportGroupCode'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		/* allowBlank : false, */
		maxWidth : 500,
		maxLength : 50,
		reference : 'txtDescription',
		name : 'description'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Edit Copies',
		decimalPrecision : 0,
		/* allowBlank : false, */
		maxWidth : 170,
		minValue : 0, // prevents negative numbers
		// Remove spinner buttons, and arrow key and mouse wheel listeners

		maxLength : 2,
		name : 'editCopies'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Invoice Copies',
		decimalPrecision : 0,
		/* allowBlank : false, */
		maxWidth : 170,
		minValue : 0, // prevents negative numbers
		// Remove spinner buttons, and arrow key and mouse wheel listeners
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		maxLength : 2,
		name : 'invoiceCopies'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Break on CPJN',
		maxWidth : 120,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isBreakOnCpjn'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defualts : {
			labelSeparator : ''
		},
		items : [{
			xtype : 'displayfield',
			labelWidth : 120,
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
		}]
	}]

});