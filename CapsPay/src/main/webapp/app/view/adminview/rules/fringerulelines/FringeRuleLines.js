/**
 * Admin's rules - Fringe Rule Lines view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLines', {
	extend : 'Ext.container.Container',
	xtype : 'rules-fringerulelines',
	title : 'Fringe Rule Lines',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesController', 'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesModel', 'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesForm'],
	controller : 'rules-fringerulelines-viewctrl',
	viewModel : {
		type : 'rules-fringerulelines-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'fringeRuleLinesGrid',
	formReference : 'fringeRuleLinesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		itemId : 'fringeRuleLinesGridItemId',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.rules.FringeRuleLines',
		reference : 'fringeRuleLinesGrid',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Fringe Rule',
			cls : 'tbLblCls',
			labelWidth : 80,
			labelSeparator : '',
			maxWidth : 450,
			width : '50%',
			emptyText : 'Select Fringe Rule',
			reference : 'gridFringeRuleCmb',
			valueField : 'fringeRuleId',
			displayField : 'fringeCode',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{fringeRuleList}'
			},
			listeners : {
				select : 'onFringeRuleSelect'
			}
		}],
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'FringeLineDetail Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeLineDetailId'
		}, {
			text : 'FringeLine Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeLineId'
		}, {
			text : 'FringeRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeRuleId'
		}, {
			text : 'FringeType Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeTypeId'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}, {
			text : 'Fringe Type',
			minWidth : 120,
			width : 120,
			flex : 1,
			dataIndex : 'fringeType'
		}, {
			text : 'Fringe Sub Type',
			minWidth : 130,
			width : 130,
			flex : 1,
			dataIndex : 'fringeSubType'
		},
		 {
			text : 'is401k',
			minWidth : 130,
			width : 130,
			flex : 1,
			dataIndex : 'is401k'
		},
		{
			text : 'Amount',
			minWidth : 100,
			width : 100,
			renderer : Ext.util.Format.numberRenderer('0.000000'),
			// flex : 1,
			dataIndex : 'amount'
		}, {
			text : 'Multiplier Code',
			minWidth : 120,
			width : 120,
			// flex : 1,
			dataIndex : 'multiplierCode'
		}, {
			text : 'Rounding Code',
			minWidth : 120,
			width : 120,
			// flex : 1,
			dataIndex : 'roundingCode'
		}, 
		{
			text : 'ER Match Max Percent',
			minWidth : 200,
			width : 200,
			// flex : 1,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			dataIndex : 'erMatchMaxPercent'
		}, 
		
		{
			text : 'Min Units',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			// flex : 1,
			dataIndex : 'minimumUnits'
		}, {
			text : 'Max Units',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			// flex : 1,
			dataIndex : 'maximumUnits'
		}, {
			text : 'Min Units Daily',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			// flex : 1,
			dataIndex : 'minimumUnitsDaily'
		}, {
			text : 'Max Units Daily',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			// flex : 1,
			dataIndex : 'maximumUnitsDaily'
		}, {
			text : 'Cap Daily',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capDaily'
		}, {
			text : 'Cap Episode',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capEpisode'
		}, {
			text : 'Cap Project',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capProject'
		}, {
			text : 'Cap Annual',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capAnnual'
		}, {
			text : 'Cap Annual Per Client',
			minWidth : 150,
			width : 150,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capAnnualPerClient'
		}, {
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'inUse',
			minWidth : 70,
			hidden : true,
			dataIndex : 'inUse'
		}, {
			text : 'Min Amt Daily',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'minAmtDaily'
		}, {
			text : 'Max Units Weekly',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer : Ext.util.Format.numberRenderer('0.0000'),
			// flex : 1,
			dataIndex : 'maxUnitsPerWeek'
		}],
		bind : {
			store : '{fringeRuleLinesList}'
		},
		flex : 1
	}, {
		xtype : 'rules-fringerulelinesform',
		region : 'south',
		url : 'fringeRuleLinesController/saveOrUpdateFringeRuleLines',
		flex : 4,
		maxHeight : 540,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'FrFringeRuleLines',
		reference : 'fringeRuleLinesForm'
	}]
});