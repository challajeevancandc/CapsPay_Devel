/**
 * Security - Roles Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.roles.Roles', {
	extend : 'Ext.container.Container',
	xtype : 'security-roles',
	title : 'Roles',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.security.roles.RolesModel',
			'CapsPay.view.adminview.security.roles.RolesController',
			'CapsPay.view.adminview.security.roles.RolesForm' ],
	controller : 'security-roles-viewctrl',
	viewModel : {
		type : 'security-roles-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'rolesGrid',
	formReference : 'rolesForm',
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
		modelName : 'CapsPay.model.security.Role',
		region : 'center',
		reference : 'rolesGrid',
		columns : [ {
			xtype : 'rownumberer', minWidth : 30
		}, {
			text : 'Security Role Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'securityRoleId'
		}, {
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
			store : '{roleList}'
		},
		flex : 1,
		//maxHeight : 200,
		split : true
	}, {
		xtype : 'container',
		region : 'south',
		flex : 2,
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
			xtype : 'security-rolesform',
			isCopyBtn : false,
			height : 210,
			url : 'roleController/saveOrUpdateRoleSecurables',
			reference : 'rolesForm'
		}, {
			region : 'center',
			xtype : 'grid',
			selModel : {
				selType : 'checkboxmodel',
				listeners : {
					select : 'onSecurableSelect',
					deselect : 'onSecurableDeselect'
				}
			},
			reference : 'roleSecurablesGrid',
			flex : 1,
			columns : [ {
				text : 'SysSecurity Role Securable Id',
				minWidth : 100,
				hidden : true,
				dataIndex : 'securableRoleId'
			}, {
				text : 'Security RoleId',
				minWidth : 200,
				hidden : true,
				dataIndex : 'securityRoleId'
			}, {
				text : 'Security Securable Id',
				minWidth : 200,
				hidden : true,
				dataIndex : 'securableId'
			}, {
				text : 'Securable Name',
				minWidth : 200,
				dataIndex : 'securableName'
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
				store : '{assignedPreviledgeListBasedUponRole}'
			}
		} ]
	}

	]

});