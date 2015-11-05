/**
 * Admin's rules - Change Of Day view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.changeofday.ChangeOfDay', {
	extend : 'Ext.container.Container',
	xtype : 'rules-changeofday',
	title : 'Change Of Day Rule',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.changeofday.ChangeOfDayController',
			'CapsPay.view.adminview.rules.changeofday.ChangeOfDayModel',
			'CapsPay.view.adminview.rules.changeofday.ChangeOfDayForm' ],
	controller : 'rules-changeofday-viewctrl',
	viewModel : {
		type : 'rules-changeofday-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'changeOfDayGrid',
	formReference : 'changeOfDayForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.rules.ChangeOfDay',
		reference : 'changeOfDayGrid',
//		titleText : 'Change Of Day Rule',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'ChangeOfDayRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'changeOfDayRuleId'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Rule Name',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'ruleName'
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'Active',
			minWidth : 200,
			hidden:true,
			// flex : 1,
			dataIndex : 'isActive'
		},{
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		} ],
		bind : {
			store : '{changeOfDayList}'
		},
		flex : 1
	}, {
		xtype : 'rules-changeofdayform',
		region : 'south',
		url : 'changeOfDayController/saveOrUpdateChangeOfDay',
		flex : 2,
		maxHeight : 410,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'HgChangeOfDay',
		reference : 'changeOfDayForm'
	} ]
});