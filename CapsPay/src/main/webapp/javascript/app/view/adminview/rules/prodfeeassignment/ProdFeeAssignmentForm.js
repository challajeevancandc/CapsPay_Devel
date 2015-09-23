/**
 * Admin's rules - Prod Fee Assignment form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignmentForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'rules-prodfeeassignmentform',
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
				selectOnFocus : true,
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
				selectOnFocus : true,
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
				selectOnFocus : true,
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
				selectOnFocus : true,
				fieldLabel : 'Budget',
				width : '40%',
				maxWidth : 300,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
				bind : {
					store : '{budgetList}'
				},
//				listConfig : {
//					minWidth : 200
//				},
				name : 'budget'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Special Rule',
				width : '40%',
				maxWidth : 300,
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
				width : '40%',
				maxWidth : 300,
				valueField : 'value',
				displayField : 'value',
				queryMode : 'local',
				forceSelection : true,
//				listConfig : {
//					minWidth : 250
//				},
				bind : {
					store : '{projectCategoryList}'
				},
				name : 'projectCategory'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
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
				selectOnFocus : true,
				fieldLabel : 'Prod',
				width : '40%',
				maxWidth : 200,
				valueField : 'prodValue',
				displayField : 'prodValue',
				queryMode : 'local',
//				listConfig : {
//					minWidth : 200
//				},
				bind : {
					store : '{prodComboList}'
				},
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
					maxWidth : 300,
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
					margin:'0 0 0 10px',
					name : 'dayType1'
				} ]
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Day Number',
				width : '40%',
				maxWidth : 300,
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
				maxWidth : 300,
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
				xtype : 'checkbox',
				fieldLabel : 'Pay Prod Fee',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'idfrFringeRule'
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