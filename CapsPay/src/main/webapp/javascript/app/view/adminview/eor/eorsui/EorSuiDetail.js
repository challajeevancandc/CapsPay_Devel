/**
 * Eor - Eor SUI detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eorsui.EorSuiDetail', {
	extend : 'Ext.container.Container',
	xtype : 'eor-suidetail',
	title : 'EOR SUI',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.eor.eorsui.EorSuiDetailModel',
			'CapsPay.view.adminview.eor.eorsui.EorSuiDetailController',
			'CapsPay.view.adminview.eor.eorsui.EorSuiForm' ],
	controller : 'eor-suidetail-viewctrl',
	viewModel : {
		type : 'eor-suidetail-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'eorSuiGrid',
	formReference : 'eorSuiForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},

	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.eor.EorSui',
		reference : 'eorSuiGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Year',
			cls : 'tbLblCls',
			valueField : 'year',
			displayField : 'year',
			emptyText : 'Select year...',
			reference : 'gridEorSuiYearCmb',
			queryMode : 'local',
			labelSeparator : '',
//			name:'year',
			width : '60%',
			labelWidth : 50,
			maxWidth : 200,
			editable : true,
			maxLength : 4,
			bind : {
				store : '{yearList}'
			},
			listeners : {
				select : 'onYearSelect'
			}

		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Ideor Sui',
			minWidth : 100,
			hidden : true,
			dataIndex : 'id'
		}, {
			text : 'State',
			minWidth : 100,
			dataIndex : 'state'
		}, {
			text : 'Rate',
			minWidth : 150,
			dataIndex : 'rate'
		}, {
			text : 'Year',
			minWidth : 100,
			dataIndex : 'year'
		}, {
			text : 'Effective Date',
			minWidth : 120,
			flex : 1,
			dataIndex : 'effectiveDate'
		}, {
			text : 'Include Other States',
			minWidth : 150,
			flex : 1,
			dataIndex : 'includeOtherStateSuiWagesInYtd'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Update User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'Update DateTime',
			minWidth : 150,
			hidden : true,
			dataIndex : 'updateDatetime',
			flex : 1
		}

		],
		region : 'center',
		bind : {
			store : '{eorSuiList}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'eor-suiform',
		url : 'eorSUIController/saveOrUpdateEorSUI',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isExportBtn : true,
		isImportBtn : true,
		reference : 'eorSuiForm'
	}

	],
	listeners:{
		afterrender : 'onYearViewRender'
	}
});