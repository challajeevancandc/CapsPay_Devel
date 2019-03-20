/**
 * Main Client - Client Protocol view
 * 
 * @author vyella
 */

Ext.define('CapsPay.view.mainview.client.clientprotocols.ClientProtocols', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientprotocols',
	title : 'Client Protocols',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.client.clientprotocols.ClientProtocolsForm', 'CapsPay.view.mainview.client.clientprotocols.ClientProtocolsController', 'CapsPay.view.mainview.client.clientprotocols.ClientProtocolsModel'],
	controller : 'client-clientprotocols-viewctrl',
	viewModel : {
		type : 'client-clientprotocols-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'clientProtocolsGrid',
	formReference : 'clientProtocolsForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		region : 'center',
		modelName : 'CapsPay.model.client.ClientProtocols',
		reference : 'clientProtocolsGrid',
		columns : [{
			xtype : 'rownumberer',
			width : '30'			
		}, {
			text : 'Client Protocol Id',
			hidden : true,
			dataIndex : 'clientProtocolId'
		},
		{
			text : 'client Protocol Name',
			dataIndex : 'clientProtocolDescription',
			flex : 1,
			cellWrap : true
		}],
		region : 'center',
		flex : 1,
		split : true,
		bind : {
			store : '{clientProtocolsList}'
		}
	}, {
		xtype : 'client-clientprotocolsform',
		url : 'clientProtocolsController/saveOrUpdateClientProtocols',
		region : 'south',
		flex : 1,
		maxHeight : 250,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClClientProtocols',
		reference : 'clientProtocolsForm'		
	}],
	listeners : {
		afterrender : 'populateClientProtocolsList'
	}
});