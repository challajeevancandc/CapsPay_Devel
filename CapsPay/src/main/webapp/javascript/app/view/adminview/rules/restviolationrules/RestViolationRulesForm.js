/**
 * Admin's rules - Rest Violation Rules form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-restviolationrulesform',
	bodyPadding : '10 10 20 10',
	isDuplicateBtn : true,
	autoScroll : true,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'// ,
	// labelWidth : 150
	},
	fieldDefaults :{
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

	/*{
		xtype : 'form',
		border : false,
		reference : 'restviolationrulesform',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Rule Name',
			style : 'width:60% !important',
			labelWidth : 130,
			name : 'ruleName'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			style : 'width:60% !important',
			labelWidth : 130,
			name : 'description'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Is Active',
			labelWidth : 130,
			name : 'isActive'
		} ]

	},*/
	//////////////////////////////////////// fieldset ////////////////////////////////////////////////////////
	{
		xtype : 'fieldset',
		border : false,
		layout : {
			type : 'vbox',
			align : 'stretch'
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Rule Name',
			width : '100%',
			maxWidth : 600,
			name : 'ruleName'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Description',
			width : '100%',
			maxWidth : 600,
			name : 'description'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Is Active',
			name : 'isActive'
		}]
	},
	{
		xtype : 'fieldset',
		border : '1 0 0 0',
		style : 'padding-top : 10px;',
		/*bodyStyle : {
			paddingTop : 10
		},*/
		layout : 'column',
		items : [
		         {
			columnWidth : .30,
			xtype : 'container',
			maxWidth : 260,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			defaults:{
				maxWidth : 230
			},
			items : [{
				xtype : 'datefield',
				maxWidth : 260,
				fieldLabel : 'Effective Date',
				value : new Date(),
				format : Helper.getDefaultDateFormat(),
				name : 'effectiveDate'
			},{
				xtype : 'numberfield',
				hideTrigger : true,
				fieldLabel : 'Interval',
				name : 'interval'
			},{
				xtype : 'checkbox',
				fieldLabel : 'Allow Overrides',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'allowOverrides'
			},{
				xtype : 'checkbox',
				fieldLabel : 'Calc On Elapsed',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'calcOnElapsed'
			},{
				xtype : 'displayfield',
				fieldLabel : 'blank',
				labelStyle : 'visibility : hidden;',
				value : 'Period Hrs'
			},{
				xtype : 'numberfield',
				fieldLabel : 'Daily Band 1',
				hideTrigger : true,
				maxLength : 8,
				value : '0.00'
			},{
				xtype : 'numberfield',
				fieldLabel : 'Daily Band 2',
				hideTrigger : true,
				maxLength : 8,
				value : '0.00'
			},{
				xtype : 'numberfield',
				fieldLabel : 'Daily Band 3',
				hideTrigger : true,
				maxLength : 8,
				value : '0.00'
			},{
				xtype : 'displayfield',
				fieldLabel : 'Duration',
				style : 'visibility : hidden',
				value : 'Duration'
			},{
				fieldLabel : 'Weekly 5day Band 1',
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 8,
				value : '0.00'
			},{
				fieldLabel : 'Weekly 5day Band 2',
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 8,
				value : '0.00'
			},{
				fieldLabel : 'Weekly 6day Band',
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 8,
				value : '0.00'
			},{
				fieldLabel : 'Weekly 7day Band',
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 8,
				value : '0.00'
			},{
				fieldLabel : 'Weekly Day1 Start Time',
				xtype : 'numberfield',
				hideTrigger : true,
				maxLength : 8,
				value : '0.00'	
			}]
		},
		{
			columnWidth : .30,
			xtype : 'container',
			margin : '0 0 0 20',
			maxWidth : 250,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			defaults:{
				maxWidth : 250
			},
			items : [{
				xtype : 'combo',
				maxWidth : 250,
				fieldLabel : 'blank',
				labelStyle : 'visibility:hidden',
				labelWidth : 110
			},{
				xtype : 'numberfield',
				hideTrigger : true,
				fieldLabel : 'RV Cap',
				labelWidth : 110,
				// anchor : '35%',
				maxWidth : 250,
				name : 'rvTotalCap'
			},{
				xtype : 'combo',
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
			},{
				xtype : 'checkbox',
				fieldLabel : 'Portal to Portal',
				labelWidth : 110,
				// anchor : '35%',
				// maxWidth : 250,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'portalToPortal'
			},{
				xtype : 'displayfield',
				fieldLabel : 'Penalty Dur'
			},{
				xtype : 'combo',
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
				name:'duration'
			},{
				xtype : 'combo',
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
				name:'duration'
			},{
				xtype : 'combo',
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
				name:'duration'
			},{
				xtype : 'displayfield',
				fieldLabel : 'Payment'
			},{
				xtype : 'combo',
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
				name:'penalty'
			},{
				xtype : 'combo',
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
				name:'penalty'
			},{
				xtype : 'combo',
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
				name:'penalty'
			},{
				xtype : 'combo',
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
				name:'penalty'
			}]
		},
		{
			columnWidth : .30,
			xtype : 'container',
			maxWidth : 250,
			margin : '0 0 0 20',
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			items : [{
						xtype : 'fieldcontainer',
						anchor : '100%',
						layout : 'vbox',
						//margin : '0 0 0 5',
						
						items : [{
							xtype : 'container',
							layout : 'column',
							items : [
							         {
								columnWidth : .15,
								xtype : 'container',
								maxWidth : 70,
								//margin : '0 0 0 10',
								layout : {
									type : 'vbox',
									align : 'stretch'
								},
								items : [
								         
								         {
											xtype : 'label',
											 margin : '0 0 2 0',
											text : 'Incl Travel'
										},{
											xtype : 'checkbox',
											fieldLabel : 'AM',
											labelWidth : 20,
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										},{
											xtype : 'checkbox',
											fieldLabel : 'PM',
											labelWidth : 20,
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}
								         
								         ]
							         },
							         {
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
													},{
														xtype : 'checkbox',
														inputValue : 1,
														uncheckedValue : 0,
														name : ''
													}
													,{
														xtype : 'checkbox',
														inputValue : 1,
														uncheckedValue : 0,
														name : ''
													}
											         
											         ]
										         },
										         {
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
																},
																{
																	xtype : 'numberfield',
																	hideTrigger : true,
																	maxLength : 9,
																	name : ''
																},
																{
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
						}]
						
						
					},
					
					{
						margin : '10 0 0 0',
						xtype : 'displayfield',
						fieldLabel : 'Penalty Pymt'
					},{
						xtype : 'combo',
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
						name:'penalty'
					},{
						xtype : 'combo',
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
						name:'penalty'
					},{
						xtype : 'combo',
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
						name:'penalty'
					},{
						xtype : 'displayfield',
						fieldLabel : 'Length'
					},{
						xtype : 'numberfield',
						hideTrigger : true,
						maxWidth : 70,
						maxLength : 8,
						value : '0.00'
					},{
						xtype : 'numberfield',
						hideTrigger : true,
						maxWidth : 70,
						maxLength : 8,
						value : '0.00'
					},{
						xtype : 'numberfield',
						hideTrigger : true,
						maxWidth : 70,
						maxLength : 8,
						value : '0.00'
					},{
						xtype : 'numberfield',
						hideTrigger : true,
						maxWidth : 70,
						maxLength : 8,
						value : '0.00'
					}]
		}
		         ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 10',
		items : [ {
			xtype : 'displayfield',
			//labelWidth : 110,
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
////////////////////////////////////////fieldset End ////////////////////////////////////////////////////////
	/*
	{
		xtype : 'box',
		hidden : false,
		autoEl : {
			tag : 'hr'
		}
	},*/

	/*{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		// margin : '0 0 0 10',
		items : [ {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'vbox',
			items : [ {
				xtype : 'datefield',
				fieldLabel : 'Effective Date',
				labelWidth : 130,
				// margin : '0 0 0 10',
				// width : '35%',
				maxWidth : 250,
				value : new Date(),
				format : Helper.getDefaultDateFormat(),
				name : 'effectiveDate'
			}, {
				xtype : 'numberfield',
				hideTrigger : true,
				fieldLabel : 'Interval',
				labelWidth : 130,
				// anchor : '35%',
				maxWidth : 250,
				name : 'interval'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Allow Overrides',
				labelWidth : 130,
				// anchor : '35%',
				// maxWidth : 250,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'allowOverrides'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Calc On Elapsed',
				labelWidth : 130,
				// anchor : '35%',
				// maxWidth : 250,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'calcOnElapsed'
			} ]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'vbox',
			margin : '0 0 0 10',
			items : [

			{
				xtype : 'container',
				defaults : {
				// padding : '5 0 0 10'
				},
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'blank',
					labelStyle : 'visibility:hidden',
					labelWidth : 110
				}, {
					// columnWidth : .02,
					xtype : 'combo',
					maxWidth : 250,
				}

				]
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
			} ]
		}, {
			xtype : 'fieldcontainer',
			anchor : '100%',
			layout : 'vbox',
			margin : '0 0 0 5',
			
			items : [{
				xtype : 'container',
				layout : 'column',
				items : [
				         {
					columnWidth : .15,
					maxWidth : 50,
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [
					         
					         {
								xtype : 'label',
								text : 'Incl Travel'
							},{
								xtype : 'checkbox',
								fieldLabel : 'AM',
								inputValue : 1,
								uncheckedValue : 0,
								name : ''
							},{
								xtype : 'checkbox',
								fieldLabel : 'PM',
								inputValue : 1,
								uncheckedValue : 0,
								name : ''
							}
					         
					         ]
				         },
				         {
								columnWidth : .15,
								maxWidth : 50,
								margin : '0 0 0 10',
								layout : {
									type : 'vbox',
									align : 'stretch'
								},
								items : [
								         
								         {
								        	 xtype : 'label',
												text : 'Incl Makeup'
										},{
											xtype : 'checkbox',
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}
										,{
											xtype : 'checkbox',
											margin : '0 0 0 30',
											inputValue : 1,
											uncheckedValue : 0,
											name : ''
										}
								         
								         ]
							         },
							         {
											columnWidth : .15,
											maxWidth : 50,
											margin : '0 0 0 10',
											layout : {
												type : 'vbox',
												align : 'stretch'
											},
											items : [
											         
											         {
											        	 xtype : 'label',
														 text : 'Adj Hrs'
													},
													{
														xtype : 'numberfield',
														hideTrigger : true,
														maxLength : 9,
														name : ''
													},
													{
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
				labelWidth : 180,
				margin : '0 0 0 10',
				name : ''
			}]
			
			
			
			
			
			
			
			
			items : [ {
				xtype : 'container',
				defaults : {
					padding : '0 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : '',
					labelStyle : 'visibility:hidden',
					labelWidth : 10
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 10',
					text : 'Incl Travel'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 10',
					text : 'Incl Makeup'
				}, {
					columnWidth : .02,
					xtype : 'label',
					margin : '0 0 0 10',
					text : 'Adj Hrs'
				}

				]
			}, {
				xtype : 'container',
				defaults : {
					padding : '0 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'AM',
					labelWidth : 15
				}, {
					columnWidth : .02,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : ''
				}, {
					columnWidth : .02,
					xtype : 'checkbox',
					margin : '0 0 0 30',
					inputValue : 1,
					uncheckedValue : 0,
					name : ''
				}, {
					columnWidth : .02,
					xtype : 'numberfield',
					hideTrigger : true,
					margin : '0 0 0 30',
					maxLength : 9,
					name : ''
				}

				]
			}, {
				xtype : 'container',
				defaults : {
					padding : '5 0 0 10'
				},
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'PM',
					labelWidth : 15
				}, {
					columnWidth : .02,
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					name : ''
				}, {
					columnWidth : .02,
					xtype : 'checkbox',
					margin : '0 0 0 30',
					inputValue : 1,
					uncheckedValue : 0,
					name : ''
				}, {
					columnWidth : .02,
					xtype : 'numberfield',
					hideTrigger : true,
					margin : '0 0 0 30',
					maxLength : 9,
					name : ''
				}

				]
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Commercial Multi-Band',
				labelWidth : 180,
				margin : '0 0 0 10',
				name : ''
			} ]
		} ]
	},

	 Daily Band Period, Pension Duration and Payment 
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Daily Band',
			labelStyle : 'visibility:hidden',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'label',
			text : 'Period Hrs'
		}, {
			columnWidth : .25,
			xtype : 'label',
			//padding : '5 0 0 30',
			text : 'Penalty Dur'
		}, {
			columnWidth : .25,
			xtype : 'label',
			//padding : '5 0 0 50',
			text : 'Penalty Pymt'
		} ]
	}, {
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Daily Band 1',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		}, {
			columnWidth : .25,
			padding : '0 0 0 30',
			xtype : 'combo',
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
			name:'duration'
		}, {
			columnWidth : .25,
			padding : '0 0 0 50',
			xtype : 'combo',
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
			name:'penalty'
		} ]
	}, {
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Daily Band 2',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		}, {
			columnWidth : .25,
			padding : '0 0 0 30',
			xtype : 'combo',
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
			name:'duration'
		}, {
			columnWidth : .25,
			padding : '0 0 0 50',
			xtype : 'combo',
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
			name:'penalty'
		} ]
	}, {
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Daily Band 3',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		}, {
			columnWidth : .25,
			padding : '0 0 0 30',
			xtype : 'combo',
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
			name:'duration'
		}, {
			columnWidth : .25,
			padding : '0 0 0 50',
			xtype : 'combo',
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
			name:'penalty'
		} ]
	},
	 Daily Band ends 

	 Weekly 5 day Band durtion, payment, length 
	{
		xtype : 'container',
		defaults : {
			padding : '20 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Weekly Band',
			labelStyle : 'visibility:hidden',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'label',
			text : 'Duration'
		}, {
			columnWidth : .25,
			xtype : 'label',
			padding : '20 0 0 30',
			text : 'Payment'
		}, {
			columnWidth : .15,
			xtype : 'label',
			padding : '20 0 0 50',
			text : 'Length'
		} ]
	}, {
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Weekly 5day Band 1',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		}, {
			columnWidth : .25,
			padding : '0 0 0 30',
			xtype : 'combo',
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
			name:'penalty'
		}, {
			columnWidth : .15,
			padding : '0 0 0 50',
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		} ]
	}, {
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Weekly 5day Band 2',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		}, {
			columnWidth : .25,
			padding : '0 0 0 30',
			xtype : 'combo',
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
			name:'penalty'
		}, {
			columnWidth : .15,
			padding : '0 0 0 50',
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		} ]
	}, {
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Weekly 6day Band',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		}, {
			columnWidth : .25,
			padding : '0 0 0 30',
			xtype : 'combo',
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
			name:'penalty'
		}, {
			columnWidth : .15,
			padding : '0 0 0 50',
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		} ]
	}, {
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Weekly 7day Band',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		}, {
			columnWidth : .25,
			padding : '0 0 0 30',
			xtype : 'combo',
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
			name:'penalty'
		}, {
			columnWidth : .15,
			padding : '0 0 0 50',
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		} ]
	}, {
		xtype : 'container',
		defaults : {
			padding : '0 0 0 0',
			labelSeparator : ''
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Weekly Day1 Start Time',
			labelWidth : 130
		}, {
			columnWidth : .10,
			xtype : 'numberfield',
			hideTrigger : true,
			maxWidth : 100,
			maxLength : 8,
			value : '0.00'
		} ]
	},
	 Weekly 5 day Band ends */

	/*{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 10',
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
	} ]*/
	]
});