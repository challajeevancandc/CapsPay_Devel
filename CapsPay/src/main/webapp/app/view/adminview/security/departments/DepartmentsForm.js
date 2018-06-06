/**
 * This is Departments form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.security.departments.DepartmentsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype : 'security-departmentsform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 0 5 10',
	fieldDefaults : {
		labelWidth : 110,
		labelSeparator : ''
	},
	defaults : {
		xtype : 'combo',
		layout : 'anchor'
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		xtype : 'hiddenfield',
		fieldLabel : 'Security Department Id',
		reference : 'securityDepartmentId',
		name : 'securityDepartmentId'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */
	{
		fieldLabel : 'User Name',
		selectOnFocus : true,		
		allowBlank : false,
		minWidth : 100,
		valueField : 'securityUserId',
		displayField : 'securityUserName',
		queryMode : 'local',
		bind : {
			store : '{userNameComboList}'
		},
		reference : 'securityUserCmb',
		name : 'securityUserId'
	}, {
		fieldLabel : 'Department',
		selectOnFocus : true,
		allowBlank : false,
		minWidth : 100,
		valueField : 'departmentName',
		displayField : 'departmentName',
		queryMode : 'local',
		bind : {
			store : '{departmentComboList}'
		},
		reference : 'departmentNameCmb',
		name : 'departmentName'
	}, {
		fieldLabel : 'Supervisor',
		selectOnFocus : true,
		minWidth : 100,
		valueField : 'supervisorUserId',
		displayField : 'supervisorUserName',
		queryMode : 'local',
		bind : {
			store : '{supervisorComboList}'
		},
		reference : 'supervisorCmb',
		name : 'supervisorUserId'
	}, {
		fieldLabel : 'Title',
		selectOnFocus : true,
		allowBlank : false,
		minWidth : 100,
		valueField : 'titleId',
		displayField : 'titleName',
		queryMode : 'local',
		bind : {
			store : '{titleComboList}'
		},
		reference : 'titleCmb',
		name : 'titleId'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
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