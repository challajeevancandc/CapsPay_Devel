/**
 * Admin's setup - Cost Group form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.costgroup.CostGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setupcostgroupform',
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
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'IsDeleted',
		hidden : true,
		name : 'deleted',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'IdEor',
		hidden : true,
		name : 'ideor',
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