/**
 * Admin's rules - Rest Violation Rule Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignmentForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'rules-restviolationruleassignmentform',
					bodyPadding : '5 0 5 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150
					},
					fieldDefaults : {
						labelSeparator : ''
					},
					items : [
					/* hidden field is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'RVRuleAssignment Id',
						hidden : true,
						name : 'restViolationRuleAssignmentId',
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
								labelWidth : 150
							},
							items : [ {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Union Local',
								bind : {
									store : '{contractUnionComboListByContractId}'
								},
								listConfig : {
									minWidth : 300
								},
								maxWidth : 400,
								valueField : 'contractUnionId',
								displayField : 'unionId',
								queryMode : 'local',
								name : 'contractUnionId',
								reference : 'contractUnoinLocalCmb',
								listeners : {
									select : 'onContractUnionLocalSelect',
									blur : 'onContractUnionLocalBlur'
								}
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Schedule',
								maxWidth : 400,
								bind : {
									store : '{contractUnionScheduleComboListByUnionId}'
								},
								valueField : 'contractUnionScheduleId',
								displayField : 'scheduleCode',
								queryMode : 'local',
								name : 'contractUnionScheduleId',
								reference : 'contractUnoinScheduleCmb',
								listeners : {
									select : 'onContractUnionLocalScheduleSelect',
									blur : 'onContractUnionLocalScheduleBlur'
								}
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Occ Code',
								maxWidth : 400,
								bind : {
									store : '{contractUnionScheduleOccupationComboListByScheduleId}'
								},
								valueField : 'contractUnionScheduleOccupationId',
								displayField : 'occupationCode',
								tpl: Ext.create('Ext.XTemplate',
						                  '<tpl for=".">',
						                   '<div class="x-boundlist-item">',
						                     '{occupationCode} - {description}',
						                   '</div>',
						                  '</tpl>'
								),
								queryMode : 'local',
								reference : 'scheduleOccupationCmb',
								name : 'contractUnionScheduleOccupationId'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Budget',
								bind : {
									store : '{budgetList}'
								},
								listConfig : {
									minWidth : 300
								},
								maxWidth : 400,
								valueField : 'lookupId',
								displayField : 'value',
								queryMode : 'local',
								reference : 'budgetCombo',
								name : 'budgetTypeId'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								queryMode : 'local',
								displayField : 'value',
								valueField : 'value',
								fieldLabel : 'Special Rule',
								anchor : '100%',
								maxWidth : 300,
								listConfig : {
									minWidth : 250
								},
								bind : {
									store : '{specialRuleComboList}'
								},
								reference : 'projectSpecialRuleCombo',
								name : 'projectSpecialRule'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Project Category',
								anchor : '30%',
								valueField : 'lookupId',
								displayField : 'value',
								queryMode : 'local',
								maxWidth : 300,
								bind : {
									store : '{projectCategoryComboList}'
								},
								reference : 'projectCategoryCombo',
								name : 'projectCategoryId'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Work Zone',
								maxWidth : 400,
								bind : {
									store : '{workZoneComboList}'
								},
								listConfig : {
									minWidth : 300
								},
								valueField : 'workZone',
								displayField : 'workZone',
								queryMode : 'local',
								name : 'workZone',
								reference : 'workZoneCmb'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Prod',
								anchor : '30%',
								valueField : 'prodValue',
								displayField : 'prodValue',
								queryMode : 'local',
								maxWidth : 300,
								bind : {
									store : '{prodComboList}'
								},
								name : 'prod'
							}, {
								xtype : 'customnumberfield',
								fieldLabel : 'Prior Day Elapsed Hours',
								maxLength : 5,
								decimalPrecision : 2,
								width : 220,
								anchor : '40%',
								name : 'priorDayElapsedHours'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								queryMode : 'local',
								displayField : 'description',
								valueField : 'dayNumber',
								fieldLabel : 'Day Number',
								anchor : '100%',
								maxWidth : 300,
								bind : {
									store : '{dayNumberComboList}'
								},
								name : 'dayNumber'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								queryMode : 'local',
								displayField : 'dayOfWeekDescription',
								valueField : 'dayOfWeek',
								fieldLabel : 'Day of Week',
								anchor : '100%',
								maxWidth : 300,
								bind : {
									store : '{dayOfWeekComboList}'
								},
								name : 'dayOfWeek'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								allowBlank : false,
								fieldLabel : 'Rest Violation Rule',
								anchor : '40%',
								maxWidth : 170,
								valueField : 'restViolationRuleId',
								displayField : 'ruleName',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationRulesComboList}'
								},
								listConfig : {
									minWidth : 300
								},
								name : 'restViolationRuleId',
								reference : 'restViolationRulecmb',
								listeners : {
									change : 'onRestViolationRuleSelect'
								}
							} ]
						}, {
							columnWidth : .4,
							margin : '0 0 0 10',
							xtype : 'customtextarea',
							height : 100,
							maxWidth : 350,
							width : '65%',
							reference : 'dspDescription',
							editable : false,
							name : 'ruleName'
						}

						]
					},  {
						xtype : 'container',
						layout : 'hbox',
						padding : '5 5 0 0',
						items : [ {
							xtype : 'displayfield',
							labelWidth : 150,
							fieldLabel : 'Last updated By'
						}, {
							xtype : 'displayfield',
							name : 'userId'
						}, {
							xtype : 'displayfield',
							labelSeparator : '',
							margin : '0 0 0 10',
							labelWidth : 15,
							fieldLabel : ' @ '
						}, {
							xtype : 'displayfield',
							margin : '0 0 0 10',
							name : 'updateDatetime'
						} ]
					} ]
				});