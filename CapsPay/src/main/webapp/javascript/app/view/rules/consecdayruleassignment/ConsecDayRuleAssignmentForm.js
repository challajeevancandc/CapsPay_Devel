/**
 * Admin's rules - Consec Day Rule Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.rules.consecdayruleassignment.ConsecDayRuleAssignmentForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-consecdayruleassignmentform',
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
				fieldLabel : 'Idhg Consec Day Rule Assignment',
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
						/*bind : {
							store : '{}'
						},*/
						maxWidth : 160,
						name : 'unionId'
					}, {
						xtype : 'combo',
						fieldLabel : 'Schedule',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'idschedule',
						displayField : 'idschedule',
						reference : 'scheduleCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
					/*	bind : {
							store : '{}'
						},*/
						name : 'idschedule'
					}, {
						xtype : 'combo',
						fieldLabel : 'Occ Code',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'idscheduleoccupation',
						displayField : 'idscheduleoccupation',
						reference : 'occCodeCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'idscheduleoccupation'
					}, {
						xtype : 'combo',
						fieldLabel : 'Budget',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'budget',
						displayField : 'budget',
						reference : 'budgetCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'budget'
					}, {
						xtype : 'combo',
						fieldLabel : 'Special Rule',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'projectSpecialRule',
						displayField : 'projectSpecialRule',
						reference : 'projectSpecialRuleCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'projectSpecialRule'
					}, {
						xtype : 'combo',
						fieldLabel : 'Project Category',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'projectCategory',
						displayField : 'projectCategory',
						reference : 'projectCategoryCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'projectCategory'
					}, {
						xtype : 'combo',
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
						fieldLabel : 'Prod',
						anchor : '40%',
						maxWidth : 160,
						valueField : 'prod',
						displayField : 'prod',
						reference : 'prodCmb',
						queryMode : 'local',
						listConfig : {
							minWidth : 300
						},
						/*bind : {
							store : '{}'
						},*/
						name : 'prod'
					} ]
				}, {
					xtype : 'customtextarea',
					// fieldLabel : 'Max Hourly Rate',
					width : '65%',
					maxWidth : 350,
					height : 100,
					margin : '0 0 0 10px',
					name : ''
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
					maxWidth : 300,
					name : 'dayType'
				}, {
					xtype : 'combo',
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
					margin:'0 0 0 10px',
					name : 'dayType1'
				} ]
			}, {
				xtype : 'combo',
				fieldLabel : 'Day Number',
				width : '40%',
				maxWidth : 300,
				valueField : 'dayNumber',
				displayField : 'dayNumber',
				reference : 'dayNumberCmb',
				queryMode : 'local',
				listConfig : {
					minWidth : 300
				},
				/*bind : {
					store : '{}'
				},*/
				name : 'dayNumber'
			}, {
				xtype : 'combo',
				fieldLabel : 'Day of Week',
				width : '40%',
				maxWidth : 300,
				valueField : 'dayOfWeek',
				displayField : 'dayOfWeek',
				reference : 'dayOfWeekCmb',
				queryMode : 'local',
				listConfig : {
					minWidth : 300
				},
				/*bind : {
					store : '{}'
				},*/
				name : 'dayOfWeek'
			}, {
				xtype : 'combo',
				fieldLabel : 'Consec Day Rule',
				width : '40%',
				maxWidth : 300,
				valueField : 'idhgConsecDayRule',
				displayField : 'idhgConsecDayRule',
				reference : 'ConsecDayRuleCmb',
				queryMode : 'local',
				listConfig : {
					minWidth : 300
				},
				/*bind : {
					store : '{}'
				},*/
				name : 'idhgConsecDayRule'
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