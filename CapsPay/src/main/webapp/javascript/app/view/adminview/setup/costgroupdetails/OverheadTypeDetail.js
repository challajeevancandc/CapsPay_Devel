/**
 * Admin's setup - Cost group -> overhead type detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.OverheadTypeDetail', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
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
	
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.CostGroupDetail',
		reference : 'overheadTypeGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Category',
			valueField : 'categoryType',
			displayField : 'categoryTypeDescription',
			emptyText : 'Select Category...',
			reference : 'categoryCmb',
			queryMode : 'local',
			maxWidth : 300,
			labelWidth:80,
			width : '50%',
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{categoryList}'
			}

		} ],
		columns : [ {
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
			dataIndex : 'overheadType'
		}, {
			text : 'Description',
			minWidth : 350,
			dataIndex : 'description'
		}, {
			text : 'TK1',
			minWidth : 100,
			dataIndex : 'tk1'
		}, {
			text : 'TK2',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk2'
		}, {
			text : 'TK3',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk3'
		}, {
			text : 'TK4',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk4'
		}, {
			text : 'TK5',
			minWidth : 100,
			hidden : true,
			dataIndex : 'tk5'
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
			text : 'updateDateTime',
			minWidth : 130,
			hidden : true,
			flex : 1,
			renderer : Ext.util.Format.dateRenderer('Y-m-d'),
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{costGroupOverheadTypeList}'
		},
		flex : 1
	}, {
		xtype : 'customform',
		region : 'south',
		url : 'costGroupDetailsController/saveOrUpdateCostGroupOverheadType',
		flex : 1,
		maxHeight : 160,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'overheadTypeForm',
		layout : 'anchor',
		bodyPadding : 10,
		fieldDefaults :{
			labelSeparator : ''
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			anchor : '100%',
			maxWidth : 400,
			valueField : 'overheadType',
			displayField : 'overheadTypeDesc',
			allowBlank : false,
			queryMode : 'local',
			bind : {
				store : '{overheadTypeList}'
			},
			fieldLabel : 'Overhead Type',
			name : 'overheadType'
		}, {
			xtype : 'customtextfield',
			anchor : '100%',
			maxWidth : 200,
			fieldLabel : 'TK1',
			name : 'TK1'
		}, {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'displayfield',
				name : 'updateUser'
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
			} ]
		} ]
	}

	],
	
	listeners:{
		afterrender : 'onOverheadTypeViewRender'
	}
});