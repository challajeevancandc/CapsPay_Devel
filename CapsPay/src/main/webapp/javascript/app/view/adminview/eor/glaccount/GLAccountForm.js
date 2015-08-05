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
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Id GlAccount',
		hidden : true,
		name : 'id',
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
		name : 'glAcct'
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
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]
});