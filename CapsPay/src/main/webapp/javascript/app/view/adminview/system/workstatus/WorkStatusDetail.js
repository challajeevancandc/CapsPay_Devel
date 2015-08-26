/**
 * system's Work Status details
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatusDetail', {
	extend : 'Ext.container.Container',
	xtype : 'system-workstatusdetail',
	title : 'Work Status by Contract Type',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.workstatus.WorkStatusDetailModel',
			'CapsPay.view.adminview.system.workstatus.WorkStatusDetailController',
			'CapsPay.view.adminview.system.workstatus.WorkStatusForm' ],
	controller : 'system-workstatus-viewctrl',
	viewModel : {
		type : 'system-workstatus-viewmodel'
	},
	//added property to get the grid object and form dynamically
	gridReference : 'workStatusGrid',
	formReference : 'workStatusForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	
	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.system.WorkStatus',
		reference : 'workStatusGrid',
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'top',
			layout : 'column',
			defaults:{
				labelSeparator : ''
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				bind : {
					store : '{contractTypeList}'
				},
				valueField : 'value',
				displayField : 'value',
				listConfig : {
					minWidth : 200
				},
				anchor : '30%',
				queryMode : 'local',
				fieldLabel : 'Contract Type',
				cls : 'tbLblCls',
				forceSelection : true,
				reference : 'ComboContractTypeItemId',
				//allowBlank : false,
				name : 'contractType',
				listeners : {
					select : 'onContractTypeSelect'
				}
			}, {
				xtype : 'combobox',
				padding : '0 0 0 30px',
				fieldLabel : 'Union',
				cls : 'tbLblCls',
				name : 'idunionlocal',
				labelWidth : 50,
				anchor : '25%'
			} ]
		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Idwork Status',
			dataIndex : 'idworkStatus',
			minWidth : 150,
			flex : 1,
			hidden : true
		}, {
			text : 'Contract Type',
			dataIndex : 'contractType',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Idunionlocal',
			dataIndex : 'idunionlocal',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Status',
			dataIndex : 'workStatusDesc',
			minWidth : 300,
			flex : 1
		}, {
			text : 'Status Cd',
			dataIndex : 'workStatus',
			minWidth : 500,
			flex : 1
		}, {
			text : 'Order',
			dataIndex : 'workStatusOrder',
			minWidth : 500,
			flex : 1
		} ],
		region : 'center',
		bind : {
			store : '{systemWorkStatus}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'system-workstatusform',
		url : '',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'workStatusForm'
	}

	]
});