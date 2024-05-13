/**
 * this is the detail view of state min wage
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.stateminimumwages.StateMinimumWage', {
	extend : 'Ext.form.Panel',
	xtype : 'system-stateminimumwage',
	title : 'State Minimum Wages',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.system.stateminimumwages.StateMinimumWageModel', 'CapsPay.view.adminview.system.stateminimumwages.StateMinimumWageController', 'CapsPay.view.adminview.system.stateminimumwages.StateMinimumWageForm'],
	controller : 'system-stateminimumwage-viewctrl',
	viewModel : {
		type : 'system-stateminimumwage-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'stateMinimumWageGrid',
	formReference : 'stateMinimumWageForm',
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
		modelName : 'CapsPay.model.system.StateMinimumWage',
		region : 'center',
		reference : 'stateMinimumWageGrid',
		// titleText : 'State Minimum Wage',
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'State Minimum Wage Id',
			dataIndex : 'stateMinimumWageId',
			minWidth : 150,
			flex : 1,
			hidden : true
		}, {
			text : 'State Code',
			dataIndex : 'stateCode',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Loc Code',
			dataIndex : 'locationCode',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Location Id',
			dataIndex : 'locationId',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Hourly Min Wage - Non-Exempt',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'minimumWage',
			minWidth : 100,
			flex : 1,
			filterField : true
		},{
			text : 'Daily Min Wage - Exempt',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'dailyMinWageExempt',
			minWidth : 100,
			flex : 1,
			filterField : true
		},{
			text : 'Weekly Min Wage - Exempt',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'weeklyMinWageExempt',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
			minWidth : 120,
			flex : 1,
			filterField : true
		}],
		bind : {
			store : '{systemStateMinimumWage}'
		},
		flex : 1.5,
		split : true
	}, {
		xtype : 'system-stateminimumwageform',
		url : 'stateMinimumWageController/saveOrUpdateStateMinimumWage',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgStateMinWage',
		reference : 'stateMinimumWageForm'
	}

	]
});