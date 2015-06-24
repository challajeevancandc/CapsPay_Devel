/**
 * system's Work Zone details
 * @author svangara
 */

Ext.define('CapsPay.view.system.workzones.WorkZoneDetail', {
	extend : 'Ext.container.Container',
	xtype : 'system-workzonedetail',
	title : 'Work Zones by Contract Type',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.system.workzones.WorkZoneDetailModel',
			'CapsPay.view.system.workzones.WorkZoneDetailController',
			'CapsPay.view.system.workzones.WorkZoneForm'//,
	// 'CapsPay.view.system.workzones.WorkZoneGrid'
	],
	controller : 'workzoneviewctrl',
	viewModel : {
		type : 'workzoneviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'workzoneform',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'top',
			layout : 'column',

			items : [ {
				xtype : 'combo',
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
    			forceSelection : true,
    			reference:'ComboContractTypeItemId',
    			allowBlank : false,
    			name : 'contractType',
    			listeners : {
    				select : 'onContractTypeSelect'
    			}
				
			}, {
				xtype : 'combobox',
				padding : '0 0 0 30px',
				fieldLabel : 'Union',
				name : 'idunionlocal',
				anchor : '25%'
			} ]
		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Idwork Zone',
			dataIndex : 'idworkZone',
			width : 20,
			hidden : true
		}, {
			text : 'Contract Type',
			dataIndex : 'contractType',
			width : 80,
			hidden : true
		}, {
			text : 'Idunionlocal',
			dataIndex : 'idunionlocal',
			width : 110,
			hidden : true
		}, {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			width : 260,
			hidden : true
		}, {
			text : 'Zone',
			dataIndex : 'workZoneDesc',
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
		flex : 1,
		split : true,
		listeners : {
			selectionchange : 'onWorkZoneSelect'
		}
	}, {
		xtype : 'workzoneform',
		url : '',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'workzoneform'
	}

	]
});