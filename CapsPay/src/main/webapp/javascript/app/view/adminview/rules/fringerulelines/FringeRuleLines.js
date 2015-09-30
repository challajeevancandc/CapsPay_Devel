/**
 * Admin's rules - Fringe Rule Lines view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLines', {
	extend : 'Ext.container.Container',
	xtype : 'rules-fringerulelines',
	title : 'Fringe Rule Lines',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesController',
			'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesModel',
			'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesForm' ],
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
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.rules.FringeRuleLines',
		reference : 'fringeRuleLinesGrid',
		tbar : [ {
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
			}
		// listeners : {
		// select : 'onFringeRuleSelect'
		// }
		}],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Id frFringeLineDetail',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'id'
		}, {
			text : 'idfrFringeLine',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idfrFringeLine'
		}, {
			text : 'idfrFringeRule',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'fringeRuleId'
		}, {
			text : 'idfrFringeType',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'idfrFringeType'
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
		}, {
			text : 'Amount',
			minWidth : 100,
			width : 100,
//			 flex : 1,
			dataIndex : 'amount'
		}, {
			text : 'Multiplier Code',
			minWidth : 120,
			width : 120,
			// flex : 1,
			dataIndex : 'multiplierCode'
		},{
			text : 'Rounding Code',
			minWidth : 120,
			width : 120,
			// flex : 1,
			dataIndex : 'roundingCode'
		},{
			text : 'Min Units',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'minUnits'
		},{
			text : 'Max Units',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'maxUnits'
		},{
			text : 'Max Units Daily',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'maxUnitsDaily'
		},{
			text : 'Cap Daily',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'capDaily'
		},{
			text : 'Cap Episode',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'capEpisode'
		},{
			text : 'Cap Project',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'capProject'
		},{
			text : 'Cap Annual',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'capAnnual'
		},{
			text : 'Tk1 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk1Val'
		},{
			text : 'Tk2 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk2Val'
		},{
			text : 'Tk3 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk3Val'
		},{
			text : 'Tk4 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk4Val'
		},{
			text : 'Tk5 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk5Val'
		},{
			text : 'Tk6 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk6Val'
		},{
			text : 'Tk7 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk7Val'
		},{
			text : 'Tk8 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk8Val'
		},{
			text : 'Tk9 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk9Val'
		},{
			text : 'Tk10 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			// flex : 1,
			dataIndex : 'tk10Val'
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
		reference : 'fringeRuleLinesForm'
	} ]
});