/**
 * Admin's rules - Night Premium view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremium.NightPremium', {
	extend : 'Ext.container.Container',
	xtype : 'rules-nightpremium',
	title : 'Night Premium',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.nightpremium.NightPremiumController',
			'CapsPay.view.adminview.rules.nightpremium.NightPremiumModel',
			'CapsPay.view.adminview.rules.nightpremium.NightPremiumForm' ],
	controller : 'rules-nightpremium-viewctrl',
	viewModel : {
		type : 'rules-nightpremium-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'nightPremiumGrid',
	formReference : 'nightPremiumForm',
	//End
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
		modelName : 'CapsPay.model.rules.NightPremium',
		reference : 'nightPremiumGrid',
		//titleText : 'Night Premium',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'NightPremium Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'nightPremiumId'
		}, {
			text : 'Np Name',
			minWidth : 200,
			//flex : 1,
			dataIndex : 'nightPremiumName'
		}, {
			text : 'Description',
			minWidth : 400,
			flex : 1,
			dataIndex : 'description'
		}, {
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
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{nightPremiumList}'
		},
		flex : 1
	}, {
		xtype : 'rules-nightpremiumform',
		region : 'south',
		url : 'nightPremiumController/saveOrUpdateNightPremium',
		flex : 1,
		maxHeight : 200,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'HgNightPremium',
		reference : 'nightPremiumForm'
	} ]
});