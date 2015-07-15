/**
 * Admin's rules - Rest Violation Rule Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.rules.restviolationruleassignment.RestViolationRuleAssignmentForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'rules-restviolationruleassignmentform',
					bodyPadding : '10 10 20 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						labelWidth : 130
					},
					items : [
					/* hidden field is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'IdhgRVRuleAssignment',
						hidden : true,
						name : 'id',
						anchor : '70%'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount',
						anchor : '70%'
					},
					/* eof the hidden field */
					{
						xtype : 'fieldcontainer',
						anchor : '100%',
						layout : 'hbox',
						items : [ {
							xtype : 'container',
							anchor : '100%',
							layout : 'anchor',
							defaults : {
								labelWidth : 130
							},
							items : [ {
								xtype : 'combo',
								fieldLabel : 'Union Local',
								anchor : '40%',
								valueField : 'unionId',
								displayField : 'unionId',
								reference : 'UnionLocalCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								maxWidth : 170,
								name : 'unionId'
							}, {
								xtype : 'combo',
								fieldLabel : 'Schedule',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'idschedule',
								displayField : 'idschedule',
								reference : 'scheduleCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'idschedule'
							}, {
								xtype : 'combo',
								fieldLabel : 'Occ Code',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'idscheduleoccupation',
								displayField : 'idscheduleoccupation',
								reference : 'occCodeCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'idscheduleoccupation'
							}, {
								xtype : 'combo',
								fieldLabel : 'Budget',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'budget',
								displayField : 'budget',
								reference : 'budgetCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'budget'
							}, {
								xtype : 'combo',
								fieldLabel : 'Special Rule',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'projectSpecialRule',
								displayField : 'projectSpecialRule',
								reference : 'projectSpecialRuleCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'projectSpecialRule'
							}, {
								xtype : 'combo',
								fieldLabel : 'Project Category',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'projectCategory',
								displayField : 'projectCategory',
								reference : 'projectCategoryCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'projectCategory'
							}, {
								xtype : 'combo',
								fieldLabel : 'Work Zone',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'workZone',
								displayField : 'workZone',
								reference : 'workZoneCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'workZone'
							}, {
								xtype : 'combo',
								fieldLabel : 'Prod',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'prod',
								displayField : 'prod',
								reference : 'prodCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'prod'
							}, {
								xtype : 'combo',
								fieldLabel : 'Prior Day Elapsed Hours',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'priorDayElapsedHrs',
								displayField : 'priorDayElapsedHrs',
								reference : 'priorDayElapsedHrsCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'priorDayElapsedHrs'
							}, {
								xtype : 'combo',
								fieldLabel : 'Day Number',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'dayNumber',
								displayField : 'dayNumber',
								reference : 'dayNumberCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'dayNumber'
							}, {
								xtype : 'combo',
								fieldLabel : 'Day of Week',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'dayOfWeek',
								displayField : 'dayOfWeek',
								reference : 'dayOfWeekCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'dayOfWeek'
							}, {
								xtype : 'combo',
								fieldLabel : 'Rest Violation Rule',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'idhgRestViolationRule',
								displayField : 'idhgRestViolationRule',
								reference : 'restViolationRuleCmb',
								queryMode : 'local',
								listConfig : {
									minWidth : 300
								},
								/*
								 * bind : { store : '{}' },
								 */
								name : 'idhgRestViolationRule'
							} ]
						}, {
							xtype : 'customtextarea',
							// fieldLabel : 'Max Hourly Rate',
							width : '65%',
							maxWidth : 350,
							height : 100,
							margin : '0 0 0 20px',
							name : ''
						}

						]
					}, {
						xtype : 'container',
						layout : 'hbox',
						padding : '5 5 0 0',
						// anchor : '80%',
						items : [ {
							xtype : 'displayfield',
							fieldLabel : 'Last updated By'
						}, {
							xtype : 'tbspacer',
							width : 5
						}, {
							xtype : 'displayfield',
							name : 'updateUser'
						}, {
							xtype : 'tbspacer',
							width : 50
						}, {
							xtype : 'label',
							text : ' @ '
						}, {
							xtype : 'tbspacer',
							width : 5
						}, {
							xtype : 'displayfield',
							fieldLabel : '',
							name : 'updateDatetime'
						} ]
					} ]
				});