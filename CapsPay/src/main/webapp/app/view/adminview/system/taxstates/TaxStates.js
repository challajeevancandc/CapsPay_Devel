Ext.define('CapsPay.view.adminview.system.taxstates.TaxStates', {
	extend : 'Ext.form.Panel',
	xtype : 'system-taxstates',
	title : 'TaxStates',
	requires : ['Ext.container.Container', 'Ext.form.Panel', 'CapsPay.view.adminview.system.taxstates.TaxStatesModel', 'CapsPay.view.adminview.system.taxstates.TaxStatesController','Ext.grid.plugin.CellEditing', 'CapsPay.view.adminview.system.taxstates.TaxStatesForm','CapsPay.view.common.CustomForm'],
	controller : 'system-taxstates-viewctrl',
	viewModel : {
		type : 'system-taxstates-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'taxStatesGrid',
	formReference : 'taxStatesForm',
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
		modelName : 'CapsPay.model.system.TaxStates',
		region : 'center',
		reference : 'taxStatesGrid',
		columns : [{
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'TaxState Id',
			dataIndex : 'taxStateId',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'State Code',
			dataIndex : 'state',
			minWidth : 200,
			flex : 1,
			filterField : true
		}, {
			text : 'State Name',
			dataIndex : 'name',
			minWidth : 400,
			flex : 1,
			filterField : true
		}, {
			text : 'State Num',
			dataIndex : 'stateNum',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Default Fed w4',
			dataIndex : 'isDefaultFedW4',
			minWidth : 180,
			flex : 1,
			filterField : true
		}, {
			text : 'Non discretionary',
			dataIndex : 'isNondiscretionary',
			hidden : true,
			minWidth : 200,
			flex : 1,
			filterField : true
		}, {
			text : 'Affects MPRule',
			dataIndex : 'isAffectsMpRule',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'Affects OTRule',
			dataIndex : 'isAffectsOTRule',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'Update User',
			dataIndex : 'updateUser',
			hidden : true,
			minWidth : 100,
			flex : 1
		}, {
			text : 'Update DateTime',
			dataIndex : 'updateDatetime',
			flex : 1,
			hidden : true,
			minWidth : 150
		}],
		bind : {
			store : '{systemTaxStates}'
		},
	}, {
		xtype : 'system-taxstatesForm',
		url : 'taxstatesController/saveOrUpdateTaxstate',
		region : 'south',
		flex : 1.7,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : '',
		reference : 'taxStatesForm'
	}],
	listeners : {
		afterrender : 'afterViewRender'
	}
});
