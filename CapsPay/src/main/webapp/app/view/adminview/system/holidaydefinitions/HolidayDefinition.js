/**
 * system's HolidayDefinition details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinition', {
		extend : 'Ext.form.Panel',
		xtype : 'system-holidaydefinition',
		title : 'Holiday Definitions',

		requires : [
				'Ext.container.Container',
				'Ext.form.Panel',
				'CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinitionModel',
				'CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinitionController',
				'CapsPay.view.adminview.system.holidaydefinitions.HolidayDefinitionForm' ],
		controller : 'system-holidaydefinition-viewctrl',
		viewModel : {
			type : 'system-holidaydefinition-viewmodel'
		},
		// added property to get the grid object and form 
		// dynamically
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
					// this model name property is used to add column level
					// filter based upon model data type
					modelName : 'CapsPay.model.system.HolidayDefinition',
					reference : 'holidayDefinitionGrid',
					//titleText : 'Holiday Definition',
					columns : [ {
						xtype : 'rownumberer'
					}, {
						text : 'Holiday Definition Id',
						dataIndex : 'holidayDefinitionId',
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
					split : true
					/*,
					listeners : {
						itemclick : 'onHolidayDefinitionSelect'
					}*/
				},
				{
					xtype : 'system-holidaydefinitionform',
					url : 'holidayDefinitionController/saveOrUpdateHolidayDefinition',
					region : 'south',
					flex : 1,
					split : true,
					collapsible : true,
					hideCollapseTool : true,
					header : false,
					permissionType : 'SuHolidayDef',
					reference : 'holidayDefinitionForm'
				}

		]
	});