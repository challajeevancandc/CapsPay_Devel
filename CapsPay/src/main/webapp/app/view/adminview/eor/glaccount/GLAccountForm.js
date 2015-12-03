/**
 * Admin's eor - GL Account form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.eor.glaccount.GLAccountForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'eor-glaccountform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'GlAccount Id',
		hidden : true,
		name : 'glAccountId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Gl Acct',
		allowBlank : false,
		anchor : '70%',
		maxLength : 30,
		maxWidth : 200,
		name : 'glAccount'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		allowBlank : false,
		anchor : '70%',
		maxWidth : 400,
		maxLength : 80,
		name : 'description'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defualts : {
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