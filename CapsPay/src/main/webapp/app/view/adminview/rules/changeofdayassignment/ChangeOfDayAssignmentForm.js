/**
 * Admin's rules - Change Of Day Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.changeofdayassignment.ChangeOfDayAssignmentForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-changeofdayassignmentform',
			bodyPadding : '5 0 5 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 130
			},
			fieldDefaults : {
				labelSeparator : ''
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'ChangeOfDayRuleAssignment Id',
				hidden : true,
				name : 'changeOfDayRuleAssignmentId',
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
				margin : '0 0 0 0',
				items : [ {
					xtype : 'container',
					anchor : '100%',
					layout : 'anchor',
					defaults : {
						labelWidth : 130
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
					}, {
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
					}, {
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
						tpl: Ext.create('Ext.XTemplate',
				                  '<tpl for=".">',
				                   '<div class="x-boundlist-item">',
				                     '{occupationCode} - {description}',
				                   '</div>',
				                  '</tpl>'
						),
						queryMode : 'local',
						forceSelection : true,
						reference : 'scheduleOccupationCmb',
						name : 'contractUnionScheduleOccupationId'
					}, {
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
//						listConfig : {
//							minWidth : 200
//						},
						name : 'budget'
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
//						listConfig : {
//							minWidth : 200
//						},
						bind : {
							store : '{prodComboList}'
						},
						name : 'prod'
					} ]
				}, {
					xtype : 'customtextarea',
					// fieldLabel : 'Max Hourly Rate',
					width : '65%',
					maxWidth : 350,
					height : 100,
					reference : 'changeOfDayDescription',
					margin : '0 0 0 10px',
					editable : false,
					name : 'ruleName'			
				/*
					xtype : 'customtextarea',
					// fieldLabel : 'Max Hourly Rate',
					width : '65%',
					maxWidth : 350,
					height : 100,
					reference : 'changeOfDayDescription',
					margin : '0 0 0 10px',
					name : 'ruleName'
				*/}

				]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				anchor : '100%',
				defaults : {
					labelWidth : 130
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					allowBlank : false,
					fieldLabel : 'Day Type',
					valueField : 'workStatus',
					displayField : 'workStatusDescription',
					queryMode : 'local',
					maxWidth : 300,
					reference : 'dayTypeCmb',
					bind : {
						store : '{dayTypeComboList}'
					},
					listConfig : {
						minWidth : 250
					},
					name : 'dayType',
					listeners : {
						change : 'onDayTypeSelect'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					queryMode : 'local',
					displayField : 'workStatusDescription',
					valueField : 'workStatusDescription',
					padding : '0 0 0 20',
					 bind : {
					 store : '{dayTypeStatusComboList}'
					 },
					width : '30%',
					width : 150,
					name : 'workStatusDescription'
				} ]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				queryMode : 'local',
				displayField : 'description',
				valueField : 'dayNumber',
				fieldLabel : 'Day Number',
				anchor : '100%',
				maxWidth : 300,
				forceSelection : true,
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
				forceSelection : true,
				bind : {
					store : '{dayOfWeekComboList}'
				},
				name : 'dayOfWeek'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Change Of Day Rule',
				width : '40%',
				maxWidth : 305,
				allowBlank : false,
				valueField : 'changeOfDayRuleId',
				displayField : 'ruleName',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{changeOfDayList}'
				},
				listConfig : {
					minWidth : 300
				},
				name : 'changeOfDayRuleId',
				listeners : {
					select : 'onChangeOfDaySelect'
				}
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [ {
					xtype : 'displayfield',
					labelWidth : 130,
					fieldLabel : 'Last updated By'
				}, {
					xtype : 'displayfield',
					name : 'userId'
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
			} ]
		});