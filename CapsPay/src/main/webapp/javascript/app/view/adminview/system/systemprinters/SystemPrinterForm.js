/**
 * This is SystemPrinter form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.systemprinters.SystemPrinterForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'system-systemprinterform',
	isDuplicateBtn : true,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 130,
		labelSeparator : ''
	},
	fieldDefaults : {
		msgTarget : 'side',
		anchor : '100%',
	//        labelStyle: 'font-weight:bold'
	},
	items : [
	/*hidden field value is used to save the form*/
	{
		fieldLabel : 'Printer Id',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'printerId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/*end*/
	{
		fieldLabel : 'Printer Name',
		maxWidth : 300,
		labelWidth : 100,
		allowBlank : false,
		maxLength : 15,
		name : 'printerName'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Office',
		bind : {
			store : '{officeList}'
		},
		valueField : 'officeId',
		displayField : 'processCenterName',
		queryMode : 'local',
		reference : 'officeListCombo',
		maxWidth : 300,
		labelWidth : 100,
		forceSelection : true,
		name : 'officeId'
	}, {
		xtype : 'container',
		anchor : '80%',
		layout : 'hbox',
		defaults : {
			labelSeparator : '',
			inputValue : 1,
			unCheckedValue : 0,
		},
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Report Printer',
			width : '50%',
			maxWidth : 170,
			name : 'reportPrinter',
			checked : true
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Check Printer',
			margin : '0 0 0 10',
			width : '50%',
			maxWidth : 150,
			name : 'checkPrinter'
		} ]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defaults : {
			labelSeparator : ''
		},
		items : [ {
			xtype : 'displayfield',
			labelWidth : 100,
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