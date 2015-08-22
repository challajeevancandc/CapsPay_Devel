/**
 * Security - Roles Detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.roles.RoleDetail', {
	extend : 'Ext.container.Container',
	xtype : 'security-roledetail',
	title : 'Roles',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.security.roles.RoleDetailModel',
			'CapsPay.view.adminview.security.roles.RoleDetailController',
			'CapsPay.view.adminview.security.roles.RoleForm' ],
	controller : 'security-roledetail-viewctrl',
	viewModel : {
		type : 'security-roledetail-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'roleDetailGrid',
	formReference : 'roleDetailForm',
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
		reference : 'roleDetailGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Idsecurity Role',
			minWidth : 100,
			hidden : true,
			dataIndex : 'id'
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
			xtype : 'security-roleform',
			isCopyBtn : false,
			height : 210,
			reference : 'roleDetailForm'
		}, {
			region : 'center',
			xtype : 'grid',
			selType : 'checkboxmodel',
			flex : 1,
			columns : [ {
				xtype : 'rownumberer'
			}, {
				text : 'IdSysSecurity Role Secureable',
				minWidth : 100,
				hidden : true,
				dataIndex : 'id'
			}, {
				text : 'IdSecurity Role',
				minWidth : 200,
				hidden : true,
				dataIndex : 'idSecurityRole'
			}, {
				text : 'IdSecurity Securable',
				minWidth : 200,
				hidden : true,
				dataIndex : 'idSecuritySecurable'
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