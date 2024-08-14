/**
 * Admin's client - Client Employee Sick Time Accrual view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.client.clientemployeesicktimeaccrual.ClientEmployeeSickTimeAccrual', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientemployeesicktimeaccrual',
	title : 'Client Employee Sick Time Accrual',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.client.clientemployeesicktimeaccrual.ClientEmployeeSickTimeAccrualController', 'CapsPay.view.adminview.client.clientemployeesicktimeaccrual.ClientEmployeeSickTimeAccrualModel',
			'CapsPay.view.adminview.client.clientemployeesicktimeaccrual.ClientEmployeeSickTimeAccrualForm'],
	controller : 'client-clientemployeesicktimeaccrual-viewctrl',
	viewModel : {
		type : 'client-clientemployeesicktimeaccrual-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'clientEmployeeSickTimeAccrualGrid',
	formReference : 'clientEmployeeSickTimeAccrualForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.client.ClientEmployeeSickTimeAccrual',
		reference : 'clientEmployeeSickTimeAccrualGrid',
		columns : [{
			xtype : 'rownumberer',
			resizable : true
		},{
			text : 'ClientEmployeeSickTimeAccrual Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'clientEmployeeSickTimeAccrualId'
		}, {
			text : 'SickTimeAccrualRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'sickTimeAccrualRuleId'
		}, {
			text : 'Last Name',
			minWidth : 250,
			dataIndex : 'lastName',
			filterField : true
		}, {
			text : 'First Name',
			minWidth : 250,
			dataIndex : 'firstName',
			filterField : true
		}, {
			text : 'SSN',
			minWidth : 150,
			dataIndex : 'ssn',
			filterField : true
		}, {
			text : 'Rule Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'ruleName',
			filterField : true
		}, {
			text : 'Max Accrual Per Year',
			minWidth : 150,
			dataIndex : 'maximumAccrualPerYear',
			filterField : true
		}, {
			text : 'Available Balance Cap',
			minWidth : 110,
			hidden : true,
			dataIndex : 'availableBalanceCap'
		}, {
			text : 'Front Load Hours',
			minWidth : 110,
			hidden : true,
			dataIndex : 'frontLoadHours'
		}],
		bind : {
			store : '{clientEmployeeSickTimeAccrualList}'
		},
		flex : 1
	}, {
		xtype : 'client-clientemployeesicktimeaccrualform',
		region : 'south',
		url : 'clientEmployeeSickTimeAccrualController/saveOrUpdateClientEmployeeSickTimeAccrual',
		flex : 1,
		maxHeight : 350,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClientEmployeeSickTimeAccrual',
		reference : 'clientEmployeeSickTimeAccrualForm'
	}]
});