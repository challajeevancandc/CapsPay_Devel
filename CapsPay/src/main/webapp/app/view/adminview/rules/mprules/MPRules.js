/*
 * Meal Penalty rules detail view 
 * @author kshahu
 * */

Ext.define('CapsPay.view.adminview.rules.mprules.MPRules', {
	extend : 'Ext.container.Container',
	xtype : 'rules-mprules',
	title : 'Meal Penalty Rules',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.rules.mprules.MPRulesController',
			'CapsPay.view.adminview.rules.mprules.MPRulesModel',
			'CapsPay.view.adminview.rules.mprules.MPRulesForm',
			'CapsPay.store.MpRuleInterval',
			'Ext.grid.Panel', 'Ext.grid.filters.Filters',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'rules-mprules-viewctrl',
	viewModel : {
		type : 'rules-mprules-viewmodel'
	},
	// plugins: 'responsive',
	//added property to get the grid object and form dynamically
	gridReference : 'mpRulesGrid',
	formReference : 'mpRulesForm',
	//End
	layout : {
		type : 'border'
		//align : 'stretch',
		//pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.rules.MPRules',
		reference : 'mpRulesGrid',
//		titleText : 'Meal Penalties',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Meal Penalty Id',
			width : 100,
			hidden : true,
			dataIndex : 'mpRuleId'
		}, {
			text : 'Update Count',
			width : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Mp Name',
			flex : 1,
			dataIndex : 'mpName',
			filterField : true
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'MP Rule Num',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'mpRuleNum',
			filterField : true
		} ],
		bind : {
			store : '{mpRulesList}'
		}
		//flex : 1
	}, {
		xtype : 'rules-mprulesform',
		region : 'south',
		 responsiveConfig: {
             'height < 800': {
            	 maxHeight : 500,
            	 flex : 5
             },

             'height >= 800': {
            	 maxHeight : 700
            	// flex : 5
             }
         },
		//flex : 5,
		url : 'mpRulesController/saveOrUpdateMpRule',
		//maxHeight : 520,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgMealPenaltyAssignment',
		reference : 'mpRulesForm'
	}

	]
});