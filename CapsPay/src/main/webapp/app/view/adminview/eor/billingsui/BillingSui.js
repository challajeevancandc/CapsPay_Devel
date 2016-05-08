/**
 * Eor - Billing SUI detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.billingsui.BillingSui', {
	extend : 'Ext.container.Container',
	xtype : 'eor-billingsui',
	title : 'EOR SUI',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.eor.billingsui.BillingSuiModel',
			'CapsPay.view.adminview.eor.billingsui.BillingSuiController',
			'CapsPay.view.adminview.eor.billingsui.BillingSuiForm' ],
	controller : 'eor-billingsui-viewctrl',
	viewModel : {
		type : 'eor-billingsui-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'billingSuiGrid',
	formReference : 'billingSuiForm',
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
		modelName : 'CapsPay.model.eor.BillingSui',
		reference : 'billingSuiGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Year',
			cls : 'tbLblCls',
			valueField : 'year',
			displayField : 'year',
			emptyText : 'Enter year...',
			reference : 'billingSuiYearCombo',
			queryMode : 'local',
			width : '60%',
			labelSeparator : '',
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
			text : 'Billing Sui Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'billingSuiId'
		}, {
			text : 'State',
			minWidth : 100,
			dataIndex : 'state',
			filterField : true
		}, {
			text : 'Rate',
			minWidth : 150,
			dataIndex : 'rate',
			renderer : function(value){
				if(value != null)
				return parseFloat(value).toFixed(6);
			},
			filterField : true
		}, {
			text : 'Year',
			minWidth : 100,
			dataIndex : 'year',
			filterField : true
		}, {
			text : 'Effective Date',
			minWidth : 120,
			flex : 1,
			dataIndex : 'effectiveDate',
			filterField : true
		}, {
			text : 'Include Other States',
			minWidth : 150,
			flex : 1,
			dataIndex : 'includeOtherStateSuiWagesInYtd',
			filterField : true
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
			store : '{billingSuiList}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'eor-billingsuiform',
		url : 'billingSuiController/saveOrUpdateBillingSui',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isExportBtn : true,
		isImportBtn : true,
		permissionType : 'ClientSui',
//		permissionType : 'ClClientSui',
		reference : 'billingSuiForm'
	}

	],
	listeners:{
		afterrender : 'onYearViewRender'
	}
});