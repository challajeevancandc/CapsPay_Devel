/**
 * Admin's rules - Rest Violation Rule Assignment view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignment',
				{
					extend : 'Ext.container.Container',
					xtype : 'rules-restviolationruleassignment',
					title : 'Rest Violation Rule Assignment',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignmentController',
							'CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignmentModel',
							'CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignmentForm' ],
					controller : 'rules-restviolationruleassignment-viewctrl',
					viewModel : {
						type : 'rules-restviolationruleassignment-viewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'restViolationRuleAssignmentGrid',
					formReference : 'restViolationRuleAssignmentForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								region : 'center',
								xtype : 'customgrid',
								// this model name property is used to add column level filter based
								// upon model data type
								modelName : 'CapsPay.model.rules.RestViolationRuleAssignment',
								reference : 'restViolationRuleAssignmentGrid',
								tbar : [
										{
											xtype : 'combo',
											selectOnFocus : true,
											fieldLabel : 'Contract Name',
											cls : 'tbLblCls',
											valueField : 'id',
											displayField : 'contractName',
											emptyText : 'Select Contract...',
											reference : 'gridRestViolationRuleAssignContractCmb',
											labelSeparator : '',
											width : '50%',
											maxWidth : 450,
											listConfig : {
												minWidth : 300
											},
											bind : {
												store : '{contractList}'
											}
										// ,
										// listeners : {
										// select : 'onContractSelect'
										// }
										} ],
								columns : [ {
									xtype : 'rownumberer',
									width : 40
								}, {
									text : 'IdhgRVRuleAssignment',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'id'
								}, {
									text : 'IdhgRestViolationRule',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'idhgRestViolationRule'
								}, {
									text : 'Idcontract',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'idcontract'
								}, {
									text : 'Idunioncontract',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'idunioncontract'
								}, {
									text : 'Idschedule',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'idschedule'
								}, {
									text : 'Idscheduleoccupation',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'idscheduleoccupation'
								}, {
									text : 'Update Count',
									minWidth : 130,
									hidden : true,
									flex : 1,
									dataIndex : 'updateCount'
								}, {
									text : 'Union Id',
									minWidth : 100,
									// flex : 1,
									dataIndex : 'unionId'
								}, {
									text : 'Schedule',
									minWidth : 90,
									// flex : 1,
									dataIndex : 'idschedule'
								}, {
									text : 'Occ Code',
									minWidth : 90,
									// flex : 1,
									dataIndex : 'idscheduleoccupation'
								}, {
									text : 'Budget',
									minWidth : 110,
									// flex : 1,
									dataIndex : 'budget'
								}, {
									text : 'Special Rule',
									minWidth : 150,
									// flex : 1,
									dataIndex : 'projectSpecialRule'
								}, {
									text : 'Category',
									minWidth : 100,
									// flex : 1,
									dataIndex : 'projectCategory'
								}, {
									text : 'Work Zone',
									minWidth : 100,
									// flex : 1,
									dataIndex : 'workZone'
								}, {
									text : 'Prod',
									minWidth : 90,
									// flex : 1,
									dataIndex : 'prod'
								}, {
									text : 'Prior Day Elapsed Hrs',
									minWidth : 130,
									// flex : 1,
									dataIndex : 'priorDayElapsedHrs'
								}, {
									text : 'Day Number',
									minWidth : 120,
									// flex : 1,
									dataIndex : 'dayNumber'
								}, {
									text : 'Day of Week',
									minWidth : 120,
									// flex : 1,
									dataIndex : 'dayOfWeek'
								}, {
									text : 'Rule Name',
									minWidth : 200,
									// flex : 1,
									dataIndex : 'ruleName'
								}, {
									text : 'Update User',
									minWidth : 130,
									hidden : true,
									flex : 1,
									dataIndex : 'updateUser'
								}, {
									text : 'updateDateTime',
									minWidth : 130,
									hidden : true,
									flex : 1,
									dataIndex : 'updateDatetime'
								} ],
								bind : {
									store : '{restViolationRuleAssignmentList}'
								},
								flex : 1
							},
							{
								xtype : 'rules-restviolationruleassignmentform',
								region : 'south',
								url : 'restViolationRuleAssignmentController/saveOrUpdateRestViolationRuleAssignment',
								flex : 2,
								maxHeight : 450,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								isCopyBtn : false,
								reference : 'restViolationRuleAssignmentForm'
							} ]
				});