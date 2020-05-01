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
	formReference : 'clientProtocolsForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		tbar : [{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'button',
			text : 'Save',
			margin : '0 0 0 10',
			disabled : false,
			reference : 'clientProtocolSavebtn',
			handler : 'onSaveBtnClick'
		}, {
			xtype : 'button',
			text : 'Clear',
			margin : '0 0 0 10',
			reference : 'clientProtocolClearBtn',
			handler : 'onClearBtnClick'
		}, {
			xtype : 'button',
			text : 'Refresh',
			margin : '0 0 0 10',
			reference : 'clientProtocolRefreshBtn',
			handler : 'populateClientProtocolsList'
		}]
	}],
	xtype : 'client-clientprotocolsform',
	url : 'clientProtocolsController/saveOrUpdateClientProtocols',
	region : 'center',
	header : false,
	permissionType : 'ClClientProtocols',
	reference : 'clientProtocolsForm'		
	}],
	listeners : {
		afterrender : 'populateClientProtocolsList'
	}
});