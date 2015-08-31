/**
 * this is the detail view of state min wage
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.stateminwages.StateMinWageDetail', {
	extend : 'Ext.container.Container',
	xtype : 'system-stateminwagedetail',
	title : 'State Minimum Wages',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.stateminwages.StateMinWageDetailModel',
			'CapsPay.view.adminview.system.stateminwages.StateMinWageDetailController',
			'CapsPay.view.adminview.system.stateminwages.StateMinWageForm' ],
	controller : 'system-stateminwage-viewctrl',
	viewModel : {
		type : 'system-stateminwage-viewmodel'
	},
	//added property to get the grid object and form dynamically
	gridReference : 'stateMinWageGrid',
	formReference : 'stateMinWageForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.system.StateMinWage',
		region : 'center',
		reference : 'stateMinWageGrid',
		//titleText : 'State Minimum Wage',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idstate Min Wage',
			dataIndex : 'id',
			minWidth : 150,
			flex : 1,
			hidden : true
		}, {
			text : 'State Code',
			dataIndex : 'stateCode',
			minWidth : 100,
			flex : 1
		}, {
			text : 'Loc Code',
			dataIndex : 'locCode',
			minWidth : 100,
			flex : 1
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Idlocation',
			dataIndex : 'idlocation',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Min Wage',
			dataIndex : 'minWage',
			minWidth : 100,
			flex : 1
		}, {
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
			minWidth : 120,
			flex : 1
		} ],
		bind : {
			store : '{systemStateMinWages}'
		},
		flex : 1.5,
		split : true,
		listeners : {
			itemclick : 'onStateMinWageSelect'
		}
	}, {
		xtype : 'system-stateminwageform',
		url : '',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'stateMinWageForm'
	}

	]
});