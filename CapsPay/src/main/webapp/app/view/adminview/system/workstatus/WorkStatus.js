/**
 * system's Work Status details
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatus', {
	extend : 'Ext.container.Container',
	xtype : 'system-workstatus',
	title : 'Work Status by Contract Type',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.workstatus.WorkStatusModel',
			'CapsPay.view.adminview.system.workstatus.WorkStatusController',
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
					store : '{contractTypeComboList}'
				},
				valueField : 'lookupId',
				displayField : 'value',
				listConfig : {
					minWidth : 200
				},
				anchor : '30%',
				queryMode : 'local',
				fieldLabel : 'Contract Type',
				cls : 'tbLblCls',
				editable : true,
				forceSelection : true,
				reference : 'contractTypeCombo',
				//allowBlank : false,
				name : 'contractTypeId',
				listeners : {
					select : 'onWorkStatusContractTypeUnionSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				padding : '0 0 0 30px',
				fieldLabel : 'Union',
				valueField : 'unionLocalId',
				displayField : 'unionId',
				queryMode : 'local',
				bind : {
					store : '{unionComboListByContractType}'
				},
				cls : 'tbLblCls',
				name : 'unionLocalId',
				reference : 'unionLocalCombo',
				labelWidth : 50,
				anchor : '25%',
				listeners : {
					select : 'onWorkStatusUnionSelect',
					blur : 'checkEnteredValue'
				}
			} ]
		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Work Status Id',
			dataIndex : 'workStatusId',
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
			text : 'UnionLocal Id',
			dataIndex : 'unionLocalId',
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
			dataIndex : 'workStatusDescription',
			minWidth : 300,
			flex : 1
		}, {
			text : 'Status Code',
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
		url : 'workStatusController/saveOrUpdateWorkStatus',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'SuWorkStatus',
		reference : 'workStatusForm'
	}

	]
});