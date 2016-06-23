/**
 * Security - Role form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.roles.RolesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'security-rolesform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	defaults : {
		xtype : 'customtextfield',
		anchor : '100%',
		maxWidth : 700
	},
	fieldDefaults :{
		labelWidth : 120,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'hiddenfield',
		fieldLabel : 'Security Role Id',
		name : 'securityRoleId'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		fieldLabel : 'Role Name',
		allowBlank : false,
		maxWidth : 450,
		maxLength : 25,
		name : 'roleName'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		allowBlank : false,
		maxWidth : 450,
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
			xtype : 'displayfield',
			name : 'updateUserId'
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