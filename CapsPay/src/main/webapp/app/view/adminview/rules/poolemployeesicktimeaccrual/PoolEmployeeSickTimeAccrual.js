/**
 * Admin's client - Pool Employee Sick Time Accrual view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.poolemployeesicktimeaccrual.PoolEmployeeSickTimeAccrual', {
	extend : 'Ext.container.Container',
	xtype : 'rules-poolemployeesicktimeaccrual',
	title : 'Pool Employee Sick Time Accrual',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.rules.poolemployeesicktimeaccrual.PoolEmployeeSickTimeAccrualController', 'CapsPay.view.adminview.rules.poolemployeesicktimeaccrual.PoolEmployeeSickTimeAccrualModel',
			'CapsPay.view.adminview.rules.poolemployeesicktimeaccrual.PoolEmployeeSickTimeAccrualForm'],
	controller : 'rules-poolemployeesicktimeaccrual-viewctrl',
	viewModel : {
		type : 'rules-poolemployeesicktimeaccrual-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'poolEmployeeSickTimeAccrualGrid',
	formReference : 'poolEmployeeSickTimeAccrualForm',
	
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.rules.PoolEmployeeSickTimeAccrual',
		reference : 'poolEmployeeSickTimeAccrualGrid',
		tbar : [{
			xtype : 'combo',
			fieldLabel : 'Pool Name',
			labelWidth : 80,
			anchor : '50%',
			maxWidth : 400,
			//allowBlank : false,
			bind : {
				store : '{clientSickTimePoolComboList}'
			},
			listConfig : {
				minWidth : 90
			},
			selectOnFocus : true,
			queryMode : 'local',
			valueField : 'clientSickTimePoolId',
			displayField : 'poolName',
			reference : 'poolEmployeeComboList',
			name : 'clientSickTimePoolId',
			listeners : {
				select : 'onPoolNameSelect'
			}
		},{
			xtype : 'combo',
			fieldLabel : 'Rule Name',
			labelWidth : 80,
			//allowBlank : false,
			bind : {
				store : '{poolSickTimeAccrualRulesComboList}'
			},
			listConfig : {
				minWidth : 100
			},
			selectOnFocus : true,
			queryMode : 'local',
			valueField : 'sickTimeAccrualRuleId',
			displayField : 'ruleName',
			reference : 'poolSickTimeAccrualRuleName',
			name : 'sickTimeAccrualRuleId',
			listeners : {
				select : 'onRuleNameSelect'
			}
		}],
		columns : [{
			xtype : 'rownumberer',
			resizable : true
		},{
			text : 'PoolEmployeeSickTimeAccrual Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'poolEmployeeSickTimeAccrualId'
		}, {
			text : 'SickTimeAccrualRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'sickTimeAccrualRuleId'
		}, {
			text : 'Rule Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'ruleName',
			filterField : true
		},{
			text : 'SSN',
			minWidth : 150,
			dataIndex : 'ssn',
			filterField : true
		}, {
			text : 'First Name',
			minWidth : 200,
			dataIndex : 'firstName',
			filterField : true
		}, {
			text : 'Last Name',
			minWidth : 200,
			dataIndex : 'lastName',
			filterField : true
		}, {
			text : 'Eor Employee Id',
			minWidth : 150,
			dataIndex : 'eorEmployeeId',
			filterField : true
		}, {
			text : 'Max Accrual Per Year',
			minWidth : 150,
			dataIndex : 'maximumAccrualPerYear',
			filterField : true
		}, {
			text : 'Is Apply Sick Time',
			minWidth : 150,
			dataIndex : 'isApplySickTime',
			filterField : true
		}, {
			text : 'Available Balance Cap',
			minWidth : 150,
			//hidden : true,
			dataIndex : 'availableBalanceCap',
			filterField : true
		}, {
			text : 'Front Load Hours',
			minWidth : 150,
			//hidden : true,
			dataIndex : 'frontLoadHours',
			filterField : true
		}, {
			text : 'Is Force Eligibility',
			minWidth : 150,
			//hidden : true,
			dataIndex : 'isForceEligibility',
			filterField : true
		}],
		bind : {
			store : '{poolEmployeeSickTimeAccrualList}'
		},
		flex : 1
	}, {
		xtype : 'rules-poolemployeesicktimeaccrualform',
		region : 'south',
		url : 'poolEmployeeSickTimeAccrualController/saveOrUpdatePoolEmployeeSickTimeAccrual',
		flex : 1,
		maxHeight : 350,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'PoolEmployeeSickTimeAccrual',
		reference : 'poolEmployeeSickTimeAccrualForm'
	}]
});