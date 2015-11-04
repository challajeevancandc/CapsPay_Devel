/**
 * Meal Penalty rule assignment form view
 * 
 * @author kshahu
 */

Ext
		.define(
				'CapsPay.view.adminview.rules.mpruleassignment.MPRuleAssignmentForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm',
							'CapsPay.view.common.CustomCombo' ],
					xtype : 'rules-mpruleassignmentform',
					bodyPadding : '5 0 5 10',
					autoScroll : true,
					isDuplicateBtn : false,
					defaults : {
						labelWidth : 110
					},
					fieldDefaults : {
						labelSeparator : ''
					},
					items : [
							{
								xtype : 'container',
								layout : 'column',
								items : [
										{
											columnWidth : .4,
											maxWidth : 320,
											xtype : 'container',
											defaults : {
												labelWidth : 110
											},
											layout : {
												type : 'vbox',
												align : 'stretch',
												pack : 'start'
											},
											items : [
													{
														xtype : 'customtextfield',
														fieldLabel : 'Meal Penalty AssignmentId',
														hidden : true,
														name : 'mealPenaltyAssignmentId'
													},
													{
														xtype : 'customtextfield',
														fieldLabel : 'UpdateCount',
														hidden : true,
														name : 'updateCount'
													},
													{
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
														allowBlank : false,
														forceSelection : true,
														valueField : 'contractUnionId',
														displayField : 'unionId',
														queryMode : 'local',
														name : 'contractUnionId',
														reference : 'contractUnoinLocalCmb',
														listeners : {
															change : 'onContractUnionLocalSelect'
														}
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Schedule',
														maxWidth : 400,
														allowBlank : false,
														bind : {
															store : '{contractUnionScheduleComboListByUnionId}'
														},
														valueField : 'contractUnionScheduleId',
														displayField : 'scheduleName',
														queryMode : 'local',
														forceSelection : true,
														name : 'contractUnionScheduleId',
														reference : 'contractUnoinScheduleCmb',
														listeners : {
															change : 'onContractUnionLocalScheduleSelect'
														}
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Occ Code',
														maxWidth : 400,
														reference : 'scheduleOccupationCmb',
														bind : {
															store : '{contractUnionScheduleOccupationComboListByScheduleId}'
														},
														valueField : 'contractUnionScheduleOccupationId',
														displayField : 'occupationCode',
														queryMode : 'local',
														forceSelection : true,
														name : 'contractUnionScheduleOccupationId'
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Budget',
														valueField : 'value',
														displayField : 'value',
														queryMode : 'local',
														forceSelection : true,
														maxWidth : 300,
														bind : {
															store : '{budgetList}'
														},
														// listConfig : {
														// minWidth : 200
														// },
														name : 'budget'
													}

											]
										}, {/*
											 * xtype : 'customtextarea', //
											 * fieldLabel : 'Max Hourly Rate',
											 * width : '65%', maxWidth : 350,
											 * height : 100, reference :
											 * 'dspDescription', margin : '0 0 0
											 * 10px', name :
											 * 'consecutiveDayRuleDescription'
											 */
											columnWidth : .4,
											margin : '0 0 0 10px',
											xtype : 'customtextarea',
											height : 100,
											reference : 'dspDescription',
											name : 'mpName',
											editable : false
										} ]

							}, {
								xtype : 'combo',
								selectOnFocus : true,
								queryMode : 'local',
								displayField : 'value',
								valueField : 'value',
								fieldLabel : 'Special Rule',
								anchor : '100%',
								maxWidth : 300,
								forceSelection : true,
								listConfig : {
									minWidth : 250
								},
								bind : {
									store : '{specialRuleComboList}'
								},
								name : 'projectSpecialRule'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Work State',
								anchor : '30%',
								maxWidth : 300,
								bind : {
									store : '{stateList}'
								},
								listConfig : {
									minWidth : 200
								},
								valueField : 'state',
								displayField : 'name',
								queryMode : 'local',
								name : 'workState'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Project Category',
								anchor : '30%',
								valueField : 'value',
								displayField : 'value',
								queryMode : 'local',
								forceSelection : true,
								maxWidth : 300,
								bind : {
									store : '{projectCategoryComboList}'
								},
								name : 'projectCategory'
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
								forceSelection : true,
								name : 'workZone',
								reference : 'workZoneCmb'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'Prod',
								anchor : '30%',
								maxWidth : 200,
								valueField : 'prodValue',
								displayField : 'prodValue',
								queryMode : 'local',
								//		listConfig : {
								//			minWidth : 200
								//		},
								bind : {
									store : '{prodComboList}'
								},
								name : 'prod'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								allowBlank : false,
								fieldLabel : 'Meal Penalty Rule',
								anchor : '40%',
								valueField : 'mpRuleId',
								displayField : 'mpName',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{mpRulesComboList}'
								},
								listConfig : {
									minWidth : 400
								},
								name : 'mpRuleId',
								reference : 'mpRuleCmb',
								listeners : {
									select : 'onMpRuleSelect'
								}
							}, {
								xtype : 'container',
								layout : 'hbox',
								padding : '5 5 0 0',
								items : [ {
									xtype : 'displayfield',
									labelWidth : 110,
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