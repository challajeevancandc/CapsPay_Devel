/**
 * system's PayTypeMapping details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.paytypemapping.PayTypeMapping',
	{
		extend : 'Ext.container.Container',
		xtype : 'system-paytypemapping',
		title : 'PayType Mapping',

		requires : [
				'Ext.container.Container',
				'CapsPay.view.adminview.system.paytypemapping.PayTypeMappingModel',
				'CapsPay.view.adminview.system.paytypemapping.PayTypeMappingController',
				'CapsPay.view.adminview.system.paytypemapping.PayTypeMappingForm' ],
		controller : 'system-paytypemapping-viewctrl',
		viewModel : {
			type : 'system-paytypemapping-viewmodel'
		},
		// added property to get the grid object and form dynamically
		gridReference : 'payTypeMappingGrid',
		formReference : 'payTypeMappingForm',
		// End
		layout : {
			type : 'border',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'customgrid',
			enableGridFilter : true,
			//this model  name property is used to add  column level filter based upon model data type
			modelName : 'CapsPay.model.system.PayTypeMapping',
			region : 'center',
			reference  : 'payTypeMappingGrid',
			//titleText : 'PayType Mapping',
			columns : [ {
				xtype : 'rownumberer',
				width : 40
			}, {
				text : 'Pay Type Mapping Id',
				dataIndex : 'grossMappingId',
				minWidth : 150,
				flex : 1,
				hidden : true
			}, {
				text : 'Contract Id',
				dataIndex : 'contractId',
				minWidth : 100,
				flex : 1,
				hidden : true
			}, {
				text : 'Union Contract Id',
				dataIndex : 'contractUnionId',
				minWidth : 100,
				flex : 1,
				hidden : true
			}, {
				text : 'Schedule Id',
				dataIndex : 'contractUnionScheduleId',
				minWidth : 100,
				flex : 1,
				hidden : true
			}, {
				text : 'Schedule Occupation Id',
				dataIndex : 'contractUnionScheduleOccupationId',
				minWidth : 150,
				flex : 1,
				hidden : true
			}, {
				text : 'Meal Penalty',
				dataIndex : 'mealPenalty',
				minWidth : 100,
				flex : 1,
				hidden : true,
				filterField:true
			}, {
				text : 'Update Count',
				dataIndex : 'updateCount',
				minWidth : 100,
				flex : 1,
				hidden : true
			}, {
				text : 'Htg Pay Code',
				dataIndex : 'htgPayCode',
				minWidth : 150,
				flex : 1,
				filterField:true
			}, {
				text : 'Mult',
				dataIndex : 'multiplier',
				minWidth : 50,
				flex : 1,
				filterField:true
			}, {
				text : 'Day Number',
				dataIndex : 'dayNumber',
				minWidth : 120,
				flex : 1,
				filterField:{
					xtype:'combobox',
					store : [
						['=5', '5'],
						['=5x', '5x'],
						['=6', '6'],
						['=7', '7']
					]
				}
			}, {
				text : 'Work Status',
				dataIndex : 'workStatusDescription',
				minWidth : 120,
				flex : 1,
				filterField:true
			}, {
				text : 'Pay Type Code',
				dataIndex : 'payTypeCode',
				minWidth : 120,
				flex : 1,
				filterField:true
			},
			// {text:'Actual
			// Work',dataIndex:'actualWork',width:120},
			{
				text : 'Pensionable',
				dataIndex : 'pensionable',
				minWidth : 120,
				flex : 1,
				hidden : true,
				filterField:true
			}, {
				text : 'Contract Name',
				dataIndex : 'contractName',
				minWidth : 120,
				flex : 1,
				filterField:true
			}, {
				text : 'Union Id',
				dataIndex : 'unionId',
				minWidth : 100,
				flex : 1,
				filterField:true
			}, {
				text : 'Schedule',
				dataIndex : 'scheduleName',
				minWidth : 100,
				flex : 1,
				filterField:true
			}, {
				text : 'Occ Code',
				dataIndex : 'occupationCode',
				minWidth : 100,
				flex : 1,
				filterField:true
			}, {
				text : 'Compable',
				dataIndex : 'compable',
				minWidth : 100,
				flex : 1,
				hidden : true,
				filterField:{
					xtype:'combobox',
					store : [
						['=0', '0'],
						['=1', '1']
					]
				}
			}, {
				text : 'Taxable',
				dataIndex : 'taxable',
				minWidth : 100,
				flex : 1,
				hidden : true,
				filterField:{
					xtype:'combobox',
					store : [
						['=0', '0'],
						['=1', '1']
					]
				}
			}, {
				text : 'Billable',
				dataIndex : 'billable',
				minWidth : 100,
				flex : 1,
				hidden : true,
				filterField:{
					xtype:'combobox',
					store : [
						['=0', '0'],
						['=1', '1']
					]
				}
			}, {
				text : 'Holidayable',
				dataIndex : 'holidayable',
				minWidth : 100,
				flex : 1,
				hidden : true,
				filterField:{
					xtype:'combobox',
					store : [
						['=0', '0'],
						['=1', '1']
					]
				}
			}, {
				text : 'Vacationable',
				dataIndex : 'vacationable',
				minWidth : 100,
				flex : 1,
				hidden : true,
				filterField:{
					xtype:'combobox',
					store : [
						['=0', '0'],
						['=1', '1']
					]
				}
			}, {
				text : 'Incl Gold Hrs In Weekly Gty',
				dataIndex : 'includeGoldHrsInWeeklyGty',
				minWidth : 200,
				flex : 1,
				filterField:{
					xtype:'combobox',
					store : [
						['=N', 'N'],
						['=Y', 'Y']
					]
				}
			}, {
				text : 'Sort Order',
				dataIndex : 'sortOrder',
				minWidth : 100,
				flex : 1,
				filterField:true
			} ],
			bind : {
				store : '{systemPayTypeMapping}'
			},
			flex : 1,
			split : true/*,
			listeners : {
				itemclick : 'onPayTypeMappingSelect'
			}*/
		}, {
			xtype : 'system-paytypemappingform',
			url : 'payTypeMappingController/saveOrUpdatePayTypeMapping',
			region : 'south',
			maxHeight : 410,
//			flex : 2,
			split : true,
			collapsible : true,
			hideCollapseTool : true,
			header : false,
			permissionType : 'SuGrossMapping',
			reference : 'payTypeMappingForm'
		}

		]
	});