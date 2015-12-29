/**
 * Admin's rules - Sick Time Accrual Rules view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRules',
{
	extend : 'Ext.container.Container',
	xtype : 'rules-sicktimeaccrualrules',
	title : 'Sick Time Rule',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesController',
			'CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesModel',
			'CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesForm' ],
	controller : 'rules-sicktimeaccrualrules-viewctrl',
	viewModel : {
		type : 'rules-sicktimeaccrualrules-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'sickTimeAccrualRulesGrid',
	formReference : 'sickTimeAccrualRulesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.rules.SickTimeAccrualRules',
		reference : 'sickTimeAccrualRulesGrid',
		//titleText : 'Sick Time Rule',
		columns : [ {
			xtype : 'rownumberer',
			width : 40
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
			dataIndex : 'ruleName'
		}, {
			text : 'Active',
			minWidth : 100,
			// flex : 1,
			dataIndex : 'isActive'
		}, {
			text : 'State',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'state'
		}, {
			text : 'City',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'city'
		}, {
			text : 'Effective Date',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'effectiveDate'
		}, {
			text : 'Min Work Hours',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'employeeMinimumWorkHours'
		}, {
			text : 'Min Work Days',
			minWidth : 120,
			hidden : true,
			// flex : 1,
			dataIndex : 'employeeMinimumWorkDays'
		}, {
			text : 'Wait Period',
			minWidth : 110,
			hidden : true,
			// flex : 1,
			dataIndex : 'waitPeriodDays'
		}, {
			text : 'Min Employee Count',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'minimumEmployeeCount'
		}, {
			text : 'Max Employee Count',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'maximumEmployeeCount'
		}, {
			text : 'Accrual Rate',
			minWidth : 110,
			hidden : true,
			// flex : 1,
			dataIndex : 'accrualRate',
			renderer:  Ext.util.Format.numberRenderer('0.00')
		}, {
			text : 'Min Accrual Hours',
			minWidth : 150,
			hidden : true,
			// flex : 1,
			dataIndex : 'accrualMinimumHours'
		}, {
			text : 'Max Accrual Per Year',
			minWidth : 160,
			hidden : true,
			// flex : 1,
			dataIndex : 'maximumAccrualPerYear'
		}, {
			text : 'Balance Carry Over',
			minWidth : 160,
			hidden : true,
			// flex : 1,
			dataIndex : 'isBalanceCarryOver'
		}, {
			text : 'Payout',
			minWidth : 50,
			hidden : true,
			// flex : 1,
			dataIndex : 'isPayout'
		}, {
			text : 'Carry On Rehire',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'isCarryOnRehire'
		}, {
			text : 'Rehire Months',
			minWidth : 130,
			hidden : true,
			// flex : 1,
			dataIndex : 'rehiredMonths'
		}, {
			text : 'Min Weekly Work Hours',
			minWidth : 160,
			hidden : true,
			// flex : 1,
			dataIndex : 'employeeMinimumWeeklyWorkHours'
		} ],
		bind : {
			store : '{sickTimeAccrualRulesList}'
		},
		flex : 1
	}, {
		xtype : 'rules-sicktimeaccrualrulesform',
		region : 'south',
		url : 'sickTimeAccrualRulesController/saveOrUpdateSickTimeAccrualRules',
		flex : 2,
		maxHeight : 350,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'HgRuleSicktime',
		reference : 'sickTimeAccrualRulesForm'
	} ]
});