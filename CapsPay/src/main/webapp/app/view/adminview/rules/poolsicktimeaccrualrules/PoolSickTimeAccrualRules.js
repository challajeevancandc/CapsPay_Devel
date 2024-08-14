/**
 * Admin's Rules - Pool Sick Time Accrual Rules view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.poolsicktimeaccrualrules.PoolSickTimeAccrualRules', {
	extend : 'Ext.container.Container',
	xtype : 'rules-poolsicktimeaccrualrules',
	title : 'Pool Sick Time Accrual Rule',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.rules.poolsicktimeaccrualrules.PoolSickTimeAccrualRulesController', 'CapsPay.view.adminview.rules.poolsicktimeaccrualrules.PoolSickTimeAccrualRulesModel',
			'CapsPay.view.adminview.rules.poolsicktimeaccrualrules.PoolSickTimeAccrualRulesForm'],
	controller : 'rules-poolsicktimeaccrualrules-viewctrl',
	viewModel : {
		type : 'rules-poolsicktimeaccrualrules-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'poolSickTimeAccrualRulesGrid',
	formReference : 'poolSickTimeAccrualRulesForm',
	// End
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
		modelName : 'CapsPay.model.rules.PoolSickTimeAccrualRules',
		reference : 'poolSickTimeAccrualRulesGrid',
		columns : [{
			xtype : 'rownumberer',
			resizable : true
		}, {
			text : 'PoolSickTimeAccrualRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'poolSickTimeAccrualRuleId'
		}, {
			text : 'ClientSickTimePool Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'clientSickTimePoolId'
		}, {
			text : 'SickTimeAccrualRule Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'sickTimeAccrualRuleId'
		}, {
			text : 'Pool Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'poolName',
			filterField : true
		}, {
			text : 'Rule Name',
			minWidth : 200,
			flex : 1,
			dataIndex : 'ruleName',
			filterField : true
		}, {
			text : 'Active',
			minWidth : 100,
			dataIndex : 'isActive',
			filterField : true
		}, {
			text : 'Effective Date',
			minWidth : 200,
			dataIndex : 'effectiveDate',
			filterField : true
		}, {
			text : 'Min Work Hours',
			minWidth : 130,
			hidden : true,
			dataIndex : 'employeeMinimumWorkHours'
		}, {
			text : 'Min Work Days',
			minWidth : 120,
			hidden : true,
			dataIndex : 'employeeMinimumWorkDays'
		}, {
			text : 'Wait Period',
			minWidth : 110,
			hidden : true,
			dataIndex : 'waitPeriodDays'
		}, {
			text : 'Min Employee Count',
			minWidth : 150,
			hidden : true,
			dataIndex : 'minimumEmployeeCount'
		}, {
			text : 'Max Employee Count',
			minWidth : 150,
			hidden : true,
			dataIndex : 'maximumEmployeeCount'
		}, {
			text : 'Accrual Rate',
			minWidth : 110,
			hidden : true,
			dataIndex : 'accrualRate',
			renderer : Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Min Accrual Hours',
			minWidth : 150,
			hidden : true,
			dataIndex : 'accrualMinimumHours'
		}, {
			text : 'Max Accrual Per Year',
			minWidth : 160,
			dataIndex : 'maximumAccrualPerYear',
			filterField : true
		}, {
			text : 'Balance Carry Over',
			minWidth : 160,
			hidden : true,
			dataIndex : 'isBalanceCarryOver'
		}, {
			text : 'Payout',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isPayout'
		}, {
			text : 'Carry On Rehire',
			minWidth : 130,
			hidden : true,
			dataIndex : 'isCarryOnRehire'
		}, {
			text : 'Rehire Days',
			minWidth : 130,
			hidden : true,
			dataIndex : 'rehiredDays'
		}, {
			text : 'Min Weekly Work Hours',
			minWidth : 160,
			hidden : true,
			dataIndex : 'employeeMinimumWeeklyWorkHours'
		}, {
			text : 'Display YTD Sick Time Used',
			minWidth : 160,
			hidden : true,
			dataIndex : 'isDisplayYTDSickTime'
		},{
			text : 'Display Hrs Accrued Since Last Pay Period',
			minWidth : 250,
			hidden : true,
			dataIndex : 'isShowLastPayPeriodBalance'
		}],
		bind : {
			store : '{poolSickTimeAccrualRulesList}'
		},
		flex : 1
	}, {
		xtype : 'rules-poolsicktimeaccrualrulesform',
		region : 'south',
		url : 'poolSickTimeAccrualRulesController/saveOrUpdatePoolSickTimeAccrualRules',
		flex : 1,
		maxHeight : 350,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'PoolSickTimeAccrual',
		reference : 'poolSickTimeAccrualRulesForm'
	}]
});