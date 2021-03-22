/**
 * Main Client - Client Rebates view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientrebates.ClientRebates', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientrebates',
	title : 'Client Rebates',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.client.clientrebates.ClientRebatesForm', 'CapsPay.view.mainview.client.clientrebates.ClientRebatesController', 'CapsPay.view.mainview.client.clientrebates.ClientRebatesModel'],
	controller : 'client-clientrebates-viewctrl',
	viewModel : {
		type : 'client-clientrebates-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'clientRebatesGrid',
	formReference : 'clientRebatesForm',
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
		modelName : 'CapsPay.model.client.ClientRebates',
		reference : 'clientRebatesGrid',
		columns : [{
			xtype : 'rownumberer',
			width : '30'			
		}, {
			text : 'Client Rebates Id',
			hidden : true,
			dataIndex : 'clientRebatesId'
		}, {
			text : 'Client Id',
			hidden : true,
			dataIndex : 'clientId'
		}, {
			text : 'Rate',
			flex : 1,
			maxWidth : 200,
			dataIndex : 'rate',
			filterField : true
		}, {
			text : 'Effective Date',
			flex : 1,
			maxWidth : 200,
			dataIndex : 'effectiveDate',
			filterField : true
		}, {
			text : 'Rebate Type',
			flex : 1,
			hidden : true,
			maxWidth : 200,
			dataIndex : 'rebateType',
			filterField : true
		}],
		region : 'center',
		flex : 1,
		split : true,
		bind : {
			store : '{clientRebatesList}'
		}
	}, {
		xtype : 'client-clientrebatesform',
		url : 'clientRebatesController/saveOrUpdateClientRebates',
		region : 'south',
		flex : 1,
		maxHeight : 250,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClClientRebates',
		reference : 'clientRebatesForm'		
	}],
	listeners : {
		afterrender : 'populateClientRebatesList'
	}
});