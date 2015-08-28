/**
 * overtime long day detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.otlongdayrule.OTLongDayRule', {
	extend : 'Ext.container.Container',
	xtype : 'rules-otlongdayrule',
	title : 'OT Long Day Rules',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.rules.otlongdayrule.OTLongDayRuleController',
			'CapsPay.view.adminview.rules.otlongdayrule.OTLongDayRuleModel',
			'CapsPay.view.adminview.rules.otlongdayrule.OTLongDayRuleForm',
			'Ext.grid.Panel' ],
	controller : 'rules-otlongdayrule-viewctrl',
	viewModel : {
		type : 'rules-otlongdayrule-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'otLongDayRuleGrid',
	formReference : 'otLongDayRuleForm',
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
		modelName : 'CapsPay.model.rules.OTLongDayRule',
		reference : 'otLongDayRuleGrid',
		autoScroll : true,
//		titleText : 'Long Day Rules',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'idrule Long Day',
			width : 100,
			hidden : true,
			dataIndex : 'id'
		}, {
			text : 'Long Day Name',
			width:200,
			dataIndex : 'longDayName'
		}, {
			text : 'Description',
			flex : 1,
			dataIndex : 'description'
		}, {
			text : 'Update Count',
			width : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Is Active',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'isActive'
		}, {
			text : 'Number Of Hours',
			width : 150,
			align : 'center',
			dataIndex : 'numberOfHours'
		}, {
			text : 'Penalty Start Hours',
			width : 100,
			hidden : true,
			dataIndex : 'penaltyStartHours'
		}, {
			text : 'Elapsed Hours',
			width : 100,
			hidden : true,
			dataIndex : 'elapsedHours'
		}, {
			text : 'Include Travel',
			width : 100,
			hidden : true,
			dataIndex : 'includeTravel'
		}, {
			text : 'Replace Hours After Penalty',
			width : 100,
			align : 'center',
			hidden : true,
			dataIndex : 'replaceHoursAfterPenalty'
		}, {
			text : 'DetailIndex',
			width : 100,
			hidden : true,
			align : 'center',
			dataIndex : 'DetailIndex'
		} ],
		bind : {
			store : '{otLongDayRuleList}'
		},
		flex : 1
	}, {
		xtype : 'rules-otlongdayruleform',
		region : 'south',
		url : '',
		flex : 2,
		maxHeight : 500,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'otLongDayRuleForm'
	}

	]
});