/**
 * Admin's client - Client Sick Time Accrual Rules view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.client.clientsicktimeaccrualrules.ClientSickTimeAccrualRules', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientsicktimeaccrualrules',
	title : 'Client Sick Time Rule',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.client.clientsicktimeaccrualrules.ClientSickTimeAccrualRulesController', 'CapsPay.view.adminview.client.clientsicktimeaccrualrules.ClientSickTimeAccrualRulesModel',
			'CapsPay.view.adminview.client.clientsicktimeaccrualrules.ClientSickTimeAccrualRulesForm'],
	controller : 'client-clientsicktimeaccrualrules-viewctrl',
	viewModel : {
		type : 'client-clientsicktimeaccrualrules-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'clientSickTimeAccrualRulesGrid',
	formReference : 'clientSickTimeAccrualRulesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.client.ClientSickTimeAccrualRules',
		reference : 'clientSickTimeAccrualRulesGrid',
		// titleText : 'Sick Time Rule',
		columns : [{
			xtype : 'rownumberer',
			resizable : true
		},{
			text : 'ClientSickTimeAccrualRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'clientSickTimeAccrualRuleId'
		}, {
			text : 'SickTimeAccrualRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'sickTimeAccrualRuleId'
		}, {
			text : 'Rule Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'ruleName'
		}, {
			text : 'Max Accrual Per Year',
			minWidth : 160,
			flex : 1,
			dataIndex : 'maximumAccrualPerYear'
		}],
		bind : {
			store : '{clientSickTimeAccrualRulesList}'
		},
		flex : 1
	}, {
		xtype : 'client-clientsicktimeaccrualrulesform',
		region : 'south',
		url : 'clientSickTimeAccrualRulesController/saveOrUpdateClientSickTimeAccrualRules',
		flex : 1,
		maxHeight : 350,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClientSickTimeAccrual',
		reference : 'clientSickTimeAccrualRulesForm'
	}]
});