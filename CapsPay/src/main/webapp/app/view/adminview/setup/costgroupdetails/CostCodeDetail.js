/**
 * Admin's setup - Cost group -> Cost Code detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostCodeDetail', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.common.CustomForm'],
	xtype : 'costcodedetail',
	// added property to get the grid object and form dynamically
	gridReference : 'costCodeGrid',
	formReference : 'costCodeForm',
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
		selModel : {
			mode : 'MULTI'
		},
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.CostGroupDetail',
		reference : 'costCodeGrid',
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Cost Code Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'costCodeId'
		}, {
			text : 'Cost Group Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'costGroupId'
		}, {
			text : 'TK1',
			minWidth : 100,
			reference : 'costCodeTk1Column',
			dataIndex : 'tk1Value',
			filterField : true
		}, {
			text : 'TK2',
			minWidth : 100,
			hidden : true,
			reference : 'costCodeTk2Column',
			dataIndex : 'tk2Value'
		}, {
			text : 'TK3',
			minWidth : 100,
			hidden : true,
			reference : 'costCodeTk3Column',
			dataIndex : 'tk3Value'
		}, {
			text : 'TK4',
			minWidth : 100,
			hidden : true,
			reference : 'costCodeTk4Column',
			dataIndex : 'tk4Value'
		}, {
			text : 'TK5',
			minWidth : 100,
			hidden : true,
			reference : 'costCodeTk5Column',
			dataIndex : 'tk5Value'
		}, {
			text : 'Description',
			minWidth : 350,
			flex : 1,
			dataIndex : 'description',
			filterField : true
		}, {
			text : 'Category',
			minWidth : 100,
			dataIndex : 'categoryType',
			filterField : true
		}, {
			text : 'Acct Type',
			minWidth : 100,
			hidden : true,
			dataIndex : 'accountType'
		}, {
			text : 'Cost Group Detail Id',
			minWidth : 200,
			hidden : true,
			dataIndex : 'costGroupDetailId'
		}, {
			text : 'Category Type Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'categoryTypeId'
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
			store : '{costGroupCostCodeList}'
		},
		flex : 1
	}, {
		xtype : 'customform',
		region : 'south',
		url : 'costGroupDetailController/saveOrUpdateCostGroupCostCode',
		flex : 2,
		maxHeight : 210,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		isImportBtn : true,
		isExportBtn : true,
		permissionType : 'CcCostCode',
		reference : 'costCodeForm',
		layout : 'anchor',
		bodyPadding : 10,
		fieldDefaults : {
			labelSeparator : ''
		},
		items : [{
			xtype : 'container',
			margin : '0 0 5 0',
			layout : 'hbox',
			anchor : '100%',
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Cost Group Detail Id',
				hidden : true,
				name : 'costGroupDetailId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'TK1',
				reference : 'costCodeTk1Name',
				allowBlank : false,
				name : 'tk1Value',
				maxLength : 20,
				listeners : {
					specialkey : 'onTk1ValueEnterClick'
				}
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'CostcodeId',
				reference : 'costCodeIdField',
				allowBlank : false,
				name : 'costCodeId'
			}, {
				xtype : 'button',
				text : 'Search',
				handler : 'openCostCodeSearchWin'

			}]
		}, {
			xtype : 'customtextfield',
			anchor : '100%',
			maxWidth : 400,
			fieldLabel : 'Description',
			reference : 'descriptionField',
			allowBlank : false,
			name : 'description'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			forceSelection : true,
			anchor : '100%',
			maxWidth : 400,
			valueField : 'categoryTypeId',
			displayField : 'description',
			queryMode : 'local',
			allowBlank : false,
			bind : {
				store : '{categoryTypeComboList}'
			},
			fieldLabel : 'Category',
			reference : 'categoryTypeField',
			name : 'categoryTypeId'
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
	}],
	listeners : {
		afterrender : 'onCategoryTypeViewRender'
	}
});