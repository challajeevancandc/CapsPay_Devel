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
		reference : 'overheadTypeGrid',
		tbar : [ {
			xtype : 'combo',
			fieldLabel : 'Category',
			valueField : 'catType',
			displayField : 'catTypeDes',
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

		}, {
			xtype : 'tbseparator'
		} ],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'IdCost Overhead',
			hidden : true,
			minWidth : 100,
			dataIndex : 'id'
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
			text : 'IdCost Group',
			minWidth : 150,
			hidden : true,
			dataIndex : 'idCostGroup'
		}, {
			text : 'IdOverhead Type',
			minWidth : 130,
			hidden : true,
			dataIndex : 'idOverheadType'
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
			dataIndex : 'updateDateTime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupOverheadTypeList}'
		},
		flex : 1
	}, {
		xtype : 'customform',
		region : 'south',
		url : 'overheadTypeController/saveOrUpdateOverheadType',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		reference : 'overheadTypeForm',
		layout : 'anchor',
		bodyPadding : 10,
		items : [ {
			xtype : 'combo',
			anchor : '100%',
			maxWidth : 400,
			valueField : 'overheadType',
			displayField : 'overheadTypeDesc',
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
			anchor : '100%',
			maxWidth : 500,
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				name : 'updateUser'
			}, {
				xtype : 'tbspacer',
				width : 50
			}, {
				xtype : 'label',
				text : ' @ '
			}, {
				xtype : 'tbspacer',
				width : 5
			}, {
				xtype : 'displayfield',
				fieldLabel : '',
				name : 'updateDatetime'
			} ]
		} ]
	}

	],
	
	listeners:{
		afterrender : 'onOverheadTypeViewRender'
	}
});