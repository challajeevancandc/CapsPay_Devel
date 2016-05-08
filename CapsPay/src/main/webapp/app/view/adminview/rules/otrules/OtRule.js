Ext.define('CapsPay.view.adminview.rules.otrules.OtRule', {
	extend : 'Ext.container.Container',
	xtype : 'rules-otrules',
	title : 'OT Rules',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.rules.otrules.OtRuleController',
			'CapsPay.view.adminview.rules.otrules.OtRuleModel',
			'CapsPay.view.adminview.rules.otrules.OtRuleForm', 'Ext.grid.Panel',
			'Ext.grid.filters.Filters', 'CapsPay.view.common.CustomGrid' ],
	controller : 'rules-otrules-viewctrl',
	viewModel : {
		type : 'rules-otrules-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'otRulesGrid',
	formReference : 'otRulesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		modelName : 'CapsPay.model.rules.OtRule', 
//		titleText : 'Overtime Rule',
		reference : 'otRulesGrid',
		listeners: {
			rowclick: function() {
				
			}
		},
		columns : [ {
			xtype : 'rownumberer',
			width : 60
		}, {
			text : 'Ot Rule Id',
			flex : 1,
			hidden : true,
			dataIndex : 'otRuleId'
		}, {
			text : 'Update Count',
			flex : 1,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Rule Name',
			flex : 1,
			dataIndex : 'ruleName',
			filterField:true
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'description',
			filterField:true
		}, {
			text : 'Standard',
			width : 100,
			align : 'center',
			hidden : true,
			dataIndex : 'isStandardRule'
		}, {
			text : 'Active',
			width : 100,
			align : 'center',
			dataIndex : 'isActive',
			filterField:{
				xtype:'combobox',
				store : [
					['=0', '0'],
					['=1', '1']
				]
			}
		} ],
		bind : {
			store : '{otRuleList}'
		},
		flex : 1
	}, {
		xtype : 'rules-otrulesform',
		region : 'south',
		 plugins: 'responsive',
		 responsiveConfig: {
             'height < 768': {
            	 maxHeight : 500
             },

             'height >= 800': {
            	 maxHeight : 600
             }
         },
		url : 'otRulesController/saveOrUpdateOtRule',
//		flex : 4,
		//maxHeight : 500,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgRuleOvertime',
		reference : 'otRulesForm'
	}

	]
});