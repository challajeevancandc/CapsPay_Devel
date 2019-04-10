/**
 * Admin's rules - Sick Time Zip Codes Rules view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodes', {
	extend : 'Ext.container.Container',
	xtype : 'rules-sicktimezipcodes',
	title : 'Sick Time Zip Codes',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodesController', 'CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodesModel',
			'CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodesForm'],
	controller : 'rules-sicktimezipcodes-viewctrl',
	viewModel : {
		type : 'rules-sicktimezipcodes-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'sicktimezipcodesGrid',
	formReference : 'sicktimezipcodesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.rules.SickTimeZipCodes',
		reference : 'sicktimezipcodesGrid',
		tbar : [{
			xtype : 'combo',
			fieldLabel : 'Sick Time Accrual',
			labelWidth : 130,
			allowBlank : false,
			bind : {
				store : '{sickTimeAccrualRulesComboList}'
			},
			listConfig : {
				minWidth : 150
			},
			selectOnFocus : true,
			queryMode : 'local',
			valueField : 'sickTimeAccrualRuleId',
			displayField : 'ruleName',
			reference : 'gridSickRuleNameCmb',
			name : 'sickTimeAccrualRuleId',
			listeners : {
				select : 'onSickRuleSelect'
			}
			
		}],
		columns : [{
			xtype : 'rownumberer',
			width : 40
		},{
			text : 'Sick Time Zip Code Id',
			hidden : true,
			minWidth : 20,
			flex : 1,
			dataIndex : 'sickTimeZipCodeId'
		}, {
			text : 'Zip Code From',
			hidden : false,
			minWidth : 100,
			flex : 1,
			dataIndex : 'zipCodeFrom'
		}, {
			text : 'Zip Code To',
			hidden : false,
			minWidth : 100,
			flex : 1,
			dataIndex : 'zipCodeTo'
		}, {
			text : 'Effective Date',
			hidden : false,
			minWidth : 100,
			flex : 1,
			dataIndex : 'effectiveDate'
		},{
			text : 'Sick Rule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'sickRuleId'
		}],
		bind : {
			store : '{sicktimezipcodesList}'
		},
		flex : 1
	}, {
		xtype : 'rules-sicktimezipcodesform',
		region : 'south',
		url : 'sicktimeZipcodesController/saveOrUpdateSicktimeZipCodes',
		flex : 2,
		maxHeight : 350,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isImportBtn : true,
		permissionType : 'SickTimeZipCodes',
		reference : 'sicktimezipcodesForm'
	}]
});