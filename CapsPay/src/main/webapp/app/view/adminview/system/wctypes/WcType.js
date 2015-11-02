/**
 * system's W/c Type details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.wctypes.WcType', {
	extend : 'Ext.container.Container',
	xtype : 'system-wctype',
	title : 'Workers Comp',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.wctypes.WcTypeModel',
			'CapsPay.view.adminview.system.wctypes.WcTypeController',
			'CapsPay.view.adminview.system.wctypes.WcTypeForm' ],
	controller : 'system-wctype-viewctrl',
	viewModel : {
		type : 'system-wctype-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'wcTypeGrid',
	formReference : 'wcTypeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.system.WcType',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			bind : {
				store : '{contractTypeComboList}'
			},
			valueField : 'value',
			displayField : 'value',
			listConfig : {
				minWidth : 300
			},
			reference : 'contractTypeCombo',
			queryMode : 'local',
			fieldLabel : 'Contract Type',
			cls : 'tbLblCls',
			maxWidth : 300,
			forceSelection : true,
			allowBlank : false,
			labelSeparator : '',
			name : 'contractType',
			listeners : {
				select : 'onWcTypeContractTypeSelect'
			}

		} ],

		region : 'center',
		reference : 'wcTypeGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'workers Compensation Id',
			dataIndex : 'workersCompensationId',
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
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Work Comp Type',
			dataIndex : 'workersCompensationType',
			flex : 1,
			minWidth : 260,
			allowBlank : false
		}, {
			text : 'Description',
			dataIndex : 'description',
			flex : 1,
			minWidth : 500
		}

		],
		bind : {
			store : '{systemWcTypeList}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'system-wctypeform',
		url : 'wcTypeController/saveOrUpdateWcType',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'AxWorkCompDef',
		reference : 'wcTypeForm'
	}

	]
});