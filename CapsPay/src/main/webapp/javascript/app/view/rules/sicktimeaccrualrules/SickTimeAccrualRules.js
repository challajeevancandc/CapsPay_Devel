/**
 * Admin's rules - Sick Time Accrual Rules view
 * 
 * @author svangara
 */

Ext
		.define(
				'CapsPay.view.rules.sicktimeaccrualrules.SickTimeAccrualRules',
				{
					extend : 'Ext.container.Container',
					xtype : 'rules-sicktimeaccrualrules',
					title : 'Sick Time Rule',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.rules.sicktimeaccrualrules.SickTimeAccrualRulesController',
							'CapsPay.view.rules.sicktimeaccrualrules.SickTimeAccrualRulesModel',
							'CapsPay.view.rules.sicktimeaccrualrules.SickTimeAccrualRulesForm' ],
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
						reference : 'sickTimeAccrualRulesGrid',
						titleText : 'Sick Time Rule',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'Idhg Rule',
							hidden : true,
							minWidth : 100,
							flex : 1,
							dataIndex : 'id'
						}, {
							text : 'Rule Name',
							minWidth : 200,
							// flex : 1,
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
							dataIndex : 'employeeMinWorkHours'
						}, {
							text : 'Min Work Days',
							minWidth : 120,
							hidden : true,
							// flex : 1,
							dataIndex : 'employeeMinWorkDays'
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
							dataIndex : 'minEmployeesCount'
						}, {
							text : 'Max Employee Count',
							minWidth : 150,
							hidden : true,
							// flex : 1,
							dataIndex : 'maxEmployeeCount'
						}, {
							text : 'Accrual Rate',
							minWidth : 110,
							hidden : true,
							// flex : 1,
							dataIndex : 'accrualRate'
						}, {
							text : 'Min Accrual Hours',
							minWidth : 150,
							hidden : true,
							// flex : 1,
							dataIndex : 'accrualMinHours'
						}, {
							text : 'Max Accrual Per Year',
							minWidth : 160,
							hidden : true,
							// flex : 1,
							dataIndex : 'maxAccrualPerYear'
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
							dataIndex : 'employeeMinWeeklyWorkHours'
						} ],
						bind : {
							store : '{sickTimeAccrualRulesList}'
						},
						flex : 1
					}, {
						xtype : 'rules-sicktimeaccrualrulesform',
						region : 'south',
						url : '',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isCopyBtn : false,
						reference : 'sickTimeAccrualRulesForm'
					} ]
				});