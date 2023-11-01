/**
 * Security - Role form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.UsersForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'security-usersform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	fieldDefaults : {
		labelWidth : 120,
		labelSeparator : ''
	},
	defaults : {
		xtype : 'customtextfield',
		anchor : '100%',
		maxWidth : 800
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'hiddenfield',
		fieldLabel : 'Idsecurity User',
		hidden : true,
		name : 'securityUserId'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		fieldLabel : 'User Id',
		allowBlank : false,
		maxWidth : 390,
		maxLength : 20,
		minLength : 4,
		name : 'userId'
	}, {
		fieldLabel : 'Last Name',
		maxWidth : 390,
		maxLength : 200,
		name : 'lastName'
	}, {
		fieldLabel : 'First Name',
		maxWidth : 390,
		maxLength : 100,
		name : 'firstName'
	}, {
		xtype : 'textfield',
		fieldLabel : 'Email',
		allowBlank : false,
		maxWidth : 390,
		maxLength : 100,
		vtype : 'multipleMails',
		name : 'email',
		fieldStyle : 'text-transform: lowercase'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults : {
			labelWidth : 120,
			width : '50%',
			maxWidth : 400
		},
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Office',
			valueField : 'officeId',
			displayField : 'processCenterName',
			queryMode : 'local',
			bind : {
				store : '{officeList}'
			},
			reference : 'officeListCombo',
			name : 'officeId'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'CAPS Client Coordinator',
			inputValue : 1,
			uncheckedValue : 0,
			labelWidth : 160,
			margin : '0 0 0 20',
			name : 'isClientCoordinator'
		}]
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
		items : [{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				maxWidth : 200,
				width : '50%'
			},
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Attach to Client',
				labelWidth : 120,
				maxWidth : 150,
				inputValue : 1,
				uncheckedValue : 0,
				submitValue : false,
				disabled : true,
				reference : 'cbIsAttachToClient',
				// name : 'isAttachToClient',
				listeners : {
					change : 'onClientChecked'
				}
			}, {
				xtype : 'hiddenfield',
				reference : 'refClientId',
				name : 'clientId'
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				labelSeparator : '',
				reference : 'refClient',
				name : 'clientName'
			}]
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Enforce Password Expire',
			labelWidth : 160,
			margin : '0 0 0 20',
			name : 'isEnforcePasswordExpire'
		}]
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
		items : [{
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				maxWidth : 200,
				width : '50%'
			},
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Lock to Project',
				submitValue : false,
				// disabledCls: 'ux-item-disabled',
				// name : 'isLocked',
				reference : 'lockToProjectCheckBox',
				inputValue : 1,
				uncheckedValue : 0,
				labelWidth : 120,
				disabled : true,
				maxWidth : 150,
				listeners : {
					change : 'onProjectChecked'
				}
			}, {
				xtype : 'hiddenfield',
				reference : 'refProjectId',
				name : 'projectId'
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				labelSeparator : '',
				reference : 'projectNameDisplayField',
				name : 'projectName'
			}]
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Is Active',
			labelWidth : 160,
			margin : '0 0 0 20',
			name : 'isActive'
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updatedUserId'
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