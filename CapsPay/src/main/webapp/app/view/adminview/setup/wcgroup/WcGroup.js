/**
 * Admin's setup - W/C Group detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroup.WcGroup', {
	extend : 'Ext.container.Container',
	xtype : 'setup-wcgroup',
	title : 'W/C Group',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.wcgroup.WcGroupController',
			'CapsPay.view.adminview.setup.wcgroup.WcGroupModel',
			'CapsPay.view.adminview.setup.wcgroup.WcGroupForm' ],
	controller : 'setup-wcgroup-viewctrl',
	viewModel : {
		type : 'setup-wcgroup-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'wcGroupGrid',
	formReference : 'wcGroupForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.WcGroup',
		reference  : 'wcGroupGrid',
		columns : [ {
			xtype : 'rownumberer',
			resizable : true,
			minWidth : 45
		}, {
			text : 'WC Group Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'wcGroupId'
		}, {
			text : 'Wc Group',
			minWidth : 200,
			flex : 1,
			dataIndex : 'wcGroup',
			filterField : true 
		}, {
			text : 'Description',
			minWidth : 350,
			flex : 1,
			dataIndex : 'description',
			filterField : true 
		}, {
			text : 'Rev Gl Acct',
			minWidth : 200,
			flex : 1,
			dataIndex : 'revenueGlAccount',
			filterField : true 
		}, {
			text : 'Exp Ratio',
			minWidth : 200,
			flex : 1,
			dataIndex : 'expenseRatio',
			filterField : true,
			renderer : function(value){
				if(value != undefined && value != null){
					return parseFloat(value).toFixed(4);
				}
			}
		}, {
			text : 'Is Ot Premium',
			minWidth : 130,
			flex : 1,
			dataIndex : 'isOtPremium',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		}, {
			text : 'Is Exclude Corp',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'isExcludeCorp'
		}, {
			text : 'Is Active',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'isActive'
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
			//renderer : Ext.util.Format.dateRenderer('Y-m-d'),
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupWcGroupList}'
		},
		flex : 1
	}, {
		xtype : 'setup-wcgroupform',
		region : 'south',
		url : 'wcGroupController/saveOrUpdateWcGroup',
		permissionType : 'CfWcGroup',
		flex : 2,
		maxHeight : 250,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'CfWcGroup',
		reference : 'wcGroupForm'
	}

	]
});