/**
 * system's HolidayDefinition details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'system-holidaydefinitiondetail',
					title : 'Holiday Definitions',

					requires : [
							'Ext.container.Container',
							'CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetailModel',
							'CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetailController',
							'CapsPay.view.system.holidaydefinitions.HolidayDefinitionForm' ],
					controller : 'holidaydefinitionviewctrl',
					viewModel : {
						type : 'holidaydefinitionviewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
//					gridObjXtype : 'customgrid',
//					formObjXtype : 'holidayDefinitionForm',
					gridReference : 'holidayDefinitionGrid',
					formReference : 'holidayDefinitionForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								reference : 'holidayDefinitionGrid',
								titleText : 'Holiday Definition',
								columns : [ {
									xtype : 'rownumberer',
									width : 40
								}, {
									text : 'Idholiday Def',
									dataIndex : 'idholidayDef',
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
									text : 'Holiday Code',
									dataIndex : 'holidayCode',
									minWidth : 100,
									flex : 1
								}, {
									text : 'Holiday Name',
									dataIndex : 'holidayName',
									minWidth : 400,
									flex : 1
								}, {
									text : 'Holiday Order',
									dataIndex : 'holidayOrder',
									minWidth : 250,
									flex : 1
								}, {
									text : 'Holiday Group',
									dataIndex : 'holidayGroup',
									minWidth : 200,
									flex : 1
								} ],
								region : 'center',
								bind : {
									store : '{systemHolidayDefinition}'
								},
								flex : 1,
								split : true,
								listeners : {
									itemclick : 'onHolidayDefinitionSelect'
								}
							},
							{
								xtype : 'holidaydefinitionform',
								url : 'holidayDefinitionController/addHolidayDefinition',
								region : 'south',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								reference : 'holidayDefinitionForm'
							}

					]
				});