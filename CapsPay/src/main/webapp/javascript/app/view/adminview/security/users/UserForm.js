/**
 * Security - Role form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.UserForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'security-userform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	defaults : {
		xtype : 'customtextfield',
		labelWidth : 120,
		anchor : '100%',
		maxWidth : 800
	},
	items : [
	/* hidden field is used to save the form */
	{
		fieldLabel : 'Idsecurity User',
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		fieldLabel : 'User Id',
		allowBlank : false,
		maxWidth : 400,
		maxLength : 20,
		name : 'userId'
	}, {
		fieldLabel : 'Last Name',
		allowBlank : false,
		maxWidth : 500,
		maxLength : 45,
		name : 'lastName'
	}, {
		fieldLabel : 'First Name',
		allowBlank : false,
		maxWidth : 500,
		maxLength : 45,
		name : 'firstName'
	}, {
		fieldLabel : 'Email',
		allowBlank : false,
		maxWidth : 600,
		maxLength : 100,
		name : 'email'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults : {
			labelWidth : 120,
			width : '50%',
			maxWidth : 400
		},
		items : [ {
			xtype : 'combo',
			fieldLabel : 'Office',
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			bind : {
				store : '{officeList}'
			},
			name : 'office'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'CAPS Client Coordinator',
			inputValue : 1,
			uncheckedValue : 0,
			labelWidth : 160,
			margin : '0 0 0 20',
			name : 'isClientCoordinator'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults : {
			inputValue : 1,
			uncheckedValue : 0,
			labelWidth : 120,
			width : '50%',
			maxWidth : 400
		},
		items : [ {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				maxWidth : 200,
				width : '50%',
			},
			items : [ {
				xtype : 'checkbox',
				fieldLabel : 'Attach to Client',
				labelWidth : 120,
				maxWidth : 150,
				reference : 'cbIsAttachToClient',
				name : 'isAttachToClient',
				listeners : {
					change : 'onClientChecked'
				}
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				labelSeparator : '',
				reference :'refClient',
				name : 'client'
			} ]
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Enforce Password Expire',
			labelWidth : 160,
			margin : '0 0 0 20',
			name : 'isEnforePasswordExpiry'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults : {
			inputValue : 1,
			uncheckedValue : 0,
			labelWidth : 120,
			width : '50%',
			maxWidth : 400
		},
		items : [
		{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				maxWidth : 200,
				width : '50%',
			},
			bind : {
				disabled : '{!cbIsAttachToClient.checked}'
			},
			items : [ {
				xtype : 'checkbox',
				fieldLabel : 'Lock to Project',
				name : 'isLockToProject',
				labelWidth : 120,
				
				maxWidth : 150
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				labelSeparator : '',
				name : 'project'
			} ]
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Is Active',
			labelWidth : 160,
			margin : '0 0 0 20',
			name : 'isActive'
		} ]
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