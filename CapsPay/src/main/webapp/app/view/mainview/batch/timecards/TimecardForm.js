/**
 * Batch - Timecard form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.TimecardForm', {
	extend : 'Ext.form.Panel',
	requires : [ 'Ext.form.Panel', 'Ext.button.Button',
			'CapsPay.view.common.CustomTextField' ],
	xtype : 'batch-timecardform',
	bodyPadding : 5,
	autoScroll : true,
	layout : {
		type : 'hbox',
		pack : 'start'
	},
	defaults : {
		xtype : 'customtextfield',
		labelAlign : 'top',
		labelSeparator : '',
		margin : '0 0 0 10'
	},
	items : [ {
		xtype : 'hiddenfield',
		reference : 'txtEorEmployeeId',
		name :'eorEmployeeId'
	},{
		fieldLabel : 'Last Name',
		maxLength : 45,
		maxWidth : 150,
		width : '20%',
		name : 'lastName',
		reference : 'lastName',
		listeners : {
			specialkey : 'onLookupEmployeeEnterClick'
		}
	}, {
		fieldLabel : 'First Name',
		maxLength : 45,
		maxWidth : 150,
		width : '20%',
		name : 'firstName',
		reference : 'firstName',
		listeners : {
			specialkey : 'onLookupEmployeeEnterClick'
		}
	}, {
		fieldLabel : 'SSN',
		maxLength : 9,
		maxWidth : 100,
		width : '20%',
		name : 'ssn',
		reference : 'ssn',
		listeners : {
			specialkey : 'onLookupEmployeeEnterClick'
		}
	}, {
		xtype : 'fieldcontainer',
		layout : 'vbox',
		fieldLabel : 'dummy',
		labelStyle : 'visibility:hidden;',
		items : [ {
			xtype : 'button',
			text : 'Lookup Employee',
			reference : 'lookupEmployeeBtn',
			handler : 'onLookupEmployeeBtnClick'
		} ]
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Occ Code',
		valueField : 'occupationId',
		displayField : 'occupationCode',
		queryMode : 'local',
		maxWidth : 225,
		width : '40%',
		name : 'occupationId',
		reference : 'occupationCodeCmb',
		bind : {
			store : '{occupationCodeList}'
		}
	}, {
		xtype : 'fieldcontainer',
		layout : 'vbox',
		fieldLabel : 'dummy',
		labelStyle : 'visibility:hidden;',
		items : [ {
			xtype : 'button',
			text : 'Save',
			handler : 'onTimecardSaveBtnClick',
			reference : 'formSaveBtn'
		} ]
	}, {
		fieldLabel : 'Check Memo',
		maxLength : 45,
		maxWidth : 150,
		width : '20%',
		name : 'checkMemo',
		reference : 'checkMemoTxt'
		
	}, {
		xtype : 'fieldcontainer',
		layout : 'vbox',
		fieldLabel : 'dummy',
		labelStyle : 'visibility:hidden;',
		items : [ {
			xtype : 'button',
			text : 'Show Errors',
			reference : 'showErrorsBtn',
			handler : 'onShowErrorsBtnClick'
		} ]
	} ]
});