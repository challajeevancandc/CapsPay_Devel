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
		columns : [ {
			xtype : 'rownumberer', minWidth : 30
		}, {
			text : 'Idsecurity User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'securityUserId'
		},
		{
			text : 'IdProject',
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
			dataIndex : 'userId'
		}, {
			text : 'Last Name',
			minWidth : 150,
			dataIndex : 'lastName'
		},
		 {
			text : 'First Name',
			minWidth : 150,
			dataIndex : 'firstName'
		},
		{
			text : 'Email',
			minWidth : 150,
			dataIndex : 'email'
		}, {
			text : 'Client',
			minWidth : 150,
			flex:1,
			dataIndex : 'clientName'
		},
		 {
			text : 'Project',
			minWidth : 150,
			flex:1,
			dataIndex : 'projectName'
		},
		{
			text : 'IdOffice',
			minWidth : 100,
			hidden : true,
			dataIndex : 'officeId'
		}, {
			text : 'IdClient',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientId'
		},
		 {
			text : 'Is Active',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isActive'
		},
		 {
			text : 'Is Client Coordinator',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isClientCoordinator'
		},
		 {
			text : 'Enforce Password',
			minWidth : 150,
			hidden : true,
			dataIndex : 'isEnforcePasswordExpiry'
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
		flex : 1,
		split : true
	}, {
		xtype : 'container',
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
				dataIndex : 'securityUserRoleId'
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
			
			/*store : {
				fields : ['securityRoleId'],
				data : [{
					securityRoleId : 23, roleName : 'kamal', selected : 1
				},
				{
					securityRoleId : 24, roleName : 'kamal1', selected : 0
				},
				{
					securityRoleId : 25, roleName : 'kamal2', selected : 0
				},
				{
					securityRoleId : 26, roleName : 'kamal3', selected : 1
				},
				{
					securityRoleId : 27, roleName : 'kamal4', selected : 0
				},
				{
					securityRoleId : 28, roleName : 'kamal5', selected : 1
				}
				]
			}//,
*/			
			
			bind : {
				store : '{assignedRoleListBasedUponUser}'
			}
		} ]
	}

	]

});