/**
 * Departments detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.security.departments.Departments', {
	extend : 'Ext.form.Panel',
	xtype : 'security-departments',
	title : 'Departments',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.security.departments.DepartmentsModel', 'CapsPay.view.adminview.security.departments.DepartmentsController', 'CapsPay.view.adminview.security.departments.DepartmentsForm', 'CapsPay.util.grid.MultiSearch'],
	controller : 'security-departments-viewctrl',
	viewModel : {
		type : 'security-departments-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'departmentsGrid',
	formReference : 'departmentsForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.security.Department',
		reference : 'departmentsGrid',
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'securityDepartmentId',
			dataIndex : 'securityDepartmentId',
			hidden : true
		}, {
			text : 'Update User',
			dataIndex : 'updateUser',
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			hidden : true
		}, {
			text : 'User Name',
			dataIndex : 'securityUserName',
			width : 200,
			flex : 1,
			filterField : true
		}, {
			text : 'Department',
			dataIndex : 'departmentName',
			flex : 1,
			width : 200,
			filterField : true
		}, {
			text : 'Supervisor',
			dataIndex : 'supervisorUserName',
			width : 200,
			flex : 1,
			filterField : true
		}, {
			text : 'Title',
			dataIndex : 'titleName',
			width : 200,
			flex : 1,
			filterField : true
		}, {
			text : 'UpdateDateTime',
			dataIndex : 'updateDatetime',
			hidden : true
		}],
		region : 'center',
		bind : {
			store : '{securityDepartments}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'security-departmentsform',
		url : 'departmentController/saveOrUpdateDepartment',
		region : 'south',
		flex : 2,
		maxHeight : 250,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'SysSecurityDepartment',
		reference : 'departmentsForm'
	}]
});