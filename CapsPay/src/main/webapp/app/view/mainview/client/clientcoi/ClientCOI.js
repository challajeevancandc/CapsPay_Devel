/**
 * Main Client - Client COI view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientcoi.ClientCOI', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientcoi',
	title : 'Client COI',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.client.clientcoi.ClientCOIForm', 'CapsPay.view.mainview.client.clientcoi.ClientCOIController', 'CapsPay.view.mainview.client.clientcoi.ClientCOIModel'],
	controller : 'client-clientcoi-viewctrl',
	viewModel : {
		type : 'client-clientcoi-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'clientCOIGrid',
	formReference : 'clientCOIForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		region : 'center',
		modelName : 'CapsPay.model.client.ClientCOI',
		reference : 'clientCOIGrid',
		columns : [{
			xtype : 'rownumberer',
			width : '30'			
		}, {
			text : 'Client COI Id',
			hidden : true,
			dataIndex : 'clientCoiId'
		}, {
			text : 'Client Id',
			hidden : true,
			dataIndex : 'clientId'
		}, {
			text : 'Policy Holder/Broker',
			flex : 1,
			minWidth : 200,
			dataIndex : 'policyHolderBroker',
			filterField : true
		}, {
			text : 'GL Expiration Date',
			flex : 1,
			minWidth : 200,
			dataIndex : 'glExpirationDate',
			filterField : true
		}, {
			text : 'Auto Expiration Date',
			flex : 1,
			minWidth : 200,
			dataIndex : 'autoExpirationDate',
			filterField : true
		}, {
			text : 'Umbrella Expiration Date',
			flex : 1,
			minWidth : 200,
			dataIndex : 'umbrellaExpirationDate',
			filterField : true
		}],
		region : 'center',
		flex : 1,
		split : true,
		bind : {
			store : '{clientCoiList}'
		}
	}, {
		xtype : 'client-clientcoiform',
		url : 'clientCoiController/saveOrUpdateClientCOI',
		region : 'south',
		flex : 1,
		maxHeight : 250,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClClientCOI',
		reference : 'clientCOIForm'		
	}],
	listeners : {
		afterrender : 'populateClientCoiList'
	}
});