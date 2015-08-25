/**
 * Security - User Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.UserDetail', {
	extend : 'Ext.container.Container',
	xtype : 'security-userdetail',
	title : 'Users',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.security.users.UserDetailModel',
			'CapsPay.view.adminview.security.users.UserDetailController',
			'CapsPay.view.adminview.security.users.UserForm' ],
	controller : 'security-userdetail-viewctrl',
	viewModel : {
		type : 'security-userdetail-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'userDetailGrid',
	formReference : 'userDetailForm',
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
			maxWidth : 180
		}],
		region : 'center',
		reference : 'userDetailGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Idsecurity User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'id'
		},
		{
			text : 'IdProject',
			minWidth : 100,
			hidden : true,
			dataIndex : 'idProject'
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
			dataIndex : 'client'
		},
		 {
			text : 'Project',
			minWidth : 150,
			flex:1,
			dataIndex : 'project'
		},
		{
			text : 'IdOffice',
			minWidth : 100,
			hidden : true,
			dataIndex : 'idOffice'
		}, {
			text : 'IdClient',
			minWidth : 100,
			hidden : true,
			dataIndex : 'idClient'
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
			xtype : 'security-userform',
			isResetPassword:true,
			height : 300,
			reference : 'userDetailForm'
		}, {
			region : 'center',
			xtype : 'grid',
			selType : 'checkboxmodel',
			flex : 1,
			columns : [ {
				xtype : 'rownumberer'
			},  {
				text : 'Idsecurity Role',
				minWidth : 100,
				hidden : true,
				dataIndex : 'id'
			},
			 {
				text : 'Idsecurity User',
				minWidth : 100,
				hidden : true,
				dataIndex : 'idSecurityUser'
			},
			 {
				text : 'Idsecurity User Role',
				minWidth : 150,
				hidden : true,
				dataIndex : 'idSecurityUserRole'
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

	]

});