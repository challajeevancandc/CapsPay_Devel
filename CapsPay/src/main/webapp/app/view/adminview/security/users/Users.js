/**
 * Security - User Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.Users', {
	extend : 'Ext.container.Container',
	xtype : 'security-users',
	title : 'Users',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.security.users.UsersModel',
			'CapsPay.view.adminview.security.users.UsersController',
			'CapsPay.view.adminview.security.users.UsersForm' ],
	controller : 'security-users-viewctrl',
	viewModel : {
		type : 'security-users-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'usersGrid',
	formReference : 'usersForm',
	// End

	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.security.User',
		tbar : [ {
			xtype : 'checkbox',
			fieldLabel : 'Show Client Users Only',
			cls : 'tbLblCls',
			labelSeparator : '',
			inputValue : 1,
			uncheckedValue : 0,
			width : '60%',
			labelWidth : 150,
			maxWidth : 180,
			listeners : {
				change : 'showClientUsersOnly'
			}
		}],
		region : 'center',
		reference : 'usersGrid',
		enablePaging : {storeName : '{userList}'},
		columns : [ {
			xtype : 'rownumberer', minWidth : 40
		}, {
			text : 'Security User Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'securityUserId'
		},
		{
			text : 'Project Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'projectId'
		},
		{
			text : 'Flag',
			minWidth : 50,
			hidden : true,
			dataIndex : 'flag'
		},
		{
			text : 'Is Supervisor Flag',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isSupervisorFlag'
		},
		{
			text : 'Supervisor User Key',
			minWidth : 150,
			hidden : true,
			dataIndex : 'supervisorUserKey'
		},
		{
			text : 'User Id',
			minWidth : 100,
			dataIndex : 'userId',
			filterField:{
				xtype:'textfield'
			}
		}, {
			text : 'Last Name',
			minWidth : 150,
			dataIndex : 'lastName',
			filterField:{
				xtype:'textfield'
			}
		},
		 {
			text : 'First Name',
			minWidth : 150,
			dataIndex : 'firstName',
			filterField:{
				xtype:'textfield'
			}
		},
		{
			text : 'Email',
			minWidth : 150,
			dataIndex : 'email',
			filterField:{
				xtype:'textfield'
			}
		}, {
			text : 'Client',
			minWidth : 150,
			flex:1,
			dataIndex : 'clientName',
			filterField:{
				xtype:'textfield'
			}
		},
		 {
			text : 'Project',
			minWidth : 150,
			flex:1,
			dataIndex : 'projectName',
			filterField:{
				xtype:'textfield'
			}
		},
		{
			text : 'OfficeId',
			minWidth : 100,
			hidden : true,
			dataIndex : 'officeId',
			filterField:true
		}, {
			text : 'ClientId',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientId',
			filterField:true
		},
		 {
			text : 'Is Active',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isActive',
			filterField:true
		},
		 {
			text : 'Is Client Coordinator',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isClientCoordinator',
			filterField:true,
			filterField:true
		},
		 {
			text : 'Enforce Password',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isEnforcePasswordExpiry',
			filterField:true
		},
		{
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Update User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'Update DateTime',
			minWidth : 150,
			hidden : true,
			dataIndex : 'updateDatetime',
			flex : 1
		}

		],
		region : 'center',
		bind : {
			store : '{userList}'
		},
		flex : 1
	}, {
		xtype : 'form',
		region : 'south',
		flex : 3,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		layout : {
			type : 'border',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			region : 'north',
			xtype : 'security-usersform',
			url : 'userController/saveOrUpdateUserRoles',
			isResetPassword:true,
			height : 300,
			permissionType : 'SysSecurityUser',
			reference : 'usersForm'
		}, {
			region : 'center',
			xtype : 'grid',
			reference : 'userRolesGrid',
			selModel : {
				selType : 'checkboxmodel',
				mode : 'MULTI'
			},
			flex : 1,
			columns : [ {
				text : 'Security Role Id',
				minWidth : 100,
				hidden : true,
				dataIndex : 'securityRoleId'
			},
			 {
				text : 'Security User Id',
				minWidth : 100,
				hidden : true,
				dataIndex : 'securityUserId'
			},
			 {
				text : 'Security User Role Id',
				minWidth : 150,
				hidden : true,
				dataIndex : 'isChecked'
			},
			{
				text : 'Role Name',
				minWidth : 200,
				dataIndex : 'roleName'
			}, {
				text : 'Description',
				minWidth : 300,
				flex : 1,
				dataIndex : 'description'
			}, {
				text : 'Update Count',
				minWidth : 100,
				hidden : true,
				dataIndex : 'updateCount'
			} ],
			bind : {
				store : '{assignedRoleListBasedUponUser}'
			}
		} ]
	}

	],
	listeners : {
		afterrender : 'clientRenderer'
	}

});