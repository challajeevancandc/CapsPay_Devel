/**
* system's W/c Type details
* @author svangara
*/

Ext.define('CapsPay.view.system.wctypes.WcTypeDetail',{
	extend : 'Ext.container.Container',
	xtype : 'system-wctypedetail',
	title : 'Workers Comp',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.system.wctypes.WcTypeDetailModel',
			'CapsPay.view.system.wctypes.WcTypeDetailController',
			'CapsPay.view.system.wctypes.WcTypeForm'//,
			//'CapsPay.view.system.wctypes.WcTypeGrid',
			//'CapsPay.view.common.CustomComboGrid' 
			],
	controller : 'wctypeviewctrl',
	viewModel : {
		type : 'wctypeviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'wctypeform',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ { 
		xtype : 'customgrid',
		tbar : [ {
			xtype : 'combo',
			bind : {
				store : '{contractTypeList}'
			},
			valueField : 'value',
			displayField : 'value',
			listConfig : {
				minWidth : 300
			},
			reference:'ComboContractTypeItemId',
			queryMode : 'local',
			fieldLabel : 'Contract Type',
			forceSelection : true,
			allowBlank : false,
			name : 'contractType',
			listeners : {
				select : 'onContractTypeSelect'
			}

		} ],

		region : 'center',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Idax Work Comp Def',
			dataIndex : 'id',
			minWidth : 150,
			flex:1,
			hidden : true
		}, {
			text : 'Contract Type',
			dataIndex : 'contractType',
			minWidth : 100,
			flex:1,
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex:1,
			hidden : true
		}, {
			text : 'Work Comp Type',
			dataIndex : 'workCompType',
			flex:1,
			minWidth : 260
		}, {
			text : 'Description',
			dataIndex : 'description',
			flex:1,
			minWidth : 500
		}

		],
		bind : {
			store : '{systemWcTypeList}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onWcTypeSelect'
		}
	}, {
		xtype : 'wctypeform',
		url : '',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'wctypeform'
	}

	]
});