/**
 * Admin's eor - GL Account detail view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.eor.glaccount.GLAccountDetail', {
	extend : 'Ext.container.Container',
	xtype : 'eor-glaccountdetail',
	title : 'GL Account',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.eor.glaccount.GLAccountDetailController',
			'CapsPay.view.adminview.eor.glaccount.GLAccountDetailModel',
			'CapsPay.view.adminview.eor.glaccount.GLAccountForm' ],
	controller : 'eor-glaccountdetail-viewctrl',
	viewModel : {
		type : 'eor-glaccountdetail-viewmodel'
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
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.eor.GLAccount',
		enablePaging : {
			storeName : '{eorGlAccountDetailList}'
		},
		reference : 'glAccountGrid',
		//titleText : 'GL Account',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Id GlAccount',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'id'
		}, {
			text : 'Gl Acct',
			minWidth : 200,
			//flex : 1,
			dataIndex : 'glAcct'
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description'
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
			store : '{eorGlAccountDetailList}'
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
		reference : 'glAccountForm'
	} ]
});