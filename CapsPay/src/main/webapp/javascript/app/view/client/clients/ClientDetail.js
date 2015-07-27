/**
 * Client - clients detail view
 * @author kshahu
 */


Ext.define('CapsPay.view.client.clients.ClientDetail', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientdetail',
	title : 'Clients',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.client.clients.ClientDetailController',
			'CapsPay.view.client.clients.ClientDetailModel',
			'CapsPay.view.client.clients.ClientForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'client-clientdetail-viewctrl',
	viewModel : {
		type : 'client-clientdetail-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'clientGrid',
	formReference : 'clientForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		reference : 'clientGrid',
		columns : [ {
			xtype : 'rownumberer'
		},
		{
			text : 'Client Name',
			flex : 1,
			dataIndex : 'clientName'
		}, {
			text : 'Client Type',
			flex : 1,
			dataIndex : 'clientType'
		},
		{
			text : 'AM Dept',
			flex : 1,
			dataIndex : 'amDept'
		}, {
			text : 'User ID Prefix',
			flex : 1,
			dataIndex : 'userIdPrefix'
		}, {
			text : 'SOW',
			flex : 1,
			dataIndex : 'timecardSOW'
		}, {
			text : 'Is Active',
			width : 100,
			align : 'center',
			dataIndex : 'isActive'
		}, {
			text : 'Project Count',
			flex : 1,
			dataIndex : 'ProjectCount'
		}, {
			text : 'Send Check To Client',
			flex : 1,
			dataIndex : 'isSendCheckToClient'
		} ],
		bind : {
			store : '{clientsList}'
		},
		flex : 1
	}, {
		xtype : 'client-clientform',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'clientForm'
	}

	]
});