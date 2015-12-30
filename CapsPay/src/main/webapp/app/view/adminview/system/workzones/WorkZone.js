/**
 * system's Work Zone details
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZone', {
	extend : 'Ext.container.Container',
	xtype : 'system-workzone',
	title : 'Work Zones by Contract Type',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.system.workzones.WorkZoneModel',
			'CapsPay.view.adminview.system.workzones.WorkZoneController',
			'CapsPay.view.adminview.system.workzones.WorkZoneForm' ],
	controller : 'system-workzone-viewctrl',
	viewModel : {
		type : 'system-workzone-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'workZoneGrid',
	formReference : 'workZoneForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.system.WorkZone',
		reference : 'workZoneGrid',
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
				forceSelection : true,
				reference : 'contractTypeCombo',
				//allowBlank : false,
				name : 'contractTypeId',
				listeners : {
					select : 'onWorkZoneContractTypeUnionSelect'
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
					select : 'onWorkZoneUnionSelect',
					blur : 'checkEnteredValue'
				}
			} ]
		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Work Zone Id',
			dataIndex : 'workZoneId',
			width : 20,
			hidden : true
		}, {
			text : 'Contract Type',
			dataIndex : 'contractType',
			width : 80,
			hidden : true
		}, {
			text : 'Union Local Id',
			dataIndex : 'unionLocalId',
			width : 110,
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			width : 260,
			hidden : true
		}, {
			text : 'Zone',
			dataIndex : 'workZoneDescription',
			width : 300
		}, {
			text : 'Zone Cd',
			dataIndex : 'workZone',
			width : 500
		}, {
			text : 'Order',
			dataIndex : 'workZoneOrder',
			width : 500
		} ],
		region : 'center',
		bind : {
			store : '{systemWorkZone}'
		},
		flex : 2,
		split : true
	}, {
		xtype : 'system-workzoneform',
		url : 'workZoneController/saveOrUpdateWorkZone',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'SuWorkZone',
		reference : 'workZoneForm'
	}

	]
});