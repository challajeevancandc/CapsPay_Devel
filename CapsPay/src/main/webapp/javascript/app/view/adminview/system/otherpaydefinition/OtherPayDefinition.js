/**
 * system's Other Pay Definition Details
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinition',
	{
		extend : 'Ext.container.Container',
		xtype : 'system-otherpaydefinition',
		title : 'Other Pay Definition',

		requires : [
				'Ext.container.Container',
				'CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinitionModel',
				'CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinitionController',
				'CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinitionForm' ],
		controller : 'system-otherpaydefinition-viewctrl',
		viewModel : {
			type : 'system-otherpaydefinition-viewmodel'
		},
		// added property to get the grid object and form
		// dynamically
		gridReference : 'otherPayDefinitionGrid',
		formReference : 'otherPayDefinitionForm',
		// End
		layout : {
			type : 'border',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'customgrid',
			//this model  name property is used to add  column level filter based upon model data type
			modelName : 'CapsPay.model.system.OtherPayDefinition',
			//titleText : 'Other Pay Definition',
			reference : 'otherPayDefinitionGrid',
			region : 'center',
			columns : [ {
				xtype : 'rownumberer',
				width : 40
			}, {
				text : 'Idother Pay Definition',
				dataIndex : 'id',
				minWidth : 200,
				flex : 1,
				hidden : true
			}, {
				text : 'Update Count',
				dataIndex : 'updateCount',
				minWidth : 100,
				flex : 1,
				hidden : true
			}, {
				text : 'Other Pay Code',
				dataIndex : 'otherPayCode',
				minWidth : 150,
				flex : 1
			}, {
				text : 'Description',
				dataIndex : 'description',
				minWidth : 350,
				flex : 1
			}, {
				text : 'Am Pay Code',
				dataIndex : 'amPayCode',
				minWidth : 120,
				flex : 1
			}, {
				text : 'Scale Rate',
				dataIndex : 'scaleRate',
				minWidth : 120,
				flex : 1
			}, {
				text : 'Affects OT',
				dataIndex : 'affectsOtRate',
				minWidth : 120,
				flex : 1
			}, {
				text : 'x Daily Rate',
				dataIndex : 'payUsingOccScaleRate',
				minWidth : 120,
				flex : 1
			}, {
				text : 'Supplemental Pay',
				dataIndex : 'suplPay',
				minWidth : 150,
				flex : 1,
				hidden : true
			}

			],
			bind : {
				store : '{systemOtherPayDefinition}'
			},
			flex : 1,
			split : true,
			listeners : {
				itemclick : 'onOtherPayDefinitionSelect'
			}
		}, {
			xtype : 'system-otherpaydefinitionform',
			url : '',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region : 'south',
			flex : 2,
			split : true,
			collapsible : true,
			hideCollapseTool : true,
			header : false,
			reference : 'otherPayDefinitionForm'
		}

		]
	});