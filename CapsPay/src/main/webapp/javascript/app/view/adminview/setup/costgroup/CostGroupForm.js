/**
 * Admin's setup - Cost Group form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroup.CostGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-costgroupform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	defaults : {
		
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdCost Group',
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
		fieldLabel : 'Cost Group',
		allowBlank : false,
		anchor : '70%',
		maxWidth : 200,
		maxLength : 10,
		name : 'costGroup'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		maxLength : 128,
		maxWidth : 500,
		allowBlank : false,
		anchor : '70%',
		maxLength : 40,
		name : 'description'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Acct Type',
		maxWidth : 200,
		anchor : '70%',
		maxLength : 10,
		allowBlank : false,
		name : 'acctType'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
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