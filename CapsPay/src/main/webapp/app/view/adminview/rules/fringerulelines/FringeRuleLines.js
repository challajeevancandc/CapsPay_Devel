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
			},
		 	listeners : {
		 		select : 'onFringeRuleSelect'
		 	}
		}],
		columns : [ {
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
		}, {
			text : 'Amount',
			minWidth : 100,
			width : 100,
			renderer:  Ext.util.Format.numberRenderer('0.000000'),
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
			renderer:  Ext.util.Format.numberRenderer('0.0000'),
			// flex : 1,
			dataIndex : 'minimumUnits'
		},{
			text : 'Max Units',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.0000'),
			// flex : 1,
			dataIndex : 'maximumUnits'
		},{
			text : 'Max Units Daily',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.0000'),
			// flex : 1,
			dataIndex : 'maximumUnitsDaily'
		},{
			text : 'Cap Daily',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capDaily'
		},{
			text : 'Cap Episode',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capEpisode'
		},{
			text : 'Cap Project',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capProject'
		},{
			text : 'Cap Annual',
			minWidth : 80,
			width : 90,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capAnnual'
		},
		{
			text : 'Cap Annual Per Client',
			minWidth : 150,
			width : 150,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			// flex : 1,
			dataIndex : 'capAnnualPerClient'
		},{
			text : 'Tk1 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk1Column',
			dataIndex : 'tk1Value'
		},{
			text : 'Tk2 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk2Column',
			dataIndex : 'tk2Value'
		},{
			text : 'Tk3 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk3Column',
			dataIndex : 'tk3Value'
		},{
			text : 'Tk4 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk4Column',
			dataIndex : 'tk4Value'
		},{
			text : 'Tk5 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk5Column',
			dataIndex : 'tk5Value'
		},{
			text : 'Tk6 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk6Column',
			dataIndex : 'tk6Value'
		},{
			text : 'Tk7 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk7Column',
			dataIndex : 'tk7Value'
		},{
			text : 'Tk8 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk8Column',
			dataIndex : 'tk8Value'
		},{
			text : 'Tk9 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk9Column',
			dataIndex : 'tk9Value'
		},{
			text : 'Tk10 Val',
			minWidth : 80,
			width : 90,
			hidden : true,
			reference : 'tk10Column',
			dataIndex : 'tk10Value'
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
		permissionType : 'FrFringeRuleLines',
		reference : 'fringeRuleLinesForm'
	} ],
	listeners : {
		afterrender : 'renderTrackingKeysField'
	}
});