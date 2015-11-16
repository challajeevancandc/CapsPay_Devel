/**
 * Admin's rules - Prod Fee Assignment view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignment', {
	extend : 'Ext.container.Container',
	xtype : 'rules-prodfeeassignment',
	title : 'Prod Fee Assignment',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignmentController',
			'CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignmentModel',
			'CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignmentForm' ],
	controller : 'rules-prodfeeassignment-viewctrl',
	viewModel : {
		type : 'rules-prodfeeassignment-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'prodFeeAssignmentGrid',
	formReference : 'prodFeeAssignmentForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.rules.ProdFeeAssignment',
		reference : 'prodFeeAssignmentGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			forceSelection : true,
			fieldLabel : 'Contract Name',
			cls : 'tbLblCls',
			valueField : 'contractId',
			displayField : 'contractName',
			emptyText : 'Select Contract...',
			labelSeparator : '',
			queryMode : 'local',
			reference : 'gridProdFeeAssignmentContractCmb',
			width : '50%',
			maxWidth:450,
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{contractList}'
			}
		,
		listeners : {
			select : 'onContractSelect'
		},
		name : 'contractId'
		},
		{
			xtype : 'textfield',
			hidden : true,
			reference : 'txtContractType',
			name : 'contractType'
		}],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Idhg Prod Fee Rule Assignment',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'productionFeeAssignemntId'
		},{
			text : 'Idcontract',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractId'
		}, {
			text : 'Idunioncontract',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionId'
		}, {
			text : 'Idschedule',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionScheduleId'
		}, {
			text : 'Idscheduleoccupation',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'contractUnionScheduleOccupationId'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Union Id',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'unionId'
		}, {
			text : 'Schedule',
			minWidth : 90,
			width: 90,
			//flex : 1,
			dataIndex : 'scheduleName'
		}, {
			text : 'Occ Code',
			minWidth : 100,
			width: 100,
			//flex : 1,
			dataIndex : 'occupationCode'
		}, {
			text : 'Budget',
			minWidth : 100,
			width: 100,
			//flex : 1,
			dataIndex : 'budget'
		}, {
			text : 'Special Rule',
			minWidth : 110,
			width: 110,
			//flex : 1,
			dataIndex : 'projectSpecialRule'
		}, {
			text : 'Category',
			minWidth : 100,
			width: 100,
			//flex : 1,
			dataIndex : 'projectCategory'
		}, {
			text : 'Work Zone',
			minWidth : 100,
			width: 100,
			//flex : 1,
			dataIndex : 'workZone'
		}, {
			text : 'Prod',
			minWidth : 60,
			width: 60,
			//flex : 1,
			dataIndex : 'prod'
		}, {
			text : 'Day Type',
			minWidth : 80,
			width: 80,
			//flex : 1,
			dataIndex : 'workStatus'
		}, {
			text : 'Work Status',
			minWidth : 120,
			width: 90,
			//flex : 1,
			dataIndex : 'workStatusDescription'
		}, {
			text : 'Day Number',
			minWidth : 120,
			width: 90,
			//flex : 1,
			dataIndex : 'dayNumber'
		}, {
			text : 'Day Of Week',
			minWidth : 120,
			width: 90,
			//flex : 1,
			dataIndex : 'dayOfWeek'
		}, {
			text : 'Pay Prod Fee',
			minWidth : 120,
			width: 120,
			//flex : 1,
			dataIndex : 'payProductionFee'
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
			dataIndex : 'updateDatetime'
		}],
		bind : {
			store : '{prodFeeAssignmentList}'
		},
		flex : 1
	}, {
		xtype : 'rules-prodfeeassignmentform',
		region : 'south',
		url : 'productionFeeAssignmentController/saveOrUpdateProductionFeeAssignment',
		flex : 2,
		maxHeight : 430,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'HgProdFeeAssignment',
		reference : 'prodFeeAssignmentForm'
	} ]
});