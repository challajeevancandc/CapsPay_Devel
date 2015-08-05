/**
 * Security - Role form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.roles.RoleForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'security-roleform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	defaults : {
		xtype : 'customtextfield',
		labelWidth : 120,
		anchor : '100%',
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		fieldLabel : 'Idsecurity Role',
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		fieldLabel : 'Role Name',
		allowBlank : false,
		maxWidth : 400,
		maxLength : 25,
		name : 'roleName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		allowBlank : false,
		maxWidth : 600,
		maxLength : 150,
		name : 'description'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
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