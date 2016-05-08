/**
 * Admin's eor - GL Account detail view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.eor.glaccount.GLAccount', {
	extend : 'Ext.container.Container',
	xtype : 'eor-glaccount',
	title : 'GL Account',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.eor.glaccount.GLAccountController',
			'CapsPay.view.adminview.eor.glaccount.GLAccountModel',
			'CapsPay.view.adminview.eor.glaccount.GLAccountForm' ],
	controller : 'eor-glaccount-viewctrl',
	viewModel : {
		type : 'eor-glaccount-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'glAccountGrid',
	formReference : 'glAccountForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.eor.GLAccount',
		enablePaging : {
			storeName : '{eorGlAccountList}'
		},
		reference : 'glAccountGrid',
		columns : [ {
			xtype : 'rownumberer',
			resizable : true,
			minWidth : 45
		}, {
			text : 'GlAccount Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'glAccountId'
		}, {
			text : 'Gl Account',
			minWidth : 200,
			//flex : 1,
			dataIndex : 'glAccount',
			filterField : true
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'Update DateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{eorGlAccountList}'
		},
		flex : 2
	}, {
		xtype : 'eor-glaccountform',
		region : 'south',
		url : 'glAccountController/saveOrUpdateGLAccount',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'PrGlAcct',
		reference : 'glAccountForm'
	} ]
});