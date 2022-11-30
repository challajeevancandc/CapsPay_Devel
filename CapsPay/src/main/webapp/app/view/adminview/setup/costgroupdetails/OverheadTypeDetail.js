/**
 * Admin's setup - Cost group -> overhead type detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.OverheadTypeDetail', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.common.CustomForm'],
	xtype : 'overheadtypedetail',
	// added property to get the grid object and form dynamically
	gridReference : 'overheadTypeGrid',
	formReference : 'overheadTypeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},

	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.CostGroupOverHead',
		reference : 'overheadTypeGrid',
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			forceSelection : true,
			fieldLabel : 'Category',
			valueField : 'categoryTypeId',
			displayField : 'description',
			emptyText : 'Select Category...',
			reference : 'overheadCategoryTypeCmb',
			queryMode : 'local',
			maxWidth : 300,
			labelWidth : 80,
			width : '50%',
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{categoryTypeComboListByCostGroup}'
			},
			listeners : {
				select : 'onOverheadCategorySelect'
			}

		}],
		selModel : {
			mode : 'MULTI'
		},
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Cost Overhead Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'costGroupOverheadTypeId'
		}, {
			text : 'Overhead Type',
			minWidth : 200,
			dataIndex : 'overheadType',
			filterField : true
		}, {
			text : 'Description',
			minWidth : 350,
			dataIndex : 'overheadDescription',
			filterField : true
		}, {
			text : 'TK1',
			minWidth : 100,
			reference : 'overheadTypeTk1Column',
			dataIndex : 'tk1Value',
			filterField : true
		}, {
			text : 'TK2',
			minWidth : 100,
			hidden : true,
			reference : 'overheadTypeTk2Column',
			dataIndex : 'tk2Value'
		}, {
			text : 'TK3',
			minWidth : 100,
			hidden : true,
			reference : 'overheadTypeTk3Column',
			dataIndex : 'tk3Value'
		}, {
			text : 'TK4',
			minWidth : 100,
			hidden : true,
			reference : 'overheadTypeTk4Column',
			dataIndex : 'tk4Value'
		}, {
			text : 'TK5',
			minWidth : 100,
			hidden : true,
			reference : 'overheadTypeTk5Column',
			dataIndex : 'tk5Value'
		}, {
			text : 'Cost Group Id',
			minWidth : 150,
			hidden : true,
			dataIndex : 'costGroupId'
		}, {
			text : 'Overhead Type Id',
			minWidth : 130,
			hidden : true,
			dataIndex : 'overheadTypeId'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			// renderer : Ext.util.Format.dateRenderer('Y-m-d'),
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		}],
		bind : {
			store : '{costGroupOverheadTypeList}'
		},
		flex : 1
	}, {
		xtype : 'customform',
		region : 'south',
		url : 'costGroupDetailController/saveOrUpdateCostGroupOverheadType',
		flex : 1,
		maxHeight : 160,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		isImportBtn : true,
		isExportBtn : true,
		permissionType : 'CcCostCode',
		reference : 'overheadTypeForm',
		layout : 'anchor',
		bodyPadding : 10,
		fieldDefaults : {
			labelSeparator : ''
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Cost Group OverHead Id',
			hidden : true,
			name : 'costGroupOverheadTypeId',
			anchor : '70%'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount',
			anchor : '70%'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			forceSelection : true,
			anchor : '100%',
			maxWidth : 400,
			valueField : 'overheadTypeId',
			displayField : 'description',
			allowBlank : false,
			queryMode : 'local',
			bind : {
				store : '{overheadTypeComboList}'
			},
			reference : 'overheadTypeCmb',
			fieldLabel : 'Overhead Type',
			name : 'overheadTypeId'
		}, {
			xtype : 'customtextfield',
			anchor : '100%',
			maxWidth : 200,
			maxLength : 20,
			fieldLabel : 'TK1',
			reference : 'overheadTypeTk1Name',
			name : 'tk1Value'
		}, {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'displayfield',
				name : 'userId'
			}, {
				xtype : 'displayfield',
				labelSeparator : '',
				margin : '0 0 0 10',
				labelWidth : 15,
				fieldLabel : ' @ '
			}, {
				xtype : 'displayfield',
				margin : '0 0 0 10',
				name : 'updateDatetime'
			}]
		}]
	}

	],
	listeners : {
		afterrender : 'onOverheadTypeViewRender'
	}
});