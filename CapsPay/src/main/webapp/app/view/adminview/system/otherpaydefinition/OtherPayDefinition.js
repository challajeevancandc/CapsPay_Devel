/**
 * system's Other Pay Definition Details
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinition',
	{
		extend : 'Ext.form.Panel',
		xtype : 'system-otherpaydefinition',
		title : 'Other Pay Definition',

		requires : [
				'Ext.container.Container',
				'Ext.form.Panel',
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
			enableGridFilter : true,
			//this model  name property is used to add  column level filter based upon model data type
			modelName : 'CapsPay.model.system.OtherPayDefinition',
			//titleText : 'Other Pay Definition',
			reference : 'otherPayDefinitionGrid',
			region : 'center',
			columns : [ {
				xtype : 'rownumberer',
				width : 40
			}, {
				text : 'Other Pay Definition Id',
				dataIndex : 'otherPayDefinitionId',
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
				flex : 1,
				filterField : true
			}, {
				text : 'Description',
				dataIndex : 'description',
				minWidth : 350,
				flex : 1,
				filterField : true
			}, {
				text : 'Am Pay Code',
				dataIndex : 'amPayCode',
				minWidth : 120,
				flex : 1,
				filterField : true
			}, {
				text : 'Scale Rate',
				dataIndex : 'scaleRate',
				renderer:  Ext.util.Format.numberRenderer('0.000000'),
				minWidth : 120,
				flex : 1,
				filterField : true
			}, {
				text : 'Affects OT',
				dataIndex : 'isAffectsOtRate',
				minWidth : 120,
				flex : 1,
				filterField : true
			}, {
				text : 'x Daily Rate',
				dataIndex : 'isPayUsingOccScaleRate',
				minWidth : 120,
				flex : 1,
				filterField : true
			}, {
				text : 'Supplemental Pay',
				dataIndex : 'isSupplementalPay',
				minWidth : 150,
				flex : 1,
				hidden : true
			}

			],
			bind : {
				store : '{systemOtherPayDefinitionList}'
			},
			flex : 1,
			split : true
		}, {
			xtype : 'system-otherpaydefinitionform',
			url : 'otherPayDefinitionController/saveOrUpdateOtherPayDefinition',
			region : 'south',
			flex : 2,
			split : true,
			collapsible : true,
			hideCollapseTool : true,
			header : false,
			permissionType : 'AsOtherPayDefinition',
			reference : 'otherPayDefinitionForm'
		}

		]
	});