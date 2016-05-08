/**
 * Eor - Eor SUI detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eorsui.EorSui', {
	extend : 'Ext.container.Container',
	xtype : 'eor-sui',
	title : 'EOR SUI',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.eor.eorsui.EorSuiModel',
			'CapsPay.view.adminview.eor.eorsui.EorSuiController',
			'CapsPay.view.adminview.eor.eorsui.EorSuiForm' ],
	controller : 'eor-sui-viewctrl',
	viewModel : {
		type : 'eor-sui-viewmodel'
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
		enableGridFilter : true,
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
			emptyText : 'Enter year...',
			reference : 'eorSuiYearCombo',
			queryMode : 'local',
			labelSeparator : '',
			width : '60%',
			labelWidth : 50,
			maxWidth : 150,
			editable : true,
			minLength : 4,
			maxLength : 4,
			hideTrigger : true,
			enableKeyEvents : true,
			vtype : 'numberOnly',
			vtypeText : 'Number only',
			bind : {
				store : '{yearComboList}'
			},
			listeners : {
				select : 'onYearSelect',
				specialkey : 'onYearEnter',
				keyup : 'onKeyUp'
			},
			name : 'year'
		} ],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 45,
			resizable : true
		}, {
			text : 'Eor Sui Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'eorSuiId'
		}, {
			text : 'State',
			minWidth : 100,
			filterField : true,
			dataIndex : 'state'
		}, {
			text : 'Rate',
			minWidth : 150,
			dataIndex : 'rate',
			filterField : true,
			renderer : function(value){
				if(value != null)
				return parseFloat(value).toFixed(6);
			}
		}, {
			text : 'Year',
			minWidth : 100,
			filterField : true,
			dataIndex : 'year'
		}, {
			text : 'Effective Date',
			minWidth : 120,
			flex : 1,
			filterField : true,
			dataIndex : 'effectiveDate'
		}, {
			text : 'Include Other States',
			minWidth : 150,
			flex : 1,
			filterField : true,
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
		permissionType : 'AaEorSui',
		reference : 'eorSuiForm'
	}

	],
	listeners:{
		afterrender : 'onYearViewRender'
	}
});