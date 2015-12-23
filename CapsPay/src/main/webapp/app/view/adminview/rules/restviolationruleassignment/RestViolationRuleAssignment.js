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
								tbar : [ {
									xtype : 'combo',
									selectOnFocus : true,
									forceSelection : true,
									fieldLabel : 'Contract Name',
									cls : 'tbLblCls',
									valueField : 'contractId',
									displayField : 'contractName',
									emptyText : 'Select Contract...',
									reference : 'contractComboForRVRuleAssignment',
									queryMode : 'local',
									labelSeparator : '',
									width : '50%',
									maxWidth : 450,
									listConfig : {
										minWidth : 300
									},
									bind : {
										store : '{contractList}'
									},
									listeners : {
										select : 'onContractNameSelect'
									}
								} ],
								columns : [ {
									xtype : 'rownumberer',
									width : 40
								}, {
									text : 'Rest Violation Rule Assignment Id',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'restViolationRuleAssignmentId'
								}, {
									text : 'RestViolationRuleId',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'restViolationRuleId'
								}, {
									text : 'Contract Id',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'contractId'
								}, {
									text : 'ContractUnion Id',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'contractUnionId'
								}, {
									text : 'Schedule Id',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'contractUnionScheduleId'
								}, {
									text : 'ScheduleoccupationId',
									hidden : true,
									minWidth : 100,
									flex : 1,
									dataIndex : 'contractUnionScheduleOccupationId'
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
									dataIndex : 'scheduleName'
								}, {
									text : 'Occ Code',
									minWidth : 90,
									// flex : 1,
									dataIndex : 'occupationCode'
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
									renderer:  Ext.util.Format.numberRenderer('0.00'),
									// flex : 1,
									dataIndex : 'priorDayElapsedHours'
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
								permissionType : 'HgRestViolationRuleAssignment',
								reference : 'restViolationRuleAssignmentForm'
							} ]
				});