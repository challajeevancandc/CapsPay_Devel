/**
 * Admin's rules - Prod Fee Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.rules.prodfeeassignment.ProdFeeAssignmentForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-prodfeeassignmentform',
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
				fieldLabel : 'Idhg Prod Fee Rule Assignment',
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
				xtype : 'combo',
				fieldLabel : 'Union Local',
				width : '40%',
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
				maxWidth : 300,
				name : 'unionId'
			}, {
				xtype : 'combo',
				fieldLabel : 'Schedule',
				width : '40%',
				maxWidth : 300,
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
				width : '40%',
				maxWidth : 300,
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
				width : '40%',
				maxWidth : 300,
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
				width : '40%',
				maxWidth : 300,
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
				width : '40%',
				maxWidth : 300,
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
				width : '40%',
				maxWidth : 300,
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
				width : '40%',
				maxWidth : 300,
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
			},
			{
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
				xtype : 'checkbox',
				fieldLabel : 'Pay Prod Fee',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'idfrFringeRule'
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