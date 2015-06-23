/**
 * system's W/c Mapping details
 * @author svangara
 */

Ext.define('CapsPay.view.system.wcmapping.WcMappingDetail', {
	extend : 'Ext.container.Container',
	xtype : 'system-wcmappingdetail',
	title : 'Workers Comp Mapping',

	requires : [ 'Ext.container.Container',
			'CapsPay.view.system.wcmapping.WcMappingDetailModel',
			'CapsPay.view.system.wcmapping.WcMappingDetailController',
			'CapsPay.view.system.wcmapping.WcMappingForm'//,
	//'CapsPay.view.system.wcmapping.WcMappingGrid'
	],
	controller : 'wcmappingviewctrl',
	viewModel : {
		type : 'wcmappingviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype : 'customgrid',
	formObjXtype : 'wcmappingform',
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
			layout : 'anchor',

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
    	        xtype: 'combo',
    	        padding:'5 5 0 0',
    	        fieldLabel: 'Work Comp',
    	        reference:'workCompCmb',
    	        bind:{
    	        	store:'{systemWcTypeList}'
    	        },
    	        queryMode:'local',
    	        name:'workCompType',
    	        valueField : 'id',
    			displayField : 'workCompType',
    	        anchor:'25%',
    	        listeners : {
    				select : 'onWorkCompTypeSelect'
    			}
    	    }]
		} ],
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Idax Work Comp Mapping',
			dataIndex : 'idaxWorkCompMapping',
			minWidth : 200,
			flex : 1,
			hidden : true
		}, {
			text : 'Contract Type',
			dataIndex : 'contractType',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Idax Work Comp Def',
			dataIndex : 'idaxWorkCompDef',
			minWidth : 150,
			flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'State',
			dataIndex : 'state',
			minWidth : 300,
			flex : 1
		}, {
			text : 'Am Wcomp Code',
			dataIndex : 'amWcompCode',
			minWidth : 500,
			flex : 1
		} ],
		region : 'center',
		bind : {
			store : '{systemWcMappingList}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onWcMappingSelect'
		}
	}, {
		xtype : 'wcmappingform',
		url : '',//CapsPay.util.Helper.getServicePath()+'Employees.json',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'wcmappingform'
	}

	]
});