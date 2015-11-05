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
				fieldLabel : 'Idhg Change Of Day Rule Assignment',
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
						anchor : '40%',
						valueField : 'contractUnionId',
						displayField : 'unionId',
						queryMode : 'local',
						name : 'contractUnionId',
						reference : 'contractUnoinLocalCmb',
						bind : {
							store : '{contractUnionComboListByContractId}'
						},
						maxWidth : 160,
						listeners : {
							change : 'onContractUnionLocalSelect'
						}
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Schedule',
						anchor : '40%',
						maxWidth : 160,
//						listConfig : {
//							minWidth : 300
//						},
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
						anchor : '40%',
						maxWidth : 160,
						listConfig : {
							minWidth : 300
						},
						reference : 'scheduleOccupationCmb', 
						bind : {
							store : '{contractUnionScheduleOccupationComboListByScheduleId}'
						},
						valueField : 'contractUnionScheduleOccupationId',
						displayField : 'occupationCode',
						queryMode : 'local',
						forceSelection : true,
						name : 'contractUnionScheduleOccupationId'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Budget',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'value',
						displayField : 'value',
						queryMode : 'local',
						forceSelection : true,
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
						fieldLabel : 'Special Rule',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'value',
						displayField : 'value',
						queryMode : 'local',
						forceSelection : true,
						listConfig : {
							minWidth : 250
						},
						bind : {
							store : '{specialRuleList}'
						},
						name : 'projectSpecialRule'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Project Category',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'value',
						displayField : 'value',
						queryMode : 'local',
						forceSelection : true,
//						listConfig : {
//							minWidth : 250
//						},
						bind : {
							store : '{projectCategoryList}'
						},
						name : 'projectCategory'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Work Zone',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'workZone',
						displayField : 'workZone',
						reference : 'workZoneCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'workZone'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Prod',
						anchor : '30%',
						width : 200,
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
					name : 'ruleName'
				}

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
					fieldLabel : 'Day Type',
					/*bind : {
						store : '{}'
					},*/
					listConfig : {
						minWidth : 300
					},
					valueField : 'dayType',
					displayField : 'dayType',
					queryMode : 'local',
					width : '50%',
					maxWidth : 305,
					name : 'dayType'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					/*bind : {
						store : '{}'
					},*/
					listConfig : {
						minWidth : 300
					},
					valueField : 'dayType1',
					displayField : 'dayType1',
					queryMode : 'local',
					width : '50%',
					maxWidth : 170,
					margin:'0 0 0 10',
					name : 'dayType1'
				} ]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Day Number',
				width : '40%',
				maxWidth : 305,
				valueField : 'dayNumber',
			    displayField : 'description',
				queryMode : 'local',
				forceSelection : true,
//				listConfig : {
//					minWidth : 300
//				},
				bind : {
					store : '{dayNumberComboList}'
			    },
				name : 'dayNumber'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Day of Week',
				width : '40%',
				maxWidth : 305,
				valueField : 'dayOfWeek',
				displayField : 'dayOfWeekDescription',
				queryMode : 'local',
				forceSelection : true,
//				listConfig : {
//					minWidth : 200
//				},
				bind : {
					store : '{dayOfWeekList}'
				},
				name : 'dayOfWeek'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Change Of Day Rule',
				width : '40%',
				maxWidth : 305,
				valueField : 'changeOfDayId',
				displayField : 'ruleName',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{changeOfDayList}'
				},
				listConfig : {
					minWidth : 300
				},
				name : 'changeOfDayId',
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
			} ]
		});