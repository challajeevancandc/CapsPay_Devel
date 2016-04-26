/**
 * Consec Day Pay Band detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBand', {
	extend : 'Ext.container.Container',
	xtype : 'rules-consecdaypayband',
	title : 'Consecutive Day Pay Bands',
	requires : [ 'Ext.container.Container',
	        'CapsPay.store.PayCode',
	        'CapsPay.store.PayRate',
			'CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBandController',
			'CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBandModel',
			'CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBandForm',
			'Ext.grid.Panel' ],
	controller : 'rules-consecdaypayband-viewctrl',
	viewModel : {
		type : 'rules-consecdaypayband-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'consecDayPayBandGrid',
	formReference : 'consecDayPayBandForm',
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
		modelName : 'CapsPay.model.rules.ConsecDayPayBand',
		reference : 'consecDayPayBandGrid',
		autoScroll : true,
		//titleText : 'Long Day Rules',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Rule Name',
			flex : 1,
			dataIndex : 'payBandName'
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'ConsecDayPayBand Id',
			width : 100,
			hidden : true,
			dataIndex : 'consecutiveDayPayBandId'
		}, {
			text : 'Update Count',
			width : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Is Active',
			width : 100,
			align : 'center',
			dataIndex : 'isActive'
		}, {
			text : 'DetailIndex',
			width : 100,
			align : 'center',
			hidden : true,
			dataIndex : 'detailIndex'
		} ],
		bind : {
			store : '{consecDayPayBandList}'
		},
		flex : 1
	}, {
		xtype : 'rules-consecdaypaybandform',
		region : 'south',
		url : 'consecDayPayBandController/saveOrUpdateConsecDayPayBand',
		flex : 2,
		maxHeight : 400,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgConsecDayPayBand',
		reference : 'consecDayPayBandForm'
	}

	]
});