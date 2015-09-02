/**
 * Admin's rules - Rest Violation Rules form
 * 
 * @author svangara
 */

Ext
		.define(
				'CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'rules-restviolationrulesform',
					bodyPadding : '5 10 5 10',
					isDuplicateBtn : true,
					autoScroll : true,
					defaults : {
						xtype : 'customtextfield',
						layout : 'anchor'// ,
					// labelWidth : 150
					},
					fieldDefaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [

					// {
					// xtype : 'form',
					// border : false,
					// reference : 'restviolationrulesdetailsform',
					// items : []
					//
					// },

					/*
					 * { xtype : 'form', border : false, reference :
					 * 'restviolationrulesform', items : [ { xtype :
					 * 'customtextfield', fieldLabel : 'Rule Name', style :
					 * 'width:60% !important', labelWidth : 130, name :
					 * 'ruleName' }, { xtype : 'customtextarea', fieldLabel :
					 * 'Description', style : 'width:60% !important', labelWidth :
					 * 130, name : 'description' }, { xtype : 'checkbox',
					 * fieldLabel : 'Is Active', labelWidth : 130, name :
					 * 'isActive' } ]
					 *  },
					 */
					// ////////////////////////////////////// fieldset
					// ////////////////////////////////////////////////////////
					{
						xtype : 'fieldset',
						border : false,
						layout : {
							type : 'vbox',
							align : 'stretch'
						},
						items : [ {
							xtype : 'customtextfield',
							fieldLabel : 'Rule Name',
							width : '100%',
							maxWidth : 600,
							name : 'ruleName'
						}, {
							xtype : 'customtextarea',
							fieldLabel : 'Description',
							grow      : true,
							height : 40,
							width : '100%',
							maxWidth : 600,
							name : 'description'
						}, {
							xtype : 'checkbox',
							fieldLabel : 'Is Active',
							name : 'isActive'
						} ]
					},
					
					/*{
						xtype : 'fieldset',
						border : false,
						layout : {
							type : 'column',
							align : 'stretch'
						},
						items : [ {
							columnWidth : 0.5,
							maxWidth : 530,
							xtype : 'container',
							items : [{
								xtype : 'customtextfield',
							fieldLabel : 'Rule Name',
							width : '100%',
							maxWidth : 530,
							name : 'ruleName'
							},{
								xtype : 'checkbox',
								fieldLabel : 'Is Active',
								name : 'isActive',
								inputValue : 1,
								uncheckedValue : 0
							}]
							xtype : 'customtextfield',
							fieldLabel : 'Rule Name',
							width : '100%',
							maxWidth : 600,
							name : 'ruleName'
						}, {
							columnWidth : 0.5,
							xtype : 'customtextarea',
							fieldLabel : 'Description',
							labelWidth : 100,
							margin : '0 0 0 20',
							width : '100%',
							maxWidth : 600,
							name : 'description'
						}
						, {
							xtype : 'checkbox',
							fieldLabel : 'Is Active',
							name : 'isActive'
						} 
						]
					}, */
					
					{
						xtype : 'fieldset',
						//border : '1 0 0 0',
						style : 'padding-top : 5px;',
						/*
						 * bodyStyle : { paddingTop : 10 },
						 */
						layout : 'column',
						items : [ {
							columnWidth : .30,
							xtype : 'container',
							maxWidth : 260,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							defaults : {
								maxWidth : 230
							},
							items : [ {
								xtype : 'datefield',
								maxWidth : 260,
								fieldLabel : 'Effective Date',
								format : Helper.getDefaultDateFormat(),
								name : 'effectiveDate'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								fieldLabel : 'Interval',
								name : 'interval'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Allow Overrides',
								inputValue : 1,
								uncheckedValue : 0,
								name : 'allowOverrides'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Calc On Elapsed',
								inputValue : 1,
								uncheckedValue : 0,
								name : 'calcOnElapsed'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'blank',
								labelStyle : 'visibility : hidden;',
								value : 'Period Hrs'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Daily Band 1',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Daily Band 2',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								fieldLabel : 'Daily Band 3',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Duration',
								style : 'visibility : hidden',
								value : 'Duration'
							}, {
								fieldLabel : 'Weekly 5day Band 1',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								fieldLabel : 'Weekly 5day Band 2',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								fieldLabel : 'Weekly 6day Band',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								fieldLabel : 'Weekly 7day Band',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							}, {
								fieldLabel : 'Weekly Day1 Start Time',
								xtype : 'numberfield',
								hideTrigger : true,
								maxLength : 8,
								value : '0.00'
							} ]
						}, {
							columnWidth : .30,
							xtype : 'container',
							margin : '0 0 0 20',
							maxWidth : 250,
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							defaults : {
								maxWidth : 250
							},
							items : [ {
								xtype : 'combo',
								selectOnFocus : true,
								maxWidth : 250,
								fieldLabel : 'blank',
								labelStyle : 'visibility:hidden',
								labelWidth : 110
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								fieldLabel : 'RV Cap',
								labelWidth : 110,
								// anchor : '35%',
								maxWidth : 250,
								name : 'rvTotalCap'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								fieldLabel : 'RV Multiplier Cap',
								labelWidth : 110,
								// anchor : '35%',
								maxWidth : 200,
								valueField : 'rvMultiplierCap',
								displayField : 'rvMultiplierCapDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{rvMultiplierCapList}'
								},
								// listConfig : {
								// minWidth : 200
								// },
								name : 'rvMultiplierCap'
							}, {
								xtype : 'checkbox',
								fieldLabel : 'Portal to Portal',
								labelWidth : 110,
								// anchor : '35%',
								// maxWidth : 250,
								inputValue : 1,
								uncheckedValue : 0,
								name : 'portalToPortal'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Penalty Dur'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'duration',
								displayField : 'durationDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationDurationList}'
								},
								listConfig : {
									minWidth : 600
								},
								name : 'duration'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'duration',
								displayField : 'durationDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationDurationList}'
								},
								listConfig : {
									minWidth : 600
								},
								name : 'duration'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'duration',
								displayField : 'durationDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationDurationList}'
								},
								listConfig : {
									minWidth : 600
								},
								name : 'duration'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Payment'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							} ]
						}, {
							columnWidth : .30,
							xtype : 'container',
							maxWidth : 250,
							margin : '0 0 0 20',
							layout : {
								type : 'vbox',
								align : 'stretch'
							},
							items : [ {
								xtype : 'fieldcontainer',
								anchor : '100%',
								layout : 'vbox',
								// margin : '0 0 0 5',

								items : [ {
									xtype : 'container',
									layout : 'column',
									items : [ {
										columnWidth : .15,
										xtype : 'container',
										maxWidth : 70,
										// margin : '0 0 0 10',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [

										{
											xtype : 'label',
											margin : '0 0 2 0',
											text : 'Incl Travel'
										}, {
											xtype : 'checkbox',
											fieldLabel : 'AM',
											labelWidth : 20,
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}, {
											xtype : 'checkbox',
											fieldLabel : 'PM',
											labelWidth : 20,
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}

										]
									}, {
										columnWidth : .15,
										xtype : 'container',
										maxWidth : 80,
										margin : '0 0 0 10',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [

										{
											xtype : 'label',
											margin : '0 0 2 0',
											text : 'Incl Makeup'
										}, {
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}, {
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}

										]
									}, {
										columnWidth : .15,
										xtype : 'container',
										maxWidth : 70,
										margin : '0 0 0 10',
										layout : {
											type : 'vbox',
											align : 'stretch'
										},
										items : [

										{
											xtype : 'label',
											margin : '0 0 2 0',
											text : 'Adj Hrs'
										}, {
											xtype : 'numberfield',
											hideTrigger : true,
											maxLength : 9,
											name : ''
										}, {
											xtype : 'numberfield',
											hideTrigger : true,
											maxLength : 9,
											name : ''
										}

										]
									}

									]
								}, {
									xtype : 'checkbox',
									fieldLabel : 'Commercial Multi-Band',
									labelWidth : 140,
									name : ''
								} ]

							},

							{
								margin : '10 0 0 0',
								xtype : 'displayfield',
								fieldLabel : 'Penalty Pymt'
							}, {
								xtype : 'combo',
								//margin : '5 0 0 0',
								selectOnFocus : true,
								maxWidth : 250,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								maxWidth : 250,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'combo',
								selectOnFocus : true,
								maxWidth : 250,
								valueField : 'penalty',
								displayField : 'penaltyDesc',
								queryMode : 'local',
								forceSelection : true,
								bind : {
									store : '{restViolationPenaltyList}'
								},
								listConfig : {
									minWidth : 550
								},
								name : 'penalty'
							}, {
								xtype : 'displayfield',
								fieldLabel : 'Length'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								maxWidth : 70,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								maxWidth : 70,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								maxWidth : 70,
								maxLength : 8,
								value : '0.00'
							}, {
								xtype : 'numberfield',
								hideTrigger : true,
								maxWidth : 70,
								maxLength : 8,
								value : '0.00'
							} ]
						} ]
					}, {
						xtype : 'container',
						layout : 'hbox',
						padding : '0 5 0 10',
						items : [ {
							xtype : 'displayfield',
							// labelWidth : 110,
							fieldLabel : 'Last updated By'
						}, {
							xtype : 'displayfield',
							name : 'updateUser'
						}, {
							xtype : 'displayfield',
							labelSeparator : '',
							margin : '0 0 0 0',
							labelWidth : 15,
							fieldLabel : ' @ '
						}, {
							xtype : 'displayfield',
							margin : '0 0 0 10',
							name : 'updateDatetime'
						} ]
					}
					// //////////////////////////////////////fieldset End
					
					]
				});